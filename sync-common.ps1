# ===== sync-common.ps1 =====
# 同步管家的共享模块：占位符归一化、文件内容重写、三类合并、git+代理封装。
# 由各主脚本 dot-source 加载（. "$RepoRoot/sync-common.ps1"）。
$ErrorActionPreference = 'Stop'

function Write-Step($msg) { Write-Host "`n[同步] $msg" -ForegroundColor Cyan }

function Load-Config {
    $cfgPath = Join-Path $global:RepoRoot 'config.json'
    if (-not (Test-Path $cfgPath)) {
        Write-Error "未找到 config.json。请复制 config.schema.json 为 config.json 并填入本机真实路径（WB_HOME/WB_ROOT/LIB_ROOT）。"
        exit 2
    }
    return (Get-Content $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json)
}

function Load-Manifest {
    $mPath = Join-Path $global:RepoRoot 'MANIFEST.json'
    return (Get-Content $mPath -Raw -Encoding UTF8 | ConvertFrom-Json)
}

function Norm($p) { return $p.Replace('\', '/') }

function Expand-Placeholders($s, $cfg) {
    $s = $s.Replace('{{WB_HOME}}', $cfg.WB_HOME)
    $s = $s.Replace('{{WB_ROOT}}', $cfg.WB_ROOT)
    $s = $s.Replace('{{LIB_ROOT}}', $cfg.LIB_ROOT)
    return Norm $s
}

function To-Placeholder($s, $cfg) {
    $s = Norm $s
    $s = $s.Replace($cfg.WB_ROOT, '{{WB_ROOT}}')
    $s = $s.Replace($cfg.WB_HOME, '{{WB_HOME}}')
    $s = $s.Replace($cfg.LIB_ROOT, '{{LIB_ROOT}}')
    return $s
}

function Replace-Placeholders-InText($text, $cfg) {
    return $text.Replace('{{WB_ROOT}}', $cfg.WB_ROOT).Replace('{{WB_HOME}}', $cfg.WB_HOME).Replace('{{LIB_ROOT}}', $cfg.LIB_ROOT)
}

$script:textExts = @('.md','.json','.ps1','.py','.txt','.csv','.yaml','.yml','.toml','.ini','.cfg','.html','.css','.js','.ts','.tsx','.jsx','.xml','.svg')
function Is-TextFile($path) {
    $ext = [System.IO.Path]::GetExtension($path).ToLower()
    return $script:textExts -contains $ext
}

function Rewrite-File-ToPlaceholder($src, $dst, $cfg) {
    if (Is-TextFile $src) {
        $content = Get-Content $src -Raw -Encoding UTF8
        $content = Norm $content
        $content = $content.Replace($cfg.WB_ROOT, '{{WB_ROOT}}').Replace($cfg.WB_HOME, '{{WB_HOME}}').Replace($cfg.LIB_ROOT, '{{LIB_ROOT}}')
        Set-Content -Path $dst -Value $content -Encoding UTF8 -NoNewline
    } else {
        Copy-Item $src $dst -Force
    }
}

function Rewrite-File-FromPlaceholder($src, $dst, $cfg) {
    if (Is-TextFile $src) {
        $content = Get-Content $src -Raw -Encoding UTF8
        $content = Replace-Placeholders-InText $content $cfg
        Set-Content -Path $dst -Value $content -Encoding UTF8 -NoNewline
    } else {
        Copy-Item $src $dst -Force
    }
}

function Copy-Dir-ToPlaceholder($src, $dst, $cfg) {
    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    foreach ($item in Get-ChildItem $src -Force) {
        $target = Join-Path $dst $item.Name
        if ($item.PSIsContainer) { Copy-Dir-ToPlaceholder $item.FullName $target $cfg }
        else { Rewrite-File-ToPlaceholder $item.FullName $target $cfg }
    }
}

function Copy-Dir-FromPlaceholder($src, $dst, $cfg) {
    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    foreach ($item in Get-ChildItem $src -Force) {
        $target = Join-Path $dst $item.Name
        if ($item.PSIsContainer) { Copy-Dir-FromPlaceholder $item.FullName $target $cfg }
        else { Rewrite-File-FromPlaceholder $item.FullName $target $cfg }
    }
}

# ---- 合并：通用知识库主库（按 ## 二级标题取并集 + 标题去重；同标题异内容标冲突）----
function Split-BySection($content) {
    $lines = $content -split "`n"
    $map = @{}
    $curKey = '__preamble__'
    $sb = New-Object System.Text.StringBuilder
    foreach ($line in $lines) {
        if ($line -match '^##\s+(.*)$') {
            if ($sb.Length -gt 0) { $map[$curKey] = $sb.ToString().TrimEnd("`n") }
            $curKey = $Matches[1].Trim()
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine($line)
        } else {
            [void]$sb.AppendLine($line)
        }
    }
    if ($sb.Length -gt 0) { $map[$curKey] = $sb.ToString().TrimEnd("`n") }
    return $map
}

function Merge-BySection($localContent, $incomingContent) {
    $lm = Split-BySection $localContent
    $im = Split-BySection $incomingContent
    $order = @()
    # preamble(__preamble__) 强制置顶，保证维度一级标题/文件头在合并结果首位
    if ($lm.ContainsKey('__preamble__')) { $order += '__preamble__' }
    elseif ($im.ContainsKey('__preamble__')) { $order += '__preamble__' }
    foreach ($k in $lm.Keys) { if ($order -notcontains $k) { $order += $k } }
    foreach ($k in $im.Keys) { if ($order -notcontains $k) { $order += $k } }
    $out = New-Object System.Text.StringBuilder
    foreach ($k in $order) {
        $lv = if ($lm.ContainsKey($k)) { $lm[$k] } else { $null }
        $iv = if ($im.ContainsKey($k)) { $im[$k] } else { $null }
        if ($lv -and $iv) {
            if ($lv.Trim() -eq $iv.Trim()) {
                [void]$out.AppendLine($lv)
            } else {
                # 冲突：lv/iv 均已含 '## 标题' 首行，不再重复加头，避免多次同步累积冗余标题导致文件膨胀
                [void]$out.AppendLine($lv)
                [void]$out.AppendLine("`n> 【冲突-待人工】以下为另一机同标题内容：")
                [void]$out.AppendLine($iv)
                [void]$out.AppendLine()
            }
        } elseif ($lv) {
            [void]$out.AppendLine($lv)
        } else {
            [void]$out.AppendLine($iv)
        }
    }
    return $out.ToString().TrimEnd("`n") + "`n"
}

function Merge-KbFolder($repoKbRoot, $localKbRoot, $cfg) {
    # 通用知识库/ 文件夹合并：按「维度(一级子文件夹)/##条目标题」两级键取并集+去重。
    # 维度 README.md 内含多个 ## 条目；同键异内容 → 双方保留并标【冲突-待人工】。
    if (-not (Test-Path $localKbRoot)) { New-Item -ItemType Directory -Path $localKbRoot -Force | Out-Null }
    # 00-索引.md（目录/使用约定/投稿机制/治理日志）以中转仓侧（收口人武器大师）为权威，直接覆盖本地
    $rIdx = Join-Path $repoKbRoot '00-索引.md'
    $lIdx = Join-Path $localKbRoot '00-索引.md'
    if (Test-Path $rIdx) {
        $idxContent = Replace-Placeholders-InText (Get-Content $rIdx -Raw -Encoding UTF8) $cfg
        Set-Content -Path $lIdx -Value $idxContent -Encoding UTF8 -NoNewline
    }
    # 递归各维度子文件夹（当前 维度/README.md，兼容未来 维度/细分.md）
    foreach ($dimDir in Get-ChildItem $repoKbRoot -Directory) {
        $lDim = Join-Path $localKbRoot $dimDir.Name
        if (-not (Test-Path $lDim)) { New-Item -ItemType Directory -Path $lDim -Force | Out-Null }
        foreach ($rFile in Get-ChildItem $dimDir.FullName -File -Filter *.md) {
            $lFile = Join-Path $lDim $rFile.Name
            $rContent = Replace-Placeholders-InText (Get-Content $rFile.FullName -Raw -Encoding UTF8) $cfg
            if (Test-Path $lFile) {
                $lContent = Get-Content $lFile -Raw -Encoding UTF8
                $merged = Merge-BySection $lContent $rContent
                Set-Content -Path $lFile -Value $merged -Encoding UTF8 -NoNewline
            } else {
                Set-Content -Path $lFile -Value $rContent -Encoding UTF8 -NoNewline
            }
        }
    }
}

function Merge-KbMainlib($repoSrc, $localDst, $cfg) {
    if (-not (Test-Path $localDst)) { New-Item -ItemType Directory -Path $localDst -Force | Out-Null }
    # ① 00-全局能力索引.md：维持原 ## 标题并集合并（单文件，未变）
    $giName = '00-全局能力索引.md'
    $rGi = Join-Path $repoSrc $giName
    $lGi = Join-Path $localDst $giName
    if (Test-Path $rGi) {
        $rContent = Replace-Placeholders-InText (Get-Content $rGi -Raw -Encoding UTF8) $cfg
        if (Test-Path $lGi) {
            $lContent = Get-Content $lGi -Raw -Encoding UTF8
            $merged = Merge-BySection $lContent $rContent
            Set-Content -Path $lGi -Value $merged -Encoding UTF8 -NoNewline
        } else {
            Set-Content -Path $lGi -Value $rContent -Encoding UTF8 -NoNewline
        }
    }
    # ② 通用知识库/ 文件夹：按 维度/##条目标题 两级键递归合并（适配文件夹重组）
    $rKb = Join-Path $repoSrc '通用知识库'
    $lKb = Join-Path $localDst '通用知识库'
    if (Test-Path $rKb) { Merge-KbFolder $rKb $lKb $cfg }
    # ③ 通用知识库_inbox/：整文件同步（按日期命名天然零冲突）
    $rInbox = Join-Path $repoSrc '通用知识库_inbox'
    $lInbox = Join-Path $localDst '通用知识库_inbox'
    if (Test-Path $rInbox) {
        if (-not (Test-Path $lInbox)) { New-Item -ItemType Directory -Path $lInbox -Force | Out-Null }
        foreach ($f in Get-ChildItem $rInbox -File) { Copy-Item $f.FullName (Join-Path $lInbox $f.Name) -Force }
    }
    # ④ 其余项（旧版单文件备份等）：整文件覆盖
    foreach ($item in Get-ChildItem $repoSrc -Force) {
        if ($item.Name -in @('00-全局能力索引.md','通用知识库','通用知识库_inbox')) { continue }
        $target = Join-Path $localDst $item.Name
        if ($item.PSIsContainer) { Copy-Dir-FromPlaceholder $item.FullName $target $cfg }
        else { Rewrite-File-FromPlaceholder $item.FullName $target $cfg }
    }
}

# ---- 合并：大图书馆（inbox 整文件 / 索引段落合并 / 馆藏按 id 去重）----
function Merge-Library($repoSrc, $localDst, $cfg) {
    if (-not (Test-Path $localDst)) { New-Item -ItemType Directory -Path $localDst -Force | Out-Null }
    foreach ($item in Get-ChildItem $repoSrc -Force) {
        $target = Join-Path $localDst $item.Name
        if ($item.Name -match 'inbox|投稿|-\d{4}-\d{2}-\d{2}') {
            if ($item.PSIsContainer) {
                if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
                Copy-Item -Path $item.FullName -Destination $target -Recurse -Force
            } else { Copy-Item $item.FullName $target -Force }
            continue
        }
        if ($item.Name -match '^00-.*索引\.md$') {
            $rContent = Replace-Placeholders-InText (Get-Content $item.FullName -Raw -Encoding UTF8) $cfg
            if (Test-Path $target) {
                $lContent = Get-Content $target -Raw -Encoding UTF8
                $merged = Merge-BySection $lContent $rContent
                Set-Content -Path $target -Value $merged -Encoding UTF8 -NoNewline
            } else {
                Set-Content -Path $target -Value $rContent -Encoding UTF8 -NoNewline
            }
            continue
        }
        if ($item.PSIsContainer -and $item.Name -eq '馆藏') {
            if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
            foreach ($domain in Get-ChildItem $item.FullName -Directory) {
                $dt = Join-Path $target $domain.Name
                if (-not (Test-Path $dt)) { New-Item -ItemType Directory -Path $dt -Force | Out-Null }
                foreach ($f in Get-ChildItem $domain.FullName -File) {
                    $existing = Join-Path $dt $f.Name
                    if (-not (Test-Path $existing)) { Copy-Item $f.FullName $existing -Force }
                }
            }
            continue
        }
        if ($item.PSIsContainer) { Copy-Dir-FromPlaceholder $item.FullName $target $cfg }
        else { Rewrite-File-FromPlaceholder $item.FullName $target $cfg }
    }
}

# ---- 合并：marketplace.json（按 name 并集合并，保留本机自有插件）----
function Merge-JsonUnion($repoSrc, $localDst, $cfg) {
    $r = Get-Content $repoSrc -Raw -Encoding UTF8 | ConvertFrom-Json
    if (Test-Path $localDst) {
        $l = Get-Content $localDst -Raw -Encoding UTF8 | ConvertFrom-Json
        $names = @(); $merged = @()
        foreach ($p in $r.plugins) { if ($names -notcontains $p.name) { $merged += $p; $names += $p.name } }
        foreach ($p in $l.plugins) { if ($names -notcontains $p.name) { $merged += $p; $names += $p.name } }
        $l.plugins = $merged
        $l | ConvertTo-Json -Depth 10 | Set-Content -Path $localDst -Encoding UTF8
    } else {
        $content = Replace-Placeholders-InText (Get-Content $repoSrc -Raw -Encoding UTF8) $cfg
        Set-Content -Path $localDst -Value $content -Encoding UTF8
    }
}

# ---- git + 代理封装（代理失败明确提示开代理）----
function Invoke-Git($gitArgs) {
    if ($env:HTTPS_PROXY) { $env:https_proxy = $env:HTTPS_PROXY }
    if ($env:HTTP_PROXY)  { $env:http_proxy  = $env:HTTP_PROXY }
    # git 非零退出会被脚本顶部的 $ErrorActionPreference='Stop' 转成 NativeCommandError 直接终止，
    # 绕过下面的 $LASTEXITCODE 检查。这里临时降级为 Continue，让代理失败提示能正常触发。
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & git $gitArgs 2>&1
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($code -ne 0) {
        $s = ($out -join "`n")
        if ($s -match 'Connection refused|ECONNREFUSED|Could not resolve host|timed out|unable to access|Failed to connect|403|401') {
            Write-Warning "⚠️ 无法连接 GitHub。请确认本地代理(127.0.0.1:17891)已开启，开启后重新运行同步管家/同步脚本。"
            exit 1
        }
        Write-Error "git 执行失败：$s"
        exit $code
    }
    return $out
}


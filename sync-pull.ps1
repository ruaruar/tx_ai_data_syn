# ===== sync-pull.ps1 =====
# 从 GitHub 中转站拉取 → 反归一化到本机 → 按合并策略应用 → 提示重启。
# 由「同步管家」触发执行。LIB_ROOT 未配置时交互询问（B 机首拉安全网）。
$global:RepoRoot = $PSScriptRoot
. "$global:RepoRoot/sync-common.ps1"
Set-Location $global:RepoRoot

Write-Step "载入配置"
$cfg = Load-Config
if (-not $cfg.LIB_ROOT -or $cfg.LIB_ROOT -eq '') {
    Write-Warning "⚠️ 本机 config.json 未配置 LIB_ROOT（大图书馆路径）。"
    $ans = Read-Host "请输入大图书馆在本机的根路径（如 Z:/大图书馆 或 D:/大图书馆），留空则本轮跳过『大图书馆』"
    if ($ans -and $ans.Trim() -ne '') {
        $cfg.LIB_ROOT = Norm $ans.Trim()
        $cfg | ConvertTo-Json | Set-Content (Join-Path $global:RepoRoot 'config.json') -Encoding UTF8
        Write-Host "已写入 config.json 的 LIB_ROOT = $($cfg.LIB_ROOT)" -ForegroundColor Green
    } else {
        Write-Warning "LIB_ROOT 未配置，本轮将跳过『大图书馆』条目。配置后可重跑 sync-pull。"
    }
}

Write-Step "从 GitHub 拉取最新"
$branch = (& git rev-parse --abbrev-ref HEAD 2>$null)
if (-not $branch -or $branch -eq 'HEAD' -or $branch -eq '') { $branch = 'main' }
Invoke-Git @('pull','origin',$branch.Trim())

Write-Step "应用并反归一化到本机"
$manifest = Load-Manifest
foreach ($e in $manifest.entries) {
    if ($e.name -match '大图书馆' -and (-not $cfg.LIB_ROOT -or $cfg.LIB_ROOT -eq '')) { continue }
    $src = Join-Path $global:RepoRoot $e.repoPath
    $dst = Expand-Placeholders $e.source $cfg
    if (-not (Test-Path $src)) { Write-Warning "仓内不存在：$src（跳过）"; continue }
    Write-Host "→ $($e.name)"
    switch ($e.merge) {
        'none' {
            if ($e.type -eq 'dir') {
                if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
                Copy-Dir-FromPlaceholder $src $dst $cfg
            } else {
                $dDir = Split-Path $dst
                if (-not (Test-Path $dDir)) { New-Item -ItemType Directory -Path $dDir -Force | Out-Null }
                Rewrite-File-FromPlaceholder $src $dst $cfg
            }
        }
        'kb-mainlib' { Merge-KbMainlib $src $dst $cfg }
        'library'    { Merge-Library $src $dst $cfg }
        'json-union-by-name' { Merge-JsonUnion $src $dst $cfg }
    }
}

Write-Step "完成"
Write-Host "✅ 同步应用完成。请【完全退出并重启 WorkBuddy】使插件/注册生效。" -ForegroundColor Green


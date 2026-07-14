# ===== bootstrap.ps1 =====
# B 机首次对齐：克隆中转仓 → 生成本机 config → 执行 sync-pull（含 LIB_ROOT 询问）。
# 注：本脚本仅在 B 机尚未拥有仓库时运行；若已在仓库内直接运行 sync-pull.ps1 即可。
# 仓库地址（与 MANIFEST.json 的 repoUrl 保持一致）：
$RepoUrl = 'https://github.com/ruaruar/tx_ai_data_syn.git'

$existing = Join-Path $PSScriptRoot 'MANIFEST.json'
if (Test-Path $existing) {
    Write-Host "[bootstrap] 检测到已在仓库内，转交 sync-pull。" -ForegroundColor Cyan
    & "$PSScriptRoot/sync-pull.ps1"
    exit 0
}

$CloneDir = Join-Path $env:USERPROFILE 'wb-system-sync-bootstrap'
if (Test-Path $CloneDir) { Remove-Item $CloneDir -Recurse -Force }
$global:RepoRoot = $CloneDir
. "$PSScriptRoot/sync-common.ps1" 2>$null  # 若 PSScriptRoot 无 common 则下方重新定位

# 因尚未克隆，common 可能不在本地；克隆后重新加载
Write-Step "克隆中转仓"
if ($env:HTTPS_PROXY) { $env:https_proxy = $env:HTTPS_PROXY }
if ($env:HTTP_PROXY)  { $env:http_proxy  = $env:HTTP_PROXY }
$cloneOut = & git clone $RepoUrl $CloneDir 2>&1
if ($LASTEXITCODE -ne 0) {
    $s = ($cloneOut -join "`n")
    if ($s -match 'Connection refused|ECONNREFUSED|Could not resolve host|timed out|unable to access') {
        Write-Warning "⚠️ 无法克隆 GitHub。请确认本地代理(127.0.0.1:17891)已开启后重试。"
        exit 1
    }
    Write-Error "克隆失败：$s"; exit $LASTEXITCODE
}

$global:RepoRoot = (Resolve-Path $CloneDir).Path
. "$global:RepoRoot/sync-common.ps1"

$cfgPath = Join-Path $global:RepoRoot 'config.json'
if (-not (Test-Path $cfgPath)) { Copy-Item (Join-Path $global:RepoRoot 'config.schema.json') $cfgPath }

Write-Step "首次对齐：执行 sync-pull（将询问大图书馆路径）"
& "$global:RepoRoot/sync-pull.ps1"


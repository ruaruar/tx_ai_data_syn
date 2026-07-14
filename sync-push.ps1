# ===== sync-push.ps1 =====
# 把本机最新体系采集为中性格式 → 提交 → 推送 GitHub 中转站。
# 由「同步管家」触发执行（大贤者不代跑首次同步）。
$global:RepoRoot = $PSScriptRoot
. "$global:RepoRoot/sync-common.ps1"
Set-Location $global:RepoRoot

Write-Step "载入配置与清单"
$cfg = Load-Config
$manifest = Load-Manifest

Write-Step "采集本机最新并归一化为中性格式（{{WB_*}}）"
foreach ($e in $manifest.entries) {
    $src = Expand-Placeholders $e.source $cfg
    $dst = Join-Path $global:RepoRoot $e.repoPath
    if (-not (Test-Path $src)) { Write-Warning "源不存在，跳过：$src"; continue }
    if ($e.type -eq 'dir') {
        if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
        Copy-Dir-ToPlaceholder $src $dst $cfg
    } else {
        $dDir = Split-Path $dst
        if (-not (Test-Path $dDir)) { New-Item -ItemType Directory -Path $dDir -Force | Out-Null }
        Rewrite-File-ToPlaceholder $src $dst $cfg
    }
}

Write-Step "生成变更摘要"
$status = Invoke-Git @('status','--porcelain')
$changed = ($status | Where-Object { $_ -match '^\?\?|^[AMDRC]' }).Count
if ($changed -eq 0) {
    Write-Host "✅ 无变更，无需同步。" -ForegroundColor Green
    exit 0
}
Write-Host ($status | Out-String)

Write-Step "提交并推送（代理失败会提示开代理）"
$timestamp = Get-Date -Format "yyyy-MM-dd_HHmm"
Invoke-Git @('add','-A')
Invoke-Git @('commit','-m',"sync-push $timestamp : $changed 项变更")
Invoke-Git @('push','-u','origin','HEAD')
Write-Host "✅ 已推送到 GitHub 中转站。另一台机器开对话唤同步管家执行 pull 即可获取。" -ForegroundColor Green


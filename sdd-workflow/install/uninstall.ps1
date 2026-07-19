#Requires -Version 5.1
# ============================================================================
# uninstall.ps1 —— 卸载 SDD 工具包(与 bootstrap 对应)
# 由 uninstall.bat 双击调用;也可手动:
#   powershell -ExecutionPolicy Bypass -File uninstall.ps1 [目标workspace] [-DryRun] [-Yes] [-Purge]
# 安全:只按确切文件名删本工具装的东西;默认保留 knowledge-base/specs/docs/services。
# ============================================================================
param([string]$Target = "", [switch]$DryRun, [switch]$Yes, [switch]$Purge)

$ErrorActionPreference = "SilentlyContinue"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

if ([string]::IsNullOrWhiteSpace($Target)) {
  $default = Join-Path ([Environment]::GetFolderPath("Desktop")) "sdd-workspace"
  $ans = Read-Host "Workspace to uninstall from (Enter for default: $default)"
  if ([string]::IsNullOrWhiteSpace($ans)) { $Target = $default } else { $Target = $ans }
}
if (-not (Test-Path $Target)) { Write-Host "Target not found: $Target"; exit 1 }
$Target = (Resolve-Path $Target).Path
Write-Host "Target workspace: $Target"
if ($DryRun) { Write-Host "Mode: DRY-RUN (preview only)" }
Write-Host ""

$skills = @("explore-service","extract-style","spec","db-design","api-design","call-chain",
            "code-design","gen-tests","gen-code","teach-me","red-team-review")
$agents = @("blue-designer","code-author","red-critic","service-expert","test-author")
$hooks  = @("verify-citations.ps1","dod-reminder.ps1","post-codegen-gate.ps1",
            "verify-citations.sh","dod-reminder.sh","post-codegen-gate.sh")

$toRemove = @()
foreach ($s in $skills) { $p = Join-Path $Target ".claude\skills\$s"; if (Test-Path $p) { $toRemove += $p } }
foreach ($a in $agents) { $p = Join-Path $Target ".claude\agents\$a.md"; if (Test-Path $p) { $toRemove += $p } }
foreach ($h in $hooks)  { $p = Join-Path $Target ".claude\hooks\$h";  if (Test-Path $p) { $toRemove += $p } }
$np = Join-Path $Target ".claude\settings.json.new"; if (Test-Path $np) { $toRemove += $np }
foreach ($f in @("checklists","templates")) { $p = Join-Path $Target $f; if (Test-Path $p) { $toRemove += $p } }
$settings = Join-Path $Target ".claude\settings.json"

if ($toRemove.Count -eq 0 -and -not (Test-Path $settings)) {
  Write-Host "No toolkit install found here. Nothing to do."; exit 0
}

Write-Host "Will REMOVE these toolkit files:"
foreach ($p in $toRemove) { Write-Host "  - $($p.Substring($Target.Length).TrimStart('\','/'))" }
if (Test-Path $settings) { Write-Host "  - .claude\settings.json  (backed up to settings.json.bak-<time> first)" }
Write-Host ""
Write-Host "Will KEEP your work (untouched):"
foreach ($d in @("knowledge-base","specs","docs","services")) {
  $p = Join-Path $Target $d
  if (Test-Path $p) {
    $n = (Get-ChildItem -Path $p -Recurse -File -ErrorAction SilentlyContinue).Count
    Write-Host "  keep $d\  ($n files)"
  }
}
Write-Host ""

if ($DryRun) { Write-Host "DRY-RUN done. Nothing removed. Re-run without -DryRun to execute."; exit 0 }

if (-not $Yes) {
  $ans = Read-Host "Confirm uninstall? (toolkit only, your work is kept) [y/N]"
  if ($ans -notmatch '^(y|Y|yes|YES)$') { Write-Host "Cancelled."; exit 0 }
}

foreach ($p in $toRemove) { Remove-Item -Recurse -Force $p; Write-Host "  removed $($p.Substring($Target.Length).TrimStart('\','/'))" }

if (Test-Path $settings) {
  $ts = Get-Date -Format "yyyyMMdd-HHmmss"
  Copy-Item -LiteralPath $settings -Destination (Join-Path $Target ".claude\settings.json.bak-$ts") -Force
  Remove-Item -Force $settings
  Write-Host "  removed .claude\settings.json (backup: settings.json.bak-$ts)"
}

foreach ($d in @("skills","agents","hooks")) {
  $p = Join-Path $Target ".claude\$d"
  if ((Test-Path $p) -and (-not (Get-ChildItem -Force $p))) { Remove-Item -Force $p; Write-Host "  cleaned empty .claude\$d" }
}
$claude = Join-Path $Target ".claude"
if ((Test-Path $claude) -and (-not (Get-ChildItem -Force $claude))) { Remove-Item -Force $claude }

if ($Purge) {
  $db = Join-Path $Target "docs\db-schema"; if ((Test-Path $db) -and -not (Get-ChildItem -Force $db)) { Remove-Item -Force $db }
  foreach ($d in @("knowledge-base","specs","docs","services")) {
    $p = Join-Path $Target $d
    if ((Test-Path $p) -and (-not (Get-ChildItem -Force $p))) { Remove-Item -Force $p; Write-Host "  purged empty $d\" }
  }
}

Write-Host ""
Write-Host "Uninstall done. knowledge-base / specs / docs / services kept as-is."

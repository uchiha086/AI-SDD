#Requires -Version 5.1
# ============================================================================
# post-codegen-gate.ps1 —— 代码生成后质量门禁(本地 / CI)
# 用法: powershell -ExecutionPolicy Bypass -File post-codegen-gate.ps1 <服务目录> <需求号>
#   例:  ... post-codegen-gate.ps1 services\order-service REQ-2026-042
# 任一硬门禁失败即 exit 1。若不传参会交互式询问(供 run-gate.bat 双击使用)。
# ============================================================================
param([string]$ServiceDir = "", [string]$Req = "")

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$root = (Get-Location).Path

if ([string]::IsNullOrWhiteSpace($ServiceDir)) {
  $ServiceDir = Read-Host "Service dir (e.g. services\order-service)"
}
if ([string]::IsNullOrWhiteSpace($Req)) {
  $Req = Read-Host "Requirement id (e.g. REQ-2026-042, or blank)"
}

$fail = 0
Write-Host "===== Quality gate: $ServiceDir ($Req) ====="

function Invoke-Step([string]$desc, [scriptblock]$block) {
  Write-Host "> $desc"
  try {
    & $block
    if ($LASTEXITCODE -ne $null -and $LASTEXITCODE -ne 0) { throw "exit $LASTEXITCODE" }
    Write-Host "  OK"
  } catch {
    Write-Host "  FAIL: $desc ($_)"; $script:fail = 1
  }
}

# --- build + tests ---
if (Test-Path (Join-Path $ServiceDir "pom.xml")) {
  $mvn = if (Test-Path (Join-Path $ServiceDir "mvnw.cmd")) { ".\mvnw.cmd" } else { "mvn" }
  Push-Location $ServiceDir
  Invoke-Step "Compile + all tests (mvn verify)" { & $mvn -q clean verify }
  Invoke-Step "Checkstyle" { & $mvn -q checkstyle:check }
  Pop-Location
} elseif (Test-Path (Join-Path $ServiceDir "build.gradle")) {
  $g = if (Test-Path (Join-Path $ServiceDir "gradlew.bat")) { ".\gradlew.bat" } else { "gradle" }
  Push-Location $ServiceDir
  Invoke-Step "Compile + tests (gradle test)" { & $g test }
  Pop-Location
} else {
  Write-Host "  (no pom.xml/build.gradle; skip build/test)"
}

# --- citation check ---
$vc = Join-Path $root ".claude\hooks\verify-citations.ps1"
if (Test-Path $vc) {
  Write-Host "> Citation check"
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $vc
  if ($out -match "WARN") { $out | ForEach-Object { Write-Host "  $_" }; Write-Host "  FAIL"; $fail = 1 }
  else { Write-Host "  OK" }
}

# --- confidence.md has no unresolved to-confirm ---
if ($Req -and (Test-Path (Join-Path $root "specs\$Req\confidence.md"))) {
  Write-Host "> confidence.md to-confirm cleared?"
  $flag = [System.Char]::ConvertFromUtf32(0x1F6AB)
  $dai  = [string]([char]0x5F85) + [char]0x786E + [char]0x8BA4
  $lines = Get-Content -LiteralPath (Join-Path $root "specs\$Req\confidence.md") -Encoding UTF8
  if (($lines | Where-Object { $_.Contains($flag) -and $_.Contains($dai) }).Count -gt 0) {
    Write-Host "  FAIL: unresolved to-confirm items remain"; $fail = 1
  } else { Write-Host "  OK" }
}

Write-Host "==============================================="
if ($fail -eq 0) {
  Write-Host "PASS. You may open a PR (attach specs\$Req\ link)."
  exit 0
} else {
  Write-Host "GATE FAILED. Do not merge."
  exit 1
}

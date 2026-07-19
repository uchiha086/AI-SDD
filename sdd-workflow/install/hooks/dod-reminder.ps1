#Requires -Version 5.1
# ============================================================================
# dod-reminder.ps1 —— DoD 提醒(Stop 钩子)
# 会话结束时,若某 spec 的 confidence.md 仍有未闭环的「🚫 待确认」,提醒不要
# 带假设进入代码生成。非阻断。中文标记用码点构造,避免 .ps1 中文乱码。
# ============================================================================
$ErrorActionPreference = "SilentlyContinue"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$root  = (Get-Location).Path
$specs = Join-Path $root "specs"
if (-not (Test-Path $specs)) { exit 0 }

# 🚫 = U+1F6AB ; 待确认 = U+5F85 U+786E U+8BA4
$flag = [System.Char]::ConvertFromUtf32(0x1F6AB)
$dai  = [string]([char]0x5F85) + [char]0x786E + [char]0x8BA4

$pending = 0
$files = Get-ChildItem -Path $specs -Recurse -Filter "confidence.md" -File -ErrorAction SilentlyContinue
foreach ($f in $files) {
  $lines = Get-Content -LiteralPath $f.FullName -Encoding UTF8
  $n = ($lines | Where-Object { $_.Contains($flag) -and $_.Contains($dai) }).Count
  if ($n -gt 0) {
    $rel = $f.FullName.Substring($root.Length).TrimStart('\','/')
    Write-Host "REMINDER: $rel has $n unresolved 'to-confirm' item(s)."
    $pending++
  }
}
if ($pending -gt 0) {
  Write-Host "-> DoD: clear all to-confirm items before /gen-code."
}
exit 0

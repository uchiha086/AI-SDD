#Requires -Version 5.1
# ============================================================================
# verify-citations.ps1 —— 引用真实性校验(防幻觉),PostToolUse 建议钩子
# 扫描 specs\ 下 md 里形如 File.ext:NNN 的引用,核对文件存在/行号不越界。
# 仅发现问题时输出;非阻断(始终 exit 0)。
# ============================================================================
$ErrorActionPreference = "SilentlyContinue"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$root  = (Get-Location).Path
$specs = Join-Path $root "specs"
if (-not (Test-Path $specs)) { exit 0 }

$searchRoots = @((Join-Path $root "services"), (Join-Path $root "docs")) | Where-Object { Test-Path $_ }
if ($searchRoots.Count -eq 0) { exit 0 }

$pattern = '[A-Za-z0-9_./\\-]+\.(?:java|xml|sql|ya?ml|kt):[0-9]+'
$mdFiles = Get-ChildItem -Path $specs -Recurse -Filter *.md -File -ErrorAction SilentlyContinue
$refs = @()
foreach ($f in $mdFiles) {
  $m = Select-String -LiteralPath $f.FullName -Pattern $pattern -AllMatches
  foreach ($item in $m) { foreach ($mm in $item.Matches) { $refs += $mm.Value } }
}
$refs = $refs | Sort-Object -Unique
if ($refs.Count -eq 0) { exit 0 }

$problems = 0
foreach ($ref in $refs) {
  $idx  = $ref.LastIndexOf(':')
  $file = $ref.Substring(0, $idx)
  $line = 0; [void][int]::TryParse($ref.Substring($idx + 1), [ref]$line)
  $base = Split-Path $file -Leaf

  $found = $null
  foreach ($sr in $searchRoots) {
    $hit = Get-ChildItem -Path $sr -Recurse -Filter $base -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($hit) { $found = $hit; break }
  }
  if (-not $found) {
    Write-Host "WARN citation: file not found [$ref] -> mark as 'AI assumption, to verify'"
    $problems++; continue
  }
  $total = (Get-Content -LiteralPath $found.FullName).Count
  if ($line -gt $total) {
    Write-Host "WARN citation: line out of range [$ref] -> $base has $total lines"
    $problems++
  }
}
if ($problems -gt 0) {
  Write-Host "-> $problems suspicious citation(s). Verify before /gen-code, or downgrade in confidence.md."
}
exit 0

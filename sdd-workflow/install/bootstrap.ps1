#Requires -Version 5.1
# ============================================================================
# bootstrap.ps1 —— 初始化 SDD workspace 并安装工具包到 .claude\
# 由 bootstrap.bat 双击调用;也可手动:
#   powershell -ExecutionPolicy Bypass -File bootstrap.ps1 [目标workspace]
# 说明:控制台信息用英文(规避 GBK 环境下 .ps1 中文乱码);
#       所有中文内容来自 UTF-8 数据文件(skills.manifest / skill 正文 / 模板)。
# ============================================================================
param([string]$Target = "")

$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

function Write-Utf8NoBom([string]$Path, [string]$Content) {
  $enc = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $enc)
}

$InstallDir = Split-Path -Parent $MyInvocation.MyCommand.Path   # ...\install
$SrcDir     = Split-Path -Parent $InstallDir                    # ...\sdd-workflow

if ([string]::IsNullOrWhiteSpace($Target)) {
  $default = Join-Path ([Environment]::GetFolderPath("Desktop")) "sdd-workspace"
  $ans = Read-Host "Workspace directory (press Enter for default: $default)"
  if ([string]::IsNullOrWhiteSpace($ans)) { $Target = $default } else { $Target = $ans }
}
New-Item -ItemType Directory -Force -Path $Target | Out-Null
$Target = (Resolve-Path $Target).Path

Write-Host ""
Write-Host "Source toolkit  : $SrcDir"
Write-Host "Target workspace: $Target"
Write-Host ""

# --- 1. skeleton ---
Write-Host "[1/5] Creating skeleton..."
foreach ($d in @("knowledge-base","specs","docs\db-schema","services",
                 ".claude\skills",".claude\agents",".claude\hooks")) {
  New-Item -ItemType Directory -Force -Path (Join-Path $Target $d) | Out-Null
}

# --- 2. skills (add frontmatter, read desc from UTF-8 manifest) ---
Write-Host "[2/5] Installing skills..."
$manifest = Join-Path $InstallDir "skills.manifest"
Get-Content -LiteralPath $manifest -Encoding UTF8 | ForEach-Object {
  $line = $_.Trim()
  if ($line -eq "" -or $line.StartsWith("#")) { return }
  $p = $line.Split("|")
  if ($p.Count -lt 3) { return }
  $name = $p[0]; $desc = $p[1]; $src = $p[2].Replace("/","\")
  $srcPath = Join-Path $SrcDir $src
  if (-not (Test-Path $srcPath)) { Write-Host "  missing source: $src"; return }
  $destDir = Join-Path $Target (".claude\skills\" + $name)
  New-Item -ItemType Directory -Force -Path $destDir | Out-Null
  $body = Get-Content -Raw -Encoding UTF8 -LiteralPath $srcPath
  $fm = "---`nname: $name`ndescription: $desc`n---`n`n"
  Write-Utf8NoBom (Join-Path $destDir "SKILL.md") ($fm + $body)
  Write-Host "  + /$name"
}

# --- 3. agents ---
Write-Host "[3/5] Installing agents..."
Copy-Item -Path (Join-Path $SrcDir "agents\*.md") -Destination (Join-Path $Target ".claude\agents") -Force

# --- 4. hooks + settings.json ---
Write-Host "[4/5] Installing hooks + settings.json..."
Copy-Item -Path (Join-Path $InstallDir "hooks\*.ps1") -Destination (Join-Path $Target ".claude\hooks") -Force
$settingsDest = Join-Path $Target ".claude\settings.json"
if (Test-Path $settingsDest) {
  Copy-Item -Path (Join-Path $InstallDir "settings.json") -Destination "$settingsDest.new" -Force
  Write-Host "  settings.json exists -> wrote settings.json.new (merge manually)"
} else {
  Copy-Item -Path (Join-Path $InstallDir "settings.json") -Destination $settingsDest -Force
}

# --- 5. checklists + templates ---
Write-Host "[5/5] Copying checklists + templates..."
foreach ($f in @("checklists","templates")) {
  $dst = Join-Path $Target $f
  if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
  Copy-Item -Path (Join-Path $SrcDir $f) -Destination $dst -Recurse -Force
}

Write-Host ""
Write-Host "============================================================"
Write-Host " Done. Workspace ready:"
Write-Host "   $Target"
Write-Host ""
Write-Host " Installed: 11 skills, 5 agents, 3 hooks, settings.json"
Write-Host " Next steps:"
Write-Host "   1) Put a service repo under: $Target\services\"
Write-Host "   2) Open Claude Code in: $Target"
Write-Host "   3) Run:  /explore-service services\<your-service>"
Write-Host "   See the tutorial file in the sdd-workflow folder for the full guide."
Write-Host "============================================================"

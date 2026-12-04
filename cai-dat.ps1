# CAI-DAT.PS1 - Cai bo phoi hop Claude Code + Antigravity + AutoCAD cho may khach
# Cong dung : chep skill, agent, script vao thu muc Claude cua nguoi dung; them muc "Phoi hop Antigravity" vao CLAUDE.md.
#             KHONG ghi de file cung ten da co (bo qua va bao), sao luu CLAUDE.md truoc khi sua.
# Cach dung : powershell -ExecutionPolicy Bypass -File cai-dat.ps1 [-ThuMucClaude "<thu muc .claude>"] [-KhongSuaClaudeMd]
#             -ThuMucClaude : mac dinh %USERPROFILE%\.claude (dat thu muc khac de chay thu).
# Ngay viet : 04/12/2026
param(
  [string]$ThuMucClaude = "$env:USERPROFILE\.claude",
  [switch]$KhongSuaClaudeMd
)
$ErrorActionPreference = "Stop"
$goc = $PSScriptRoot
$ngay = Get-Date -Format "yyMMdd"
$baoCao = @()

function Chep-KhongDe($nguon, $dich) {
  # Chep 1 file, neu dich da co thi bo qua
  New-Item -ItemType Directory -Force (Split-Path $dich) | Out-Null
  if (Test-Path $dich) { $script:baoCao += "BO QUA (da co): $dich"; return }
  Copy-Item $nguon $dich
  $script:baoCao += "CHEP: $dich"
}

# 1. Script dung chung
$thuMucScript = Join-Path $ThuMucClaude "hp-antigravity\scripts"
Get-ChildItem "$goc\scripts\*.ps1" | ForEach-Object { Chep-KhongDe $_.FullName (Join-Path $thuMucScript $_.Name) }

# 2. Skill
Get-ChildItem "$goc\skills" -Recurse -File | ForEach-Object {
  $tuongDoi = $_.FullName.Substring(("$goc\skills").Length + 1)
  Chep-KhongDe $_.FullName (Join-Path $ThuMucClaude "skills\$tuongDoi")
}

# 3. Agent
Get-ChildItem "$goc\agents\*.md" | ForEach-Object { Chep-KhongDe $_.FullName (Join-Path $ThuMucClaude "agents\$($_.Name)") }

# 4. CLAUDE.md: them muc phoi hop (co dau moc de khong them 2 lan)
if (-not $KhongSuaClaudeMd) {
  $cm = Join-Path $ThuMucClaude "CLAUDE.md"
  $khoi = (Get-Content "$goc\mau\CLAUDE-phoi-hop.md" -Raw -Encoding UTF8).Replace("<<THU_MUC_SCRIPT>>", $thuMucScript)
  $cu = if (Test-Path $cm) { Get-Content $cm -Raw -Encoding UTF8 } else { "" }
  if ($cu -match "HP-ANTIGRAVITY-BAT-DAU") {
    $baoCao += "BO QUA: CLAUDE.md da co muc phoi hop Antigravity"
  } else {
    if (Test-Path $cm) {
      $bk = Join-Path $ThuMucClaude "_backup\$ngay"
      New-Item -ItemType Directory -Force $bk | Out-Null
      Copy-Item $cm (Join-Path $bk "CLAUDE.md") -Force
      $baoCao += "SAO LUU: $bk\CLAUDE.md"
    }
    [IO.File]::WriteAllText($cm, ($cu.TrimEnd() + "`r`n`r`n" + $khoi), (New-Object Text.UTF8Encoding($false)))
    $baoCao += "THEM muc phoi hop Antigravity vao: $cm"
  }
}

$baoCao | ForEach-Object { Write-Host $_ }
Write-Host "CAI DAT XONG. Khoi dong lai Claude Code de nap skill/agent moi."

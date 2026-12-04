# KIEM-TRA.PS1 - Kiem tra may truoc khi cai bo ket noi Claude + Antigravity + AutoCAD (chi doc, khong cai gi)
# Cach dung : powershell -ExecutionPolicy Bypass -File kiem-tra.ps1
# Ngay viet : 04/12/2026
$kq = @()
function Them($hang, $ok, $ghiChu) { $script:kq += [pscustomobject]@{ HangMuc = $hang; TinhTrang = $(if ($ok) { "DAT" } else { "THIEU" }); GhiChu = $ghiChu } }

# Windows
Them "Windows" ($env:OS -eq "Windows_NT") ([Environment]::OSVersion.VersionString)

# AutoCAD + accoreconsole
$ac = Get-ChildItem "C:\Program Files\Autodesk\AutoCAD*\accoreconsole.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending
Them "AutoCAD (accoreconsole)" ($ac.Count -gt 0) $(if ($ac) { ($ac | % { $_.Directory.Name }) -join ", " } else { "Can AutoCAD ban day du 2020+ (AutoCAD LT khong co AutoLISP/accoreconsole)" })

# Template de chay thu
$dwt = Get-ChildItem "$env:LOCALAPPDATA\Autodesk\AutoCAD*\*\*\Template\acadiso.dwt" -ErrorAction SilentlyContinue | Select-Object -First 1
Them "Template acadiso.dwt" ($null -ne $dwt) $(if ($dwt) { $dwt.FullName } else { "Mo AutoCAD 1 lan de tao thu muc nguoi dung" })

# Antigravity
$ls = "$env:LOCALAPPDATA\Programs\antigravity\resources\bin\language_server.exe"
Them "Antigravity da cai" (Test-Path $ls) $(if (Test-Path $ls) { $ls } else { "Tai tai antigravity.google (trang chinh thuc), cai va dang nhap" })
$hub = Get-ChildItem "$env:USERPROFILE\.gemini\antigravity\daemon\hub_*.json" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
  Where-Object { $j = Get-Content $_.FullName -Raw | ConvertFrom-Json; Get-Process -Id $j.pid -ErrorAction SilentlyContinue } | Select-Object -First 1
Them "Antigravity dang mo" ($null -ne $hub) $(if ($hub) { "san sang" } else { "Mo Antigravity va dang nhap" })

# Git, Python (tuy chon)
$g = Get-Command git -ErrorAction SilentlyContinue
Them "Git (tuy chon)" ($null -ne $g) $(if ($g) { $g.Source } else { "Khong bat buoc, co the tai ZIP" })
$py = Get-Command python -ErrorAction SilentlyContinue
Them "Python (tuy chon)" ($null -ne $py) $(if ($py) { (& python --version 2>&1) } else { "Chi can khi doi PDF thanh anh de kiem tra" })

# Claude Code
Them "Thu muc ~/.claude" (Test-Path "$env:USERPROFILE\.claude") "$env:USERPROFILE\.claude"

$kq | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
if ($kq | Where-Object { $_.TinhTrang -eq "THIEU" -and $_.HangMuc -notmatch "tuy chon" }) { exit 1 } else { exit 0 }

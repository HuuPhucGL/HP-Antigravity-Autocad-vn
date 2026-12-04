# CHAY_ACCORE.PS1 - Chay AutoCAD ngam (accoreconsole, khong giao dien) tren BAN SAO file .dwg
# Cong dung : chep file dwg goc sang thu muc lam viec, chay file script .scr (co the nap .lsp), ghi log.
#             Khong bao gio ghi vao file goc.
# Cach dung : powershell -ExecutionPolicy Bypass -File chay_accore.ps1 -Dwg "<file goc.dwg|.dwt>" -Scr "<lenh.scr>" -Ra "<thu muc lam viec>" [-ChoGiay 600] [-Accore "<duong dan accoreconsole.exe>"]
# Ket qua  : <Ra>\<ten>_banSao.dwg, <Ra>\accore_log.txt. Ma thoat 0 = xong, 4 = qua gio.
# Luu y    : duong dan co chu tieng Viet co dau co the lam AutoCAD bao "Illegal characters in path" -> dung thu muc khong dau.
# Ngay viet : 04/12/2026
param(
  [Parameter(Mandatory=$true)][string]$Dwg,
  [Parameter(Mandatory=$true)][string]$Scr,
  [Parameter(Mandatory=$true)][string]$Ra,
  [int]$ChoGiay = 600,
  [string]$Accore = ""
)
$ErrorActionPreference = "Stop"

# Tim accoreconsole ban moi nhat neu khong chi dinh
if (-not $Accore) {
  $Accore = Get-ChildItem "C:\Program Files\Autodesk\AutoCAD*\accoreconsole.exe" -ErrorAction SilentlyContinue |
    Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $Accore -or -not (Test-Path $Accore)) { throw "Khong thay accoreconsole.exe (can AutoCAD ban day du 2020 tro len)" }
if (-not (Test-Path $Dwg)) { throw "Khong thay file: $Dwg" }
if (-not (Test-Path $Scr)) { throw "Khong thay script: $Scr" }
New-Item -ItemType Directory -Force $Ra | Out-Null

# Lam tren ban sao
$ten = [IO.Path]::GetFileNameWithoutExtension($Dwg)
$ext = [IO.Path]::GetExtension($Dwg)
$banSao = Join-Path $Ra ($ten + "_banSao" + $ext)
Copy-Item $Dwg $banSao -Force
$log = Join-Path $Ra "accore_log.txt"

$p = Start-Process -FilePath $Accore -ArgumentList @("/i", "`"$banSao`"", "/s", "`"$Scr`"", "/l", "en-US") `
  -RedirectStandardOutput $log -NoNewWindow -PassThru
if (-not $p.WaitForExit($ChoGiay * 1000)) {
  Stop-Process -Id $p.Id -Force   # chi dung tien trinh do script nay mo
  Write-Host "QUA GIO sau $ChoGiay giay. Xem $log"; exit 4
}
$p.WaitForExit()   # de lay duoc ma thoat
# accoreconsole ghi UTF-16 co ky tu NUL -> lam sach de doc
$txt = (Get-Content $log -Raw -Encoding Unicode) -replace "`0", ""
Set-Content $log $txt -Encoding UTF8
Write-Host "XONG (ma thoat $($p.ExitCode)). Ban sao: $banSao  Log: $log"
exit 0

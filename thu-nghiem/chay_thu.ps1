# CHAY_THU.PS1 - Chay thu ket noi: AutoCAD ngam ve 1 hinh chu nhat tren ban sao template, in PDF, kiem chung so lieu
# Cach dung : powershell -ExecutionPolicy Bypass -File chay_thu.ps1 [-Ra "C:\HP_TAM\thu_antigravity"] [-ThuMucScript "<thu muc chua chay_accore.ps1>"]
# Ket qua  : DAT neu SO_DOI_TUONG=1 va DIEN_TICH_MM2=500000, co file PDF.
# Ngay viet : 04/12/2026
param(
  [string]$Ra = "C:\HP_TAM\thu_antigravity",
  [string]$ThuMucScript = "$env:USERPROFILE\.claude\hp-antigravity\scripts"
)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $Ra | Out-Null
$dwt = Get-ChildItem "$env:LOCALAPPDATA\Autodesk\AutoCAD*\*\*\Template\acadiso.dwt" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $dwt) { throw "Khong thay acadiso.dwt (mo AutoCAD 1 lan de tao thu muc nguoi dung)" }
Copy-Item "$PSScriptRoot\HP-THU.lsp" "$Ra\HP-THU.lsp" -Force
$lsp = ("$Ra\HP-THU.lsp").Replace("\", "/")
$dwg = "$Ra\hp_thu.dwg"
$pdf = "$Ra\hp_thu.pdf"
Remove-Item "$Ra\hp_thu_ketqua.txt" -ErrorAction SilentlyContinue

# Script: luu thanh dwg moi (de DWGPREFIX la thu muc lam viec), ve, in PDF Model, luu
@"
FILEDIA 0
_.SAVEAS 2018 "$($dwg.Replace('\','/'))"
(load "$lsp")
HP-THU
_.ZOOM _E
(command "_.-PLOT" "_Y" "Model" "DWG To PDF.pc3" "ISO full bleed A4 (297.00 x 210.00 MM)" "_M" "_L" "_N" "_E" "_F" "_C" "_Y" "monochrome.ctb" "_Y" "_A" "$($pdf.Replace('\','/'))" "_N" "_Y")
_.QSAVE
"@ | Set-Content "$Ra\chay_thu.scr" -Encoding ASCII

& powershell -ExecutionPolicy Bypass -File "$ThuMucScript\chay_accore.ps1" -Dwg $dwt.FullName -Scr "$Ra\chay_thu.scr" -Ra $Ra -ChoGiay 300
$kq = Get-Content "$Ra\hp_thu_ketqua.txt" -ErrorAction SilentlyContinue
Write-Host "--- So lieu kiem chung ---"; $kq | Write-Host
$ok = ($kq -contains "SO_DOI_TUONG=1") -and ($kq -contains "DIEN_TICH_MM2=500000") -and (Test-Path $pdf)
if ($ok) { Write-Host "KET QUA: DAT (PDF: $pdf)"; exit 0 } else { Write-Host "KET QUA: CHUA DAT - xem $Ra\accore_log.txt"; exit 1 }

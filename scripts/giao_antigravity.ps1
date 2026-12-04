# GIAO_ANTIGRAVITY.PS1 - Giao mot viec (viet script LISP/Python, phan tich du lieu) cho Antigravity dang chay tren may
# Cong dung : tao hoi thoai moi trong Antigravity voi loi nhan tro toi file yeu cau .md.
#             Antigravity ghi ket qua ra file bao cao, dong cuoi la <<HOAN THANH>>.
# Cach dung : powershell -ExecutionPolicy Bypass -File giao_antigravity.ps1 -Kiemtra
#             powershell -ExecutionPolicy Bypass -File giao_antigravity.ps1 -BriefFile "<yeu cau.md>" -ReportFile "<bao cao.md>" [-Title "..."] [-Model pro|flash] [-ChoPhut 30]
#             -Kiemtra : chi kiem tra Antigravity co san sang khong.
#             -ChoPhut : cho toi da N phut den khi file bao cao co dong <<HOAN THANH>> (0 = khong cho).
# Luu y    : dung giao dien noi bo cua Antigravity (file hub_*.json + lenh agentapi). Antigravity cap nhat co the lam script het chay.
# Ngay viet : 04/12/2026
param(
  [string]$BriefFile = "",
  [string]$ReportFile = "",
  [string]$Model = "pro",
  [string]$Title = "HP AutoCAD - viec giao tu Claude",
  [int]$ChoPhut = 0,
  [switch]$Kiemtra
)
$ErrorActionPreference = "Stop"

# Tim language_server cua Antigravity (cai theo nguoi dung)
$ls = "$env:LOCALAPPDATA\Programs\antigravity\resources\bin\language_server.exe"
if (-not (Test-Path $ls)) { Write-Host "CHUA CAI: khong thay Antigravity ($ls)"; exit 2 }

# Lay dia chi + ma CSRF cua phien Antigravity dang chay (file hub moi nhat co tien trinh con song)
$hubDir = "$env:USERPROFILE\.gemini\antigravity\daemon"
$hub = Get-ChildItem "$hubDir\hub_*.json" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
  Where-Object { $j = Get-Content $_.FullName -Raw | ConvertFrom-Json; Get-Process -Id $j.pid -ErrorAction SilentlyContinue } |
  Select-Object -First 1
if (-not $hub) { Write-Host "CHUA MO: Antigravity chua chay. Hay mo Antigravity (va dang nhap) roi chay lai."; exit 3 }
$h = Get-Content $hub.FullName -Raw | ConvertFrom-Json
$env:ANTIGRAVITY_LS_ADDRESS = "127.0.0.1:$($h.httpPort)"
$env:ANTIGRAVITY_CSRF_TOKEN = $h.csrfToken

if ($Kiemtra) { Write-Host "Antigravity SAN SANG (cong $($h.httpPort))"; exit 0 }
if (-not (Test-Path $BriefFile)) { throw "Khong thay file yeu cau: $BriefFile" }
if (-not $ReportFile) { throw "Thieu -ReportFile" }

$prompt = "Hay doc va thuc hien dung yeu cau trong file: $BriefFile . Ket qua ghi ra file: $ReportFile . Dong cuoi file ghi <<HOAN THANH>>. Khong sua/xoa file nao khac ngoai file dich ghi trong yeu cau, khong mo file .dwg."
$res = & $ls agentapi new-conversation "--model=$Model" "--title=$Title" $prompt 2>&1
$res | Out-String | Write-Host

if ($ChoPhut -gt 0) {
  # Cho den khi bao cao co dong <<HOAN THANH>>
  $het = (Get-Date).AddMinutes($ChoPhut)
  while ((Get-Date) -lt $het) {
    if ((Test-Path $ReportFile) -and ((Get-Content $ReportFile -Raw -ErrorAction SilentlyContinue) -match '<<HOAN THANH>>')) {
      Write-Host "XONG: $ReportFile"; exit 0
    }
    Start-Sleep -Seconds 15
  }
  Write-Host "QUA GIO: sau $ChoPhut phut chua co <<HOAN THANH>> trong $ReportFile"; exit 4
}

#Requires -RunAsAdministrator
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$Codes = '-117','-104','-102','-101','-92','-83','-81','-79','-72','-1',
         '0','6','25','57','59','68','84',
         '128','133','135','138','140','148','152','185','193','1067','2266',
         '9001','9002','9003','9004','9005','9006','9051','9090','9100','9101'
$Base = 'https://support.riotgames.com/vi-vn/riot/'

# Nhập mã lỗi
while ($true) {
    $raw = (Read-Host "`nNhập mã lỗi VAN (vd: -81, 57, VAN 9003; q = thoát)").Trim()
    if ($raw -eq 'q') { return }
    $code = $raw -replace '(?i)van|missing|\s', ''
    if ($Codes -notcontains $code -and $Codes -contains "-$code") { $code = "-$code" }
    if ($Codes -contains $code) { break }
    Write-Host 'Mã không có trong danh sách, nhập lại.' -ForegroundColor Yellow
}

# Mở trang hỗ trợ (-117 có đường dẫn riêng; mã âm sẽ có 2 dấu gạch)
if ($code -eq '-117') { $url = $Base + 'performance/van-missing-117' }
elseif ([int]$code -ge 9000) { $url = $Base + 'client/error-van-' + $code }
else { $url = $Base + 'performance/error-van-' + $code }

Write-Host "Đang mở: $url" -ForegroundColor Cyan
if ($code -eq '152') { Write-Host 'Lưu ý: VAN 152 là khóa phần cứng, tắt tiến trình không sửa được.' -ForegroundColor Yellow }
Start-Process explorer.exe $url

# Tắt tiến trình Riot / League
$answer = Read-Host "`nThử fix bằng cách tắt hết tiến trình Riot và League? (y/n)"
if ($answer.Trim() -eq 'y') {
    $procs = Get-Process -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^(Riot ?Client|League ?Client|League of Legends|LeagueCrashHandler|VALORANT)' }

    if (-not $procs) { Write-Host 'Không có tiến trình Riot/League nào đang chạy.' }
    foreach ($p in $procs) {
        try {
            Stop-Process -Id $p.Id -Force -ErrorAction Stop
            Write-Host "Đã tắt: $($p.Name)" -ForegroundColor Green
        } catch {
            if (Get-Process -Id $p.Id -ErrorAction SilentlyContinue) {
                Write-Host "Không tắt được: $($p.Name)" -ForegroundColor Red
            }
        }
    }
    Write-Host "`nXong. Hãy tự mở lại game." -ForegroundColor Cyan
}

Read-Host "`nNhấn Enter để thoát" | Out-Null

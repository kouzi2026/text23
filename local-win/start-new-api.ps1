$ErrorActionPreference = "Stop"
$root = "C:\Users\yaowang\Documents\text py\work1"
Set-Location "$root\new-api-hcnsec-main"

$env:PORT = "3000"
$env:DEFAULT_LANGUAGE = "zh-CN"
$env:SESSION_COOKIE_SECURE = "false"
$env:TRUSTED_PROXIES = "none"
$env:SQLITE_PATH = "C:\Users\yaowang\Documents\text py\work1\new-api-hcnsec-main\one-api.db"

# Write logs to file so we can check them later
$logFile = "$root\new-api-hcnsec-main\new-api.log"
& "$root\new-api-hcnsec-main\new-api.exe" *>> $logFile

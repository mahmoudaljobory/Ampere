# تشغيل أمبير محلياً مع مفتاح Gemini من ملف .env
# الاستخدام:
#   .\scripts\run_dev.ps1
#   .\scripts\run_dev.ps1 -Device windows
#   .\scripts\run_dev.ps1 -GeminiKey "مفتاحك"

param(
    [string]$GeminiKey = "",
    [string]$Device = ""
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $projectRoot

function Read-DotEnvValue {
    param([string]$Name, [string]$FilePath)
    if (-not (Test-Path $FilePath)) { return "" }
    Get-Content $FilePath | ForEach-Object {
        if ($_ -match "^\s*$Name=(.*)$") { return $Matches[1].Trim() }
    }
    return ""
}

if ([string]::IsNullOrWhiteSpace($GeminiKey)) {
    $GeminiKey = Read-DotEnvValue -Name "GEMINI_KEY" -FilePath ".env"
}

if ([string]::IsNullOrWhiteSpace($GeminiKey)) {
    Write-Host ""
    Write-Host "GEMINI_KEY غير موجود." -ForegroundColor Yellow
    Write-Host "1) انسخ .env.example إلى .env"
    Write-Host "2) ضع مفتاحك في السطر: GEMINI_KEY=your_key"
    Write-Host "3) أعد تشغيل السكربت"
    Write-Host ""
    Write-Host "أو مرّر المفتاح مباشرة:"
    Write-Host '  .\scripts\run_dev.ps1 -GeminiKey "مفتاحك"'
    Write-Host ""
    $continue = Read-Host "تشغيل بدون مفتاح (وضع تجريبي للماسح)؟ [y/N]"
    if ($continue -notmatch '^[yY]') { exit 1 }
}

$args = @("run")
if ($Device) { $args += "-d", $Device }
if ($GeminiKey) { $args += "--dart-define=GEMINI_KEY=$GeminiKey" }

Write-Host "تشغيل: flutter $($args -join ' ')" -ForegroundColor Cyan
flutter @args

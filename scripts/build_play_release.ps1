# بناء حزمة Google Play (AAB) لتطبيق أمبير
# الاستخدام: عدّل القيم أدناه ثم شغّل السكربت

param(
    [string]$GeminiKey = "",
    [string]$SupportEmail = "support@ampere.iq",
    [string]$PrivacyUrl = ""
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path "android/key.properties")) {
    Write-Host "خطأ: android/key.properties غير موجود." -ForegroundColor Red
    Write-Host "انسخ android/key.properties.example وعبّئه بعد إنشاء upload-keystore.jks"
    Write-Host "راجع PLAY_STORE.md للتفاصيل."
    exit 1
}

if ([string]::IsNullOrWhiteSpace($GeminiKey)) {
    if (Test-Path ".env") {
        Get-Content ".env" | ForEach-Object {
            if ($_ -match '^\s*GEMINI_KEY=(.+)$') { $GeminiKey = $Matches[1].Trim() }
        }
    }
}

if ([string]::IsNullOrWhiteSpace($GeminiKey)) {
    Write-Host "تحذير: GEMINI_KEY فارغ — الماسح سيعمل بوضع تجريبي فقط." -ForegroundColor Yellow
}

$defines = @(
    "--dart-define=SUPPORT_EMAIL=$SupportEmail"
)
if ($GeminiKey) { $defines += "--dart-define=GEMINI_KEY=$GeminiKey" }
if ($PrivacyUrl) { $defines += "--dart-define=PRIVACY_POLICY_URL=$PrivacyUrl" }

Write-Host "تشغيل flutter test..." -ForegroundColor Cyan
flutter test
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "بناء appbundle للنشر..." -ForegroundColor Cyan
flutter build appbundle --release @defines
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "تم البناء بنجاح:" -ForegroundColor Green
Write-Host "  build/app/outputs/bundle/release/app-release.aab"
Write-Host "ارفع هذا الملف إلى Google Play Console."

# إنشاء Keystore لتوقيع تطبيق أمبير على Google Play
# الاستخدام: .\scripts\create_keystore.ps1

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $projectRoot

function Find-Keytool {
    $cmd = Get-Command keytool -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $paths = [System.Collections.ArrayList]@()

    if ($env:JAVA_HOME) {
        [void]$paths.Add((Join-Path $env:JAVA_HOME "bin\keytool.exe"))
    }

    # Eclipse Adoptium — مجلد jdk-* مباشرة (بدون بحث عميق)
    $adoptiumLocal = Join-Path $env:LOCALAPPDATA "Programs\Eclipse Adoptium"
    if (Test-Path $adoptiumLocal) {
        Get-ChildItem $adoptiumLocal -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            [void]$paths.Add((Join-Path $_.FullName "bin\keytool.exe"))
        }
    }

    $adoptiumPf = Join-Path $env:ProgramFiles "Eclipse Adoptium"
    if (Test-Path $adoptiumPf) {
        Get-ChildItem $adoptiumPf -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            [void]$paths.Add((Join-Path $_.FullName "bin\keytool.exe"))
        }
    }

    # Android Studio — JBR يحتوي keytool
    [void]$paths.Add("C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe")
    if (${env:ProgramFiles(x86)}) {
        [void]$paths.Add((Join-Path ${env:ProgramFiles(x86)} "Android\Android Studio\jbr\bin\keytool.exe"))
    }

    # Java / Microsoft JDK
    foreach ($root in @(
            (Join-Path $env:ProgramFiles "Java"),
            (Join-Path $env:ProgramFiles "Microsoft")
        )) {
        if (-not (Test-Path $root)) { continue }
        Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            [void]$paths.Add((Join-Path $_.FullName "bin\keytool.exe"))
        }
    }

    foreach ($p in $paths) {
        if ($p -and (Test-Path -LiteralPath $p)) { return $p }
    }
    return $null
}

function Show-KeytoolHelp {
    Write-Host "خطأ: keytool غير موجود." -ForegroundColor Red
    Write-Host ""
    Write-Host "جرّب أولاً إعداد Java تلقائياً:" -ForegroundColor Yellow
    Write-Host "  .\scripts\setup_java_path.ps1"
    Write-Host ""
    Write-Host "أو يدوياً في هذا التيرمنال:" -ForegroundColor Yellow
    Write-Host '  $env:JAVA_HOME = "C:\Users\omar\AppData\Local\Programs\Eclipse Adoptium\jdk-17.0.19.10-hotspot"'
    Write-Host '  $env:Path = "$env:JAVA_HOME\bin;" + $env:Path'
    Write-Host "  .\scripts\create_keystore.ps1"
    Write-Host ""
    Write-Host "إن لم يكن JDK مثبتاً: https://adoptium.net"
}

function Sanitize-DnameValue {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
    $v = $Value.Trim()
    $v = $v -replace '\\', ' '
    $v = $v -replace '"', "'"
    $v = $v -replace '[,=+<>#;]', ' '
    $v = ($v -replace '\s+', ' ').Trim()
    return $v
}

function Normalize-CountryCode {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return "IQ" }
    $c = $Value.Trim().ToUpper()
    if ($c -match '^[A-Z]{2}$') { return $c }
    Write-Host "تحذير: رمز الدولة يجب أن يكون حرفين (مثل IQ) — سيتم استخدام IQ." -ForegroundColor Yellow
    return "IQ"
}

# ─── التنفيذ الرئيسي ───
Write-Host ""
Write-Host "══════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  إنشاء Keystore لتوقيع أمبير (Google Play)" -ForegroundColor Cyan
Write-Host "══════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

$keystorePath = Join-Path $projectRoot "upload-keystore.jks"
$keyPropsPath = Join-Path $projectRoot "android\key.properties"

$keytoolPath = Find-Keytool
if (-not $keytoolPath) {
    Show-KeytoolHelp
    exit 1
}

Write-Host "تم العثور على keytool:" -ForegroundColor DarkGreen
Write-Host "  $keytoolPath"
Write-Host ""

if (Test-Path $keystorePath) {
    Write-Host "تحذير: الملف موجود مسبقاً:" -ForegroundColor Yellow
    Write-Host "  $keystorePath"
    $overwrite = Read-Host "إنشاء ملف جديد سيستبدله. متابعة؟ [y/N]"
    if ($overwrite -notmatch '^[yY]') {
        Write-Host "تم الإلغاء."
        exit 0
    }
}

Write-Host "ستُطلب منك كلمات سر — احفظها في مدير كلمات سر." -ForegroundColor Yellow
Write-Host "فقدان Keystore = لا يمكن تحديث التطبيق على Play أبداً." -ForegroundColor Yellow
Write-Host ""

$storePass = Read-Host "كلمة سر المخزن (storePassword)" -AsSecureString
$keyPassChoice = Read-Host "نفس كلمة السر للمفتاح؟ [Y/n]"
$useSame = $keyPassChoice -notmatch '^[nN]'

$keyPass = $storePass
if (-not $useSame) {
    $keyPass = Read-Host "كلمة سر المفتاح (keyPassword)" -AsSecureString
}

$storePlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($storePass))
$keyPlain = if ($useSame) { $storePlain } else {
    [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($keyPass))
}

Write-Host "بيانات الشهادة (للتوقيع فقط — ليست بيانات المتجر العلنية):" -ForegroundColor DarkCyan
Write-Host "  لا تستخدم \\ أو فواصل — اكتب اسماً بسيطاً مثل: Ampere App" -ForegroundColor DarkGray
Write-Host ""

$cn = Sanitize-DnameValue (Read-Host "الاسم الكامل [Ampere App]")
if ([string]::IsNullOrWhiteSpace($cn)) { $cn = "Ampere App" }

$org = Sanitize-DnameValue (Read-Host "الجهة / الشركة [Ampere Iraq]")
if ([string]::IsNullOrWhiteSpace($org)) { $org = "Ampere Iraq" }

$city = Sanitize-DnameValue (Read-Host "المدينة [Baghdad]")
if ([string]::IsNullOrWhiteSpace($city)) { $city = "Baghdad" }

$country = Normalize-CountryCode (Read-Host "رمز الدولة حرفان [IQ]")

$dname = "CN=$cn, OU=Mobile, O=$org, L=$city, C=$country"
Write-Host ""
Write-Host "بيانات الشهادة: $dname" -ForegroundColor DarkGray
$alias = "ampere-upload"

Write-Host ""
Write-Host "جاري إنشاء upload-keystore.jks ..." -ForegroundColor Cyan

$keytoolArgs = @(
    "-genkey", "-v",
    "-keystore", $keystorePath,
    "-alias", $alias,
    "-keyalg", "RSA",
    "-keysize", "2048",
    "-validity", "10000",
    "-storepass", $storePlain,
    "-keypass", $keyPlain,
    "-dname", $dname
)

& $keytoolPath @keytoolArgs
if ($LASTEXITCODE -ne 0) {
    Write-Host "فشل إنشاء Keystore." -ForegroundColor Red
    exit 1
}

$keyPropsContent = @"
storePassword=$storePlain
keyPassword=$keyPlain
keyAlias=$alias
storeFile=../upload-keystore.jks
"@

Set-Content -Path $keyPropsPath -Value $keyPropsContent -Encoding UTF8 -NoNewline
Add-Content -Path $keyPropsPath -Value ""

Write-Host ""
Write-Host "تم بنجاح:" -ForegroundColor Green
Write-Host "  Keystore:  $keystorePath"
Write-Host "  Key props: $keyPropsPath"
Write-Host ""
Write-Host "مهم جداً:" -ForegroundColor Yellow
Write-Host "  1) انسخ upload-keystore.jks احتياطياً (USB / سحابة مشفرة)"
Write-Host "  2) لا ترفع .jks أو key.properties إلى Git"
Write-Host "  3) للبناء: .\scripts\build_play_release.ps1"
Write-Host ""

$storePlain = $null
$keyPlain = $null

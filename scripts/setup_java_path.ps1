# إضافة Java (keytool) إلى PATH للمستخدم الحالي
# الاستخدام: .\scripts\setup_java_path.ps1

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $projectRoot

function Find-JdkHome {
    $candidates = [System.Collections.ArrayList]@()

    if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\keytool.exe"))) {
        return $env:JAVA_HOME
    }

    $adoptiumLocal = Join-Path $env:LOCALAPPDATA "Programs\Eclipse Adoptium"
    if (Test-Path $adoptiumLocal) {
        Get-ChildItem $adoptiumLocal -Directory -ErrorAction SilentlyContinue |
            Sort-Object Name -Descending |
            ForEach-Object { [void]$candidates.Add($_.FullName) }
    }

    [void]$candidates.Add("C:\Program Files\Android\Android Studio\jbr")

    foreach ($jdk in $candidates) {
        if (Test-Path (Join-Path $jdk "bin\keytool.exe")) { return $jdk }
    }
    return $null
}

$jdkHome = Find-JdkHome
if (-not $jdkHome) {
    Write-Host "لم يُعثر على JDK." -ForegroundColor Red
    Write-Host "ثبّت من: https://adoptium.net"
    Write-Host "أو ثبّت Android Studio (يحتوي keytool في مجلد jbr)"
    exit 1
}

$binPath = Join-Path $jdkHome "bin"

# للجلسة الحالية
$env:JAVA_HOME = $jdkHome
if ($env:Path -notlike "*$binPath*") {
    $env:Path = "$binPath;$env:Path"
}

# دائم للمستخدم
[Environment]::SetEnvironmentVariable("JAVA_HOME", $jdkHome, "User")
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$binPath*") {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$binPath", "User")
}

Write-Host "تم ضبط Java:" -ForegroundColor Green
Write-Host "  JAVA_HOME = $jdkHome"
Write-Host "  PATH     += $binPath"
Write-Host ""

$keytoolExe = Join-Path $binPath "keytool.exe"
if (Test-Path -LiteralPath $keytoolExe) {
    Write-Host "keytool جاهز:" -ForegroundColor Green
    Write-Host "  $keytoolExe"
} else {
    Write-Host "تحذير: keytool غير موجود في المسار المتوقع." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "الخطوة التالية:" -ForegroundColor Cyan
Write-Host "  .\scripts\create_keystore.ps1"

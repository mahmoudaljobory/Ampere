# إعداد Android SDK لبناء تطبيق أمبير (AAB)
# الاستخدام: .\scripts\setup_android_sdk.ps1

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $projectRoot

$sdkCandidates = @(
    (Join-Path $env:LOCALAPPDATA "Android\Sdk"),
    (Join-Path $env:USERPROFILE "AppData\Local\Android\Sdk"),
    "C:\Android\Sdk"
)

$sdkHome = $sdkCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $sdkHome) {
    Write-Host "لم يُعثر على Android SDK." -ForegroundColor Red
    Write-Host "افتح Android Studio → SDK Manager وثبّت Android SDK"
    exit 1
}

$platformTools = Join-Path $sdkHome "platform-tools"
$cmdlineTools = Get-ChildItem (Join-Path $sdkHome "cmdline-tools") -Directory -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending |
    Select-Object -First 1

# للجلسة الحالية
$env:ANDROID_HOME = $sdkHome
$env:ANDROID_SDK_ROOT = $sdkHome
$pathAdds = @($platformTools)
if ($cmdlineTools) { $pathAdds += Join-Path $cmdlineTools.FullName "bin" }
foreach ($p in $pathAdds) {
    if ((Test-Path $p) -and ($env:Path -notlike "*$p*")) {
        $env:Path = "$p;$env:Path"
    }
}

# دائم للمستخدم
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $sdkHome, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $sdkHome, "User")
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
foreach ($p in $pathAdds) {
    if ((Test-Path $p) -and ($userPath -notlike "*$p*")) {
        $userPath = "$userPath;$p"
    }
}
[Environment]::SetEnvironmentVariable("Path", $userPath, "User")

Write-Host "تم ضبط Android SDK:" -ForegroundColor Green
Write-Host "  ANDROID_HOME = $sdkHome"
Write-Host ""
Write-Host "الخطوات التالية:" -ForegroundColor Cyan
Write-Host "  1) أغلق PowerShell وافتحه من جديد"
Write-Host "  2) flutter doctor --android-licenses   (اقبل التراخيص)"
Write-Host "  3) .\scripts\build_play_release.ps1"

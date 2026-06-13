# بعد نشر GitHub Pages — ضبط رابط سياسة الخصوصية في .env
# الاستخدام:
#   .\scripts\set_privacy_url.ps1 -GitHubUser "اسمك" -RepoName "ampere"

param(
    [Parameter(Mandatory = $true)]
    [string]$GitHubUser,
    [string]$RepoName = "ampere"
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $projectRoot

$url = "https://$GitHubUser.github.io/$RepoName/privacy-policy.html"

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
}

$lines = Get-Content ".env"
$found = $false
$newLines = foreach ($line in $lines) {
    if ($line -match '^\s*PRIVACY_POLICY_URL=') {
        $found = $true
        "PRIVACY_POLICY_URL=$url"
    } else {
        $line
    }
}
if (-not $found) {
    $newLines += "PRIVACY_POLICY_URL=$url"
}

Set-Content -Path ".env" -Value $newLines -Encoding UTF8

Write-Host "تم ضبط الرابط في .env:" -ForegroundColor Green
Write-Host "  $url"
Write-Host ""
Write-Host "تحقق من المتصفح — يجب أن تفتح الصفحة بعد تفعيل GitHub Pages (قد يستغرق 1–3 دقائق)."

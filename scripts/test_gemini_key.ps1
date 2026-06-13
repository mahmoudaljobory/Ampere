# اختبار صلاحية مفتاح Gemini قبل تشغيل التطبيق
# الاستخدام:
#   .\scripts\test_gemini_key.ps1
#   .\scripts\test_gemini_key.ps1 -GeminiKey "مفتاحك"
#   .\scripts\test_gemini_key.ps1 -Retry

param(
    [string]$GeminiKey = "",
    [switch]$Retry
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $projectRoot

if ([string]::IsNullOrWhiteSpace($GeminiKey)) {
    if (Test-Path ".env") {
        Get-Content ".env" | ForEach-Object {
            if ($_ -match '^\s*GEMINI_KEY=(.+)$') { $GeminiKey = $Matches[1].Trim() }
        }
    }
}

if ([string]::IsNullOrWhiteSpace($GeminiKey)) {
    Write-Host "خطأ: GEMINI_KEY فارغ." -ForegroundColor Red
    Write-Host 'ضعه في .env أو مرّره: .\scripts\test_gemini_key.ps1 -GeminiKey "مفتاحك"'
    exit 1
}

$models = @(
    "gemini-2.5-flash",
    "gemini-2.0-flash",
    "gemini-1.5-flash"
)

function Invoke-GeminiTest {
    param([string]$Model, [string]$Key)

    $uri = "https://generativelanguage.googleapis.com/v1beta/models/${Model}:generateContent?key=$Key"
    $body = @{
        contents = @(
            @{
                parts = @(
                    @{ text = "رد بكلمة واحدة فقط: تم" }
                )
            }
        )
    } | ConvertTo-Json -Depth 6

    try {
        $response = Invoke-WebRequest -Uri $uri -Method Post -ContentType "application/json" -Body $body -UseBasicParsing -TimeoutSec 30
        $json = $response.Content | ConvertFrom-Json
        $text = $json.candidates[0].content.parts[0].text
        return @{
            Ok = $true
            Model = $Model
            Text = $text
            Status = 200
            Detail = ""
        }
    }
    catch {
        $status = 0
        $detail = $_.Exception.Message
        if ($_.Exception.Response) {
            $status = [int]$_.Exception.Response.StatusCode
            try {
                $stream = $_.Exception.Response.GetResponseStream()
                $reader = New-Object System.IO.StreamReader($stream)
                $detail = $reader.ReadToEnd()
                $reader.Close()
            }
            catch { }
        }
        return @{
            Ok = $false
            Model = $Model
            Text = ""
            Status = $status
            Detail = $detail
        }
    }
}

function Show-429Help {
    Write-Host ""
    Write-Host "═══ HTTP 429 = المفتاح يصل لـ Google لكن الحصة ممتلئة ═══" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "هذا ليس خطأ مفتاح خاطئ (ذلك يكون 400 أو 403)." -ForegroundColor Cyan
    Write-Host "الأسباب الشائعة:"
    Write-Host "  1) تجاوزت حد الطلبات في الدقيقة (RPM) — انتظر 1–2 دقيقة وأعد المحاولة"
    Write-Host "  2) انتهت الحصة اليومية المجانية لهذا النموذج"
    Write-Host "  3) الحساب الجديد أو المنطقة (العراق) قد يحتاج تفعيل فوترة بدون رسوم"
    Write-Host ""
    Write-Host "الحلول بالترتيب:"
    Write-Host "  أ) انتظر دقيقتين ثم: .\scripts\test_gemini_key.ps1 -Retry"
    Write-Host "  ب) راقب الاستخدام: https://aistudio.google.com/usage"
    Write-Host "  ج) في Google Cloud → APIs → Generative Language API → Quotas"
    Write-Host "  د) فعّل Billing على المشروع (لا يُخصم إلا بعد تجاوز الحصة المجانية):"
    Write-Host "     https://aistudio.google.com → Settings → Plan / Billing"
    Write-Host ""
}

Write-Host "جاري اختبار المفتاح مع Gemini API..." -ForegroundColor Cyan

if ($Retry) {
    Write-Host "انتظار 60 ثانية قبل إعادة المحاولة..." -ForegroundColor DarkYellow
    Start-Sleep -Seconds 60
}

foreach ($model in $models) {
    Write-Host "  → تجربة $model ..." -ForegroundColor DarkCyan
    $result = Invoke-GeminiTest -Model $model -Key $GeminiKey

    if ($result.Ok) {
        Write-Host ""
        Write-Host "نجح الاتصال عبر: $($result.Model)" -ForegroundColor Green
        Write-Host "رد النموذج: $($result.Text)"
        if ($model -ne "gemini-2.5-flash") {
            Write-Host ""
            Write-Host "ملاحظة: التطبيق يستخدم gemini-2.5-flash افتراضياً." -ForegroundColor Yellow
            Write-Host "يمكن تغييره في lib/core/config/app_config.dart"
        }
        exit 0
    }

    Write-Host "    فشل (HTTP $($result.Status))" -ForegroundColor DarkRed
    if ($result.Detail) {
        $short = $result.Detail
        if ($short.Length -gt 280) { $short = $short.Substring(0, 280) + "..." }
        Write-Host "    $short" -ForegroundColor DarkGray
    }

    if ($result.Status -eq 401 -or $result.Status -eq 403) {
        Write-Host ""
        Write-Host "المفتاح مرفوض — أنشئ مفتاحاً جديداً من:" -ForegroundColor Red
        Write-Host "  https://aistudio.google.com/apikey"
        exit 1
    }
}

Write-Host ""
Write-Host "فشل الاختبار على كل النماذج." -ForegroundColor Red
Show-429Help
exit 1

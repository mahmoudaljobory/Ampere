# دليل نشر أمبير على Google Play

**الإصدار:** 1.0.0 (1)  
**معرّف التطبيق:** `com.ampere.app`

---

## ما الذي تحتاج تجهيزه أنت (قائمة المالك)

### أولوية 1 — لا يُنشر بدونها

| # | المطلوب منك | لماذا | أين تحصل عليه |
|---|-------------|--------|----------------|
| 1 | **حساب Google Play Console** | رفع التطبيق | [play.google.com/console](https://play.google.com/console) — رسوم تسجيل ~25$ مرة واحدة |
| 2 | **Keystore للتوقيع** (ملف `.jks`) | Google Play يشترط توقيع Release | أنشئه محلياً (الأوامر أدناه) — **احفظه ولا تفقده أبداً** |
| 3 | **`android/key.properties`** | ربط Keystore بالبناء | انسخ من `key.properties.example` |
| 4 | **`GEMINI_KEY`** | تشغيل «عين أمبير» وكاشف الغش الحقيقي | [aistudio.google.com/apikey](https://aistudio.google.com/apikey) |
| 5 | **رابط سياسة الخصوصية** (`PRIVACY_POLICY_URL`) | إلزامي في Play Console (كاميرا + إنترنت) | الملف الجاهز: `docs/privacy-policy.html` — راجع `docs/PRIVACY_POLICY_SETUP.md` |
| 6 | **بريد الدعم** (`SUPPORT_EMAIL`) | إلزامي في متجر التطبيقات | بريدك الرسمي |

### أولوية 2 — لمتجر احترافي (ليست مفاتيح API)

| # | المطلوب | المواصفات |
|---|---------|-----------|
| 7 | **أيقونة التطبيق** | 512×512 PNG — شعار البرق ⚡ |
| 8 | **Feature Graphic** | 1024×500 PNG |
| 9 | **لقطات شاشة** | 4–8 صور من هاتف حقيقي (عربي RTL) |
| 10 | **وصف قصير + طويل** | عربي — يوضح: حاسبة أمبير، فاتورة، دليل، عين أمبير |
| 11 | **تصنيف المحتوى** | IARC questionnaire في Play Console |
| 12 | **سياسة البيانات** | اذكر: كاميرا (لوحة الجهاز)، إنترنت (Gemini)، تخزين محلي |

### أولوية 3 — بعد الإطلاق (اختياري الآن)

| المفتاح | الغرض |
|---------|--------|
| `SUPABASE_URL` + `SUPABASE_ANON_KEY` | دليل حي + تقييمات + خريطة قطع جماعية |
| `SOLARMAN_APP_ID` + `SOLARMAN_APP_SECRET` | ربط انفرتر سحابي |
| `GOOGLE_MAPS_API_KEY` | خريطة مدمجة (حالياً رابط ويب فقط) |

---

## الخطوة 1: إنشاء Keystore (مرة واحدة)

**الطريقة السريعة (موصى بها):**

```powershell
cd ampere
.\scripts\create_keystore.ps1
```

السكربت يطلب كلمات السر ويُنشئ تلقائياً:
- `upload-keystore.jks`
- `android/key.properties`

**أو يدوياً** من PowerShell داخل مجلد `ampere`:

```powershell
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ampere-upload
```

ثم أنشئ `android/key.properties`:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=ampere-upload
storeFile=../upload-keystore.jks
```

> احفظ `upload-keystore.jks` وكلمات السر في مكان آمن (مدير كلمات سر + نسخة احتياطية). فقدانها = لا يمكنك تحديث التطبيق على Play.

---

## الخطوة 2: بناء ملف النشر (AAB)

```powershell
cd ampere
flutter build appbundle --release --dart-define=GEMINI_KEY=مفتاحك_هنا --dart-define=SUPPORT_EMAIL=بريدك@domain.com --dart-define=PRIVACY_POLICY_URL=https://رابط-الخصوصية
```

الملف الناتج:

```
build/app/outputs/bundle/release/app-release.aab
```

ارفع هذا الملف في Play Console → **Production** → **Create new release**.

---

## الخطوة 3: إعداد Play Console

1. **إنشاء تطبيق** → اسم «أمبير» → لغة افتراضية: العربية
2. **App integrity** → تفعيل Play App Signing (موصى به)
3. **Store listing** → الوصف + الأيقونات + اللقطات
4. **Privacy policy** → الصق رابط `PRIVACY_POLICY_URL`
5. **App content**:
   - يجمع بيانات؟ **نعم** (صور الكاميرا تُرسل لـ Google Gemini عند استخدام الماسح)
   - الإعلانات؟ **لا** (حالياً)
   - الجمهور المستهدف: عام
6. **Data safety** (مهم):

| نوع البيانات | يجمع؟ | يُشارك؟ | الغرض |
|--------------|-------|---------|--------|
| صور (لوحة الجهاز) | نعم، عند الطلب | نعم → Google Gemini API | قراءة المواصفات |
| معلومات الجهاز المحلية | نعم | لا | حفظ ملف البيت محلياً |
| الموقع | لا (حالياً) | — | — |

7. **الأذونات المعلنة** في التطبيق:
   - `INTERNET` — حاسبة + Gemini + مشاركة
   - `CAMERA` — عين أمبير
   - `READ_MEDIA_IMAGES` — اختيار صورة من المعرض

---

## ماذا يعمل بدون مفاتيح إضافية؟

| الميزة | بدون GEMINI_KEY | بدون خادم |
|--------|-----------------|-----------|
| حاسبة التبريد/الأمبير/الفاتورة | ✅ | ✅ |
| ملف بيتي + ورقة الحقيقة | ✅ | ✅ |
| دليل المعارض | ✅ (بيانات محلية/أدمن) | ✅ |
| عين أمبير | ⚠️ وضع تجريبي فقط | ✅ |
| خريطة القطع | ✅ (محلي على الجهاز) | ⚠️ لا مزامنة بين المستخدمين |

---

## قائمة تحقق سريعة قبل الرفع

- [ ] `upload-keystore.jks` + `key.properties` جاهزان
- [ ] `GEMINI_KEY` مفعّل في أمر البناء
- [ ] رابط سياسة الخصوصية يعمل
- [ ] `flutter test` ناجح
- [ ] تجربة على هاتف أندرويد حقيقي (كاميرا + واتساب + مشاركة)
- [ ] لقطات شاشة عربية جاهزة
- [ ] `version` في `pubspec.yaml` محدّث (حالياً `1.0.0+1`)

---

## تحديثات لاحقة

عند كل تحديث على Play:

1. زِد `version` في `pubspec.yaml` — مثال: `1.0.1+2` (الرقم بعد + هو `versionCode`)
2. أعد البناء بنفس أمر `appbundle`
3. ارفع AAB جديد في Play Console

```yaml
# pubspec.yaml
version: 1.0.1+2   # 1.0.1 للمستخدم، +2 لـ Google Play
```

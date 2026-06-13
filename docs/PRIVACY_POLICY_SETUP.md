# نشر سياسة الخصوصية لأمبير

الملف الجاهز: **`docs/privacy-policy.html`**

## قبل النشر — عدّل هذا السطر

افتح الملف وغيّر البريد من `support@ampere.iq` إلى بريدك الرسمي.

---

## خيارات النشر (اختر واحداً)

### أ) GitHub Pages (مجاني)

1. ارفع المشروع إلى GitHub
2. Settings → Pages → Source: `main` / مجلد `/docs`
3. الرابط سيكون مثل:
   ```
   https://اسم-المستخدم.github.io/ampere/privacy-policy.html
   ```
4. ضع الرابط في `.env`:
   ```
   PRIVACY_POLICY_URL=https://اسم-المستخدم.github.io/ampere/privacy-policy.html
   ```

### ب) Notion (سريع)

1. أنشئ صفحة جديدة في Notion
2. انسخ محتوى السياسة من الملف أو ارفع HTML
3. Share → Publish to web
4. انسخ الرابط العام إلى `PRIVACY_POLICY_URL`

### ج) موقعك الخاص

ارفع `privacy-policy.html` إلى استضافتك، مثلاً:
```
https://ampere.iq/privacy-policy.html
```

---

## بعد النشر

```powershell
# في .env
PRIVACY_POLICY_URL=https://رابطك-هنا

# عند البناء
flutter build appbundle --release `
  --dart-define=GEMINI_KEY=مفتاحك `
  --dart-define=PRIVACY_POLICY_URL=https://رابطك `
  --dart-define=SUPPORT_EMAIL=بريدك@domain.com
```

وفي **Google Play Console** → Store listing → Privacy policy → الصق نفس الرابط.

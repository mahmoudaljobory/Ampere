import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../domain/scan_result.dart';

/// خدمة «عين أمبير»: ترسل صورة لوحة المواصفات إلى Gemini Flash
/// وتستلم البيانات مهيكلة بصيغة JSON.
class GeminiScanService {
  static const _prompt = '''
أنت خبير أجهزة كهربائية في السوق العراقي. اقرأ لوحة المواصفات (Name Plate) في الصورة واستخرج البيانات.
أجب بـ JSON فقط بدون أي نص آخر وبدون Markdown، بهذا الشكل بالضبط:
{"name":"اسم الجهاز بالعربية","brand":"الماركة","model":"رقم الموديل","watts":0,"volts":220,"amps":0,"category":"تبريد|مطبخ|غسيل وماء|ترفيه ومكتب|إنارة ومتفرقات|طاقة شمسية","notes":"أي ملاحظة مهمة كنوع الغاز أو كونه انفرتر","confidence":0.0}
- إن وجدت القدرة بالـ kW حوّلها لواط. إن وجدت BTU للمكيفات قدّر الواط (عادي: BTU÷9، انفرتر: BTU÷12.5).
- إن لم تجد الواط لكن وجدت الأمبير والفولت: watts = volts × amps.
- confidence بين 0 و 1 حسب وضوح اللوحة.
''';

  Future<ScanResult> analyzePlate(List<int> imageBytes) async {
    if (!AppConfig.hasGeminiKey) {
      // وضع تجريبي بدون مفتاح: نتيجة توضيحية لاختبار الواجهة
      await Future<void>.delayed(const Duration(seconds: 2));
      return const ScanResult(
        name: 'سبلت 1.5 طن انفرتر (وضع تجريبي)',
        brand: 'Demo',
        model: 'GWH18',
        watts: 1450,
        amps: 6.6,
        category: 'تبريد',
        notes: 'أضف GEMINI_KEY عند التشغيل لتفعيل المسح الحقيقي',
        confidence: 0.99,
      );
    }

    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/${AppConfig.geminiModel}:generateContent?key=${AppConfig.geminiApiKey}');

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': _prompt},
            {
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Encode(imageBytes),
              }
            }
          ]
        }
      ],
      'generationConfig': {'temperature': 0.1}
    });

    final http.Response res;
    try {
      res = await http
          .post(uri,
              headers: {'Content-Type': 'application/json'}, body: body)
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw ScanException('انتهت مهلة الاتصال — تحقق من الإنترنت وحاول مجدداً');
    }

    if (res.statusCode != 200) {
      throw ScanException('فشل الاتصال بالخدمة (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final text = (((data['candidates'] as List?)?.first?['content']?['parts']
            as List?)?.first?['text'] ?? '') as String;
    if (text.isEmpty) throw ScanException('لم تصل قراءة من الخدمة');

    final clean = text
        .replaceAll(RegExp(r'```json|```'), '')
        .trim();
    try {
      return ScanResult.fromJson(jsonDecode(clean) as Map<String, dynamic>);
    } catch (_) {
      throw ScanException('تعذر فهم اللوحة — جرّب صورة أوضح وأقرب');
    }
  }
}

class ScanException implements Exception {
  ScanException(this.message);
  final String message;
  @override
  String toString() => message;
}

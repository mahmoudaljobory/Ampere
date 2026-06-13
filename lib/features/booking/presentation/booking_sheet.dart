import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../directory/domain/listing.dart';
import '../../directory/presentation/directory_screen.dart' show launchWhatsapp;

/// حجز خدمة بسعر ثابت — يولّد رسالة واتساب مع رقم حجز.
class BookingSheet extends StatefulWidget {
  const BookingSheet({super.key, required this.tech});
  final Technician tech;

  @override
  State<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<BookingSheet> {
  late String _service = widget.tech.fixedRates.keys.first;
  final _name = TextEditingController();
  final _area = TextEditingController(text: 'بغداد');
  final _note = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _price => widget.tech.fixedRates[_service] ?? 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('حجز بسعر ثابت',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'السعر معلن مسبقاً — لا مساومة عند الباب. بعد التنفيذ يصير تقييمك «تجربة موثقة».',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _service,
            decoration: const InputDecoration(labelText: 'الخدمة'),
            items: widget.tech.fixedRates.keys
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text('$s — ${iqd(widget.tech.fixedRates[s]!)}'),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _service = v ?? _service),
          ),
          const SizedBox(height: 12),
          Text(iqd(_price),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AmpereColors.volt, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'اسمك')),
          TextField(
              controller: _area,
              decoration: const InputDecoration(labelText: 'المنطقة')),
          TextField(
              controller: _note,
              decoration:
                  const InputDecoration(labelText: 'ملاحظة (اختياري)')),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              final ref =
                  'AMP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
              final msg = StringBuffer()
                ..writeln('السلام عليكم ${widget.tech.name}،')
                ..writeln('حجز عبر تطبيق أمبير ⚡')
                ..writeln('رقم الحجز: $ref')
                ..writeln('الخدمة: $_service')
                ..writeln('السعر الثابت: ${iqd(_price)}')
                ..writeln('الاسم: ${_name.text.trim().isEmpty ? "—" : _name.text.trim()}')
                ..writeln('المنطقة: ${_area.text.trim()}');
              if (_note.text.trim().isNotEmpty) {
                msg.writeln('ملاحظة: ${_note.text.trim()}');
              }
              msg.writeln('\nأوافق على السعر المعلن — بدون زيادة عند الوصول.');
              final phone = widget.tech.whatsapp ?? widget.tech.phone;
              launchWhatsapp(phone, text: msg.toString());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم إرسال الحجز $ref — السعر ${iqd(_price)} ثابت'),
                ),
              );
            },
            icon: const Icon(Icons.verified),
            label: const Text('أكّد الحجز وافتح واتساب'),
          ),
        ],
      ),
    );
  }
}

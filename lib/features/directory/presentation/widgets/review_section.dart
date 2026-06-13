import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/listing.dart';

/// قسم التقييمات — يُستخدم لشاشتي المعارض والفنيين.
///
/// ⚠️ مبدأ حديدي: لا يوجد هنا أي إجراء "حذف" أو "تعديل" متاح لصاحب
/// النشاط. المسار الوحيد هو "الإبلاغ عن مشكلة" الذي يفتح نموذج شكوى
/// تُراجعه إدارة أمبير — التقييمات المعروضة هي سجل دائم يبني المصداقية.
class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key, required this.reviews, required this.targetName});
  final List<Review> reviews;
  final String targetName;

  double get _avg => reviews.isEmpty
      ? 0
      : reviews.fold(0, (s, r) => s + r.rating) / reviews.length;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Text('التقييمات (${reviews.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          if (reviews.isNotEmpty) ...[
            const Icon(Icons.star, size: 18, color: AmpereColors.warn),
            const SizedBox(width: 4),
            Text(_avg.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ]),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AmpereColors.charge.withOpacity(.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            const Icon(Icons.shield_outlined, size: 18, color: AmpereColors.charge),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'تقييمات حقيقية ومحفوظة — لا يمكن لأي نشاط حذفها أو تعديلها.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        if (reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('لا توجد تقييمات بعد — كن أول من يقيّم بعد تجربتك.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AmpereColors.darkMuted)),
          )
        else
          ...reviews.map((r) => _ReviewTile(review: r)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _openAddReview(context),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('أضف تقييمك'),
            ),
          ),
          const SizedBox(width: 10),
          TextButton.icon(
            onPressed: () => _openReportSheet(context),
            icon: const Icon(Icons.flag_outlined, size: 18),
            label: const Text('إبلاغ عن مشكلة'),
            style: TextButton.styleFrom(foregroundColor: AmpereColors.darkMuted),
          ),
        ]),
      ],
    );
  }

  void _openAddReview(BuildContext context) {
    int rating = 5;
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('تقييمك لـ $targetName',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final filled = i < rating;
                  return IconButton(
                    onPressed: () => setSheet(() => rating = i + 1),
                    icon: Icon(filled ? Icons.star : Icons.star_border,
                        color: AmpereColors.warn, size: 32),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'اكتب تجربتك (اختياري)'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'شكراً لتقييمك — سيُنشر بعد ربط الخادم في الإصدار القادم')));
                },
                child: const Text('نشر التقييم'),
              ),
              const SizedBox(height: 4),
              Text(
                'تقييمك يُنشر كما هو ولا يمكن حذفه من قبل النشاط — هذا ما يبني الثقة لكل المستخدمين.',
                style: Theme.of(ctx)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AmpereColors.darkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openReportSheet(BuildContext context) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('إبلاغ إدارة أمبير',
                style: Theme.of(ctx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'هذا المسار للإبلاغ عن معلومة خاطئة أو تقييم مخالف — '
              'لا يحذف أي تقييم تلقائياً، بل يُراجَع من فريقنا للحفاظ على مصداقية الجميع.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'وضّح المشكلة'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إرسال بلاغك للمراجعة')));
              },
              child: const Text('إرسال البلاغ'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM yyyy', 'ar');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AmpereColors.volt.withOpacity(.12),
            child: Text(review.authorName.characters.first,
                style: const TextStyle(color: AmpereColors.volt)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(review.authorName,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (review.verifiedPurchase) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AmpereColors.charge.withOpacity(.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('تجربة موثقة',
                          style: TextStyle(fontSize: 10, color: AmpereColors.charge)),
                    ),
                  ],
                  const Spacer(),
                  Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        i < review.rating ? Icons.star : Icons.star_border,
                        size: 14,
                        color: AmpereColors.warn,
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 2),
                Text(review.comment, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 2),
                Text(df.format(review.date),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AmpereColors.darkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

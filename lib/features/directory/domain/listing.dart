import 'package:equatable/equatable.dart';

/// ============ كيانات دليل المعارض والفنيين ============
///
/// ⚠️ مبدأ حديدي (Iron Rule): التقييمات لا تُعدّل ولا تُحذف من قبل
/// المعارض/الفنيين أو حساباتهم المشتركة. أي زر "تواصل مع الإدارة"
/// هو المسار الوحيد لرفع شكوى على تقييم — لا توجد API لحذفه مباشرة.
/// الاشتراك المدفوع يشتري الظهور والشارة والإحصائيات فقط، أبداً لا يشتري
/// أو يؤثر على نص أو تقييم التقييمات نفسها.

enum BusinessCategory {
  cooling('تبريد وتكييف'),
  electronics('أجهزة كهربائية'),
  solar('طاقة شمسية'),
  spareParts('قطع غيار'),
  generator('مولدات وأمبير');

  const BusinessCategory(this.label);
  final String label;
}

class Review extends Equatable {
  const Review({
    required this.id,
    required this.authorName,
    required this.rating, // 1-5
    required this.comment,
    required this.date,
    this.verifiedPurchase = false,
  });

  final String id;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime date;
  final bool verifiedPurchase;

  /// لا يوجد toJson لحذف/تعديل عمداً من جهة العميل — الأدمن فقط يعدّل.
  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'rating': rating,
        'comment': comment,
        'date': date.toIso8601String(),
        'verifiedPurchase': verifiedPurchase,
      };

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        id: j['id'] as String,
        authorName: j['authorName'] as String,
        rating: (j['rating'] as num).toInt(),
        comment: j['comment'] as String,
        date: DateTime.parse(j['date'] as String),
        verifiedPurchase: (j['verifiedPurchase'] as bool?) ?? false,
      );

  @override
  List<Object?> get props => [id];
}

class Listing extends Equatable {
  const Listing({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.whatsapp,
    this.brands = const [],
    this.priceLevel = 2, // 1-3 (اقتصادي/متوسط/مرتفع)
    this.reviews = const [],
    this.verified = false, // شارة "موثّق" — اشتراك مدفوع
    this.featured = false, // ظهور متقدم — اشتراك مدفوع
    this.openHours = '٩ص - ٦م',
    this.priority = 0,
  });

  final String id;
  final String name;
  final BusinessCategory category;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final String? whatsapp;
  final List<String> brands;
  final int priceLevel;
  final List<Review> reviews;
  final bool verified;
  final bool featured;
  final String openHours;
  final int priority;

  double get avgRating => reviews.isEmpty
      ? 0
      : reviews.fold(0, (s, r) => s + r.rating) / reviews.length;

  int get reviewCount => reviews.length;

  String get priceLabel => '\$' * priceLevel;

  Listing copyWith({
    String? id,
    String? name,
    BusinessCategory? category,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    String? whatsapp,
    List<String>? brands,
    int? priceLevel,
    List<Review>? reviews,
    bool? verified,
    bool? featured,
    String? openHours,
    int? priority,
  }) =>
      Listing(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        address: address ?? this.address,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        phone: phone ?? this.phone,
        whatsapp: whatsapp ?? this.whatsapp,
        brands: brands ?? this.brands,
        priceLevel: priceLevel ?? this.priceLevel,
        reviews: reviews ?? this.reviews,
        verified: verified ?? this.verified,
        featured: featured ?? this.featured,
        openHours: openHours ?? this.openHours,
        priority: priority ?? this.priority,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'phone': phone,
        'whatsapp': whatsapp,
        'brands': brands,
        'priceLevel': priceLevel,
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'verified': verified,
        'featured': featured,
        'openHours': openHours,
        'priority': priority,
      };

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
        id: j['id'] as String,
        name: j['name'] as String,
        category: BusinessCategory.values
            .byName(j['category'] as String),
        address: j['address'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        phone: j['phone'] as String,
        whatsapp: j['whatsapp'] as String?,
        brands: (j['brands'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        priceLevel: (j['priceLevel'] as num?)?.toInt() ?? 2,
        reviews: (j['reviews'] as List<dynamic>?)
                ?.map((e) => Review.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        verified: (j['verified'] as bool?) ?? false,
        featured: (j['featured'] as bool?) ?? false,
        openHours: (j['openHours'] as String?) ?? '٩ص - ٦م',
        priority: (j['priority'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [id];
}

class Technician extends Equatable {
  const Technician({
    required this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    this.whatsapp,
    required this.fixedRates,
    this.reviews = const [],
    this.verified = false,
    this.yearsExperience = 1,
    this.areas = const [],
    this.priority = 0,
  });

  final String id;
  final String name;
  final BusinessCategory specialty;
  final String phone;
  final String? whatsapp;
  final Map<String, int> fixedRates;
  final List<Review> reviews;
  final bool verified;
  final int yearsExperience;
  final List<String> areas;
  final int priority;

  double get avgRating => reviews.isEmpty
      ? 0
      : reviews.fold(0, (s, r) => s + r.rating) / reviews.length;

  int get reviewCount => reviews.length;

  Technician copyWith({
    String? id,
    String? name,
    BusinessCategory? specialty,
    String? phone,
    String? whatsapp,
    Map<String, int>? fixedRates,
    List<Review>? reviews,
    bool? verified,
    int? yearsExperience,
    List<String>? areas,
    int? priority,
  }) =>
      Technician(
        id: id ?? this.id,
        name: name ?? this.name,
        specialty: specialty ?? this.specialty,
        phone: phone ?? this.phone,
        whatsapp: whatsapp ?? this.whatsapp,
        fixedRates: fixedRates ?? this.fixedRates,
        reviews: reviews ?? this.reviews,
        verified: verified ?? this.verified,
        yearsExperience: yearsExperience ?? this.yearsExperience,
        areas: areas ?? this.areas,
        priority: priority ?? this.priority,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'specialty': specialty.name,
        'phone': phone,
        'whatsapp': whatsapp,
        'fixedRates':
            fixedRates.map((k, v) => MapEntry(k, v)),
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'verified': verified,
        'yearsExperience': yearsExperience,
        'areas': areas,
        'priority': priority,
      };

  factory Technician.fromJson(Map<String, dynamic> j) => Technician(
        id: j['id'] as String,
        name: j['name'] as String,
        specialty: BusinessCategory.values
            .byName(j['specialty'] as String),
        phone: j['phone'] as String,
        whatsapp: j['whatsapp'] as String?,
        fixedRates: (j['fixedRates'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        ),
        reviews: (j['reviews'] as List<dynamic>?)
                ?.map((e) => Review.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        verified: (j['verified'] as bool?) ?? false,
        yearsExperience: (j['yearsExperience'] as num?)?.toInt() ?? 1,
        areas: (j['areas'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        priority: (j['priority'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [id];
}

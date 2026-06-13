import 'package:equatable/equatable.dart';

/// ميزات التطبيق القابلة للتفعيل/الإيقاف من لوحة الأدمن.
enum AppFeature {
  cooling('حاسبة التبريد', 'cooling'),
  ampere('حاسبة الأمبير', 'ampere'),
  solar('الطاقة الشمسية', 'solar'),
  directory('دليل المعارض', 'directory'),
  profile('ملف بيتي', 'profile'),
  scanner('عين أمبير', 'scanner'),
  monitor('مراقبة المنظومة', 'monitor'),
  solarGuide('دليل الطاقة الشمسية', 'solar_guide'),
  reportShare('مشاركة التقارير', 'report_share');

  const AppFeature(this.label, this.key);
  final String label;
  final String key;
}

/// تسلسل الدخول السري: الأمبير → الشمسية → التبريد → بيتي → الدليل
const kSecretTabSequence = [1, 2, 0, 4, 3];

/// نمط البرق الافتراضي على شبكة 3×3 (من أعلى-يسار إلى أسفل-يمين).
const kDefaultAdminPattern = [0, 1, 2, 5, 8, 7, 6, 3, 4];

class PromoBanner extends Equatable {
  const PromoBanner({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.backgroundHex = '#03252B',
    this.accentHex = '#00E5FF',
    this.actionLabel,
    this.actionRoute,
    this.placements = const ['global'],
    this.active = true,
    this.priority = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final String backgroundHex;
  final String accentHex;
  final String? actionLabel;
  final String? actionRoute;
  final List<String> placements;
  final bool active;
  final int priority;

  PromoBanner copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? backgroundHex,
    String? accentHex,
    String? actionLabel,
    String? actionRoute,
    List<String>? placements,
    bool? active,
    int? priority,
  }) =>
      PromoBanner(
        id: id ?? this.id,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        backgroundHex: backgroundHex ?? this.backgroundHex,
        accentHex: accentHex ?? this.accentHex,
        actionLabel: actionLabel ?? this.actionLabel,
        actionRoute: actionRoute ?? this.actionRoute,
        placements: placements ?? this.placements,
        active: active ?? this.active,
        priority: priority ?? this.priority,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'backgroundHex': backgroundHex,
        'accentHex': accentHex,
        'actionLabel': actionLabel,
        'actionRoute': actionRoute,
        'placements': placements,
        'active': active,
        'priority': priority,
      };

  factory PromoBanner.fromJson(Map<String, dynamic> j) => PromoBanner(
        id: j['id'] as String,
        title: j['title'] as String,
        subtitle: (j['subtitle'] as String?) ?? '',
        backgroundHex: (j['backgroundHex'] as String?) ?? '#03252B',
        accentHex: (j['accentHex'] as String?) ?? '#00E5FF',
        actionLabel: j['actionLabel'] as String?,
        actionRoute: j['actionRoute'] as String?,
        placements: (j['placements'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const ['global'],
        active: (j['active'] as bool?) ?? true,
        priority: (j['priority'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [id];
}

class PromoAnnouncement extends Equatable {
  const PromoAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    this.icon = 'campaign',
    this.active = true,
    this.priority = 0,
  });

  final String id;
  final String title;
  final String body;
  final String icon;
  final bool active;
  final int priority;

  PromoAnnouncement copyWith({
    String? id,
    String? title,
    String? body,
    String? icon,
    bool? active,
    int? priority,
  }) =>
      PromoAnnouncement(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        icon: icon ?? this.icon,
        active: active ?? this.active,
        priority: priority ?? this.priority,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'icon': icon,
        'active': active,
        'priority': priority,
      };

  factory PromoAnnouncement.fromJson(Map<String, dynamic> j) =>
      PromoAnnouncement(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        icon: (j['icon'] as String?) ?? 'campaign',
        active: (j['active'] as bool?) ?? true,
        priority: (j['priority'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [id];
}

class AdminState extends Equatable {
  const AdminState({
    this.isAuthenticated = false,
    this.featureFlags = const {},
    this.banners = const [],
    this.announcements = const [],
    this.sessionExpiresAt,
  });

  final bool isAuthenticated;
  final Map<String, bool> featureFlags;
  final List<PromoBanner> banners;
  final List<PromoAnnouncement> announcements;
  final DateTime? sessionExpiresAt;

  bool isFeatureEnabled(AppFeature f) => featureFlags[f.key] ?? true;

  List<PromoBanner> activeBannersFor(String placement) => banners
      .where((b) => b.active && b.placements.contains(placement))
      .toList()
    ..sort((a, b) => b.priority.compareTo(a.priority));

  AdminState copyWith({
    bool? isAuthenticated,
    Map<String, bool>? featureFlags,
    List<PromoBanner>? banners,
    List<PromoAnnouncement>? announcements,
    DateTime? sessionExpiresAt,
    bool clearSession = false,
  }) =>
      AdminState(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        featureFlags: featureFlags ?? this.featureFlags,
        banners: banners ?? this.banners,
        announcements: announcements ?? this.announcements,
        sessionExpiresAt:
            clearSession ? null : (sessionExpiresAt ?? this.sessionExpiresAt),
      );

  @override
  List<Object?> get props =>
      [isAuthenticated, featureFlags, banners, announcements, sessionExpiresAt];
}

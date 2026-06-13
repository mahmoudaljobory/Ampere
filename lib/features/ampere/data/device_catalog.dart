import '../domain/device.dart';

/// مكتبة الأجهزة الشائعة في السوق العراقي — قيم استهلاك نموذجية.
/// surgeFactor: معامل تيار الإقلاع (ضواغط ومحركات).
const List<Device> deviceCatalog = [
  // تبريد
  Device(id: 'split_1', name: 'سبلت 1 طن (عادي)', category: 'تبريد', watts: 1300, surgeFactor: 3),
  Device(id: 'split_1_inv', name: 'سبلت 1 طن (انفرتر)', category: 'تبريد', watts: 950, surgeFactor: 1.5),
  Device(id: 'split_15', name: 'سبلت 1.5 طن (عادي)', category: 'تبريد', watts: 1950, surgeFactor: 3),
  Device(id: 'split_15_inv', name: 'سبلت 1.5 طن (انفرتر)', category: 'تبريد', watts: 1400, surgeFactor: 1.5),
  Device(id: 'split_2', name: 'سبلت 2 طن (عادي)', category: 'تبريد', watts: 2600, surgeFactor: 3),
  Device(id: 'split_2_inv', name: 'سبلت 2 طن (انفرتر)', category: 'تبريد', watts: 1900, surgeFactor: 1.5),
  Device(id: 'window_15', name: 'مكيف شباك 1.5 طن', category: 'تبريد', watts: 2000, surgeFactor: 3),
  Device(id: 'desert_cooler', name: 'مبردة هواء (صحراوية)', category: 'تبريد', watts: 280, surgeFactor: 2),
  Device(id: 'ceiling_fan', name: 'مروحة سقفية', category: 'تبريد', watts: 75),
  Device(id: 'stand_fan', name: 'مروحة عمودية', category: 'تبريد', watts: 60),

  // مطبخ
  Device(id: 'fridge_16', name: 'ثلاجة 16 قدم', category: 'مطبخ', watts: 200, surgeFactor: 3),
  Device(id: 'freezer', name: 'مجمدة (فريزر)', category: 'مطبخ', watts: 250, surgeFactor: 3),
  Device(id: 'microwave', name: 'مايكرويف', category: 'مطبخ', watts: 1200),
  Device(id: 'kettle', name: 'غلاية ماء', category: 'مطبخ', watts: 1800),
  Device(id: 'cooker', name: 'طباخ كهربائي (عين واحدة)', category: 'مطبخ', watts: 1500),
  Device(id: 'oven', name: 'فرن كهربائي', category: 'مطبخ', watts: 2200),
  Device(id: 'dishwasher', name: 'غسالة صحون', category: 'مطبخ', watts: 1300, surgeFactor: 2),

  // غسيل وماء
  Device(id: 'washer_cold', name: 'غسالة اوتوماتيك (بدون تسخين)', category: 'غسيل وماء', watts: 500, surgeFactor: 2),
  Device(id: 'washer_hot', name: 'غسالة اوتوماتيك (مع تسخين)', category: 'غسيل وماء', watts: 2000, surgeFactor: 2),
  Device(id: 'water_heater', name: 'سخان ماء (گيزر)', category: 'غسيل وماء', watts: 1500),
  Device(id: 'water_pump', name: 'مضخة ماء 1 حصان', category: 'غسيل وماء', watts: 750, surgeFactor: 3),
  Device(id: 'iron', name: 'مكواة', category: 'غسيل وماء', watts: 1600),

  // ترفيه ومكتب
  Device(id: 'tv_55', name: 'شاشة 55 بوصة', category: 'ترفيه ومكتب', watts: 120),
  Device(id: 'tv_32', name: 'شاشة 32 بوصة', category: 'ترفيه ومكتب', watts: 55),
  Device(id: 'receiver', name: 'رسيفر', category: 'ترفيه ومكتب', watts: 20),
  Device(id: 'router', name: 'راوتر إنترنت', category: 'ترفيه ومكتب', watts: 15),
  Device(id: 'pc', name: 'كمبيوتر مكتبي', category: 'ترفيه ومكتب', watts: 350),
  Device(id: 'laptop', name: 'لابتوب', category: 'ترفيه ومكتب', watts: 65),
  Device(id: 'ps5', name: 'بليستيشن 5', category: 'ترفيه ومكتب', watts: 200),

  // إنارة ومتفرقات
  Device(id: 'led_bulb', name: 'لمبة LED', category: 'إنارة ومتفرقات', watts: 10),
  Device(id: 'led_strip', name: 'شريط إنارة LED', category: 'إنارة ومتفرقات', watts: 25),
  Device(id: 'hair_dryer', name: 'سشوار', category: 'إنارة ومتفرقات', watts: 1800),
  Device(id: 'vacuum', name: 'مكنسة كهربائية', category: 'إنارة ومتفرقات', watts: 1400, surgeFactor: 2),
  Device(id: 'charger', name: 'شاحن موبايل', category: 'إنارة ومتفرقات', watts: 20),
  Device(id: 'heater', name: 'صوبة كهربائية (شتاء)', category: 'إنارة ومتفرقات', watts: 2000),
];

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/logger.dart';
import '../domain/home_device.dart';

/// تخزين محلي لملف البيت — يعمل بدون إنترنت وبدون تسجيل حساب
/// (مبدأ No Mandatory Registration لتسريع النمو).
class ProfileRepository {
  ProfileRepository._(this._prefs);
  final SharedPreferences _prefs;

  static const _kDevices = 'home_devices';
  static const _kNationalAmps = 'national_amps';
  static const _kGeneratorAmps = 'generator_amps';
  static const _kAmpPrice = 'amp_price';
  static const _kNationalHours = 'national_hours';

  static Future<ProfileRepository> create() async =>
      ProfileRepository._(await SharedPreferences.getInstance());

  List<HomeDevice> loadDevices() {
    final raw = _prefs.getString(_kDevices);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => HomeDevice.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      AppLogger.error('ProfileRepo', 'corrupt device data — resetting', e, st);
      _prefs.remove(_kDevices);
      return [];
    }
  }

  Future<void> saveDevices(List<HomeDevice> devices) async {
    await _prefs.setString(
        _kDevices, jsonEncode(devices.map((d) => d.toJson()).toList()));
  }

  double get nationalAmps => _prefs.getDouble(_kNationalAmps) ?? 32;
  double get generatorAmps => _prefs.getDouble(_kGeneratorAmps) ?? 10;
  double get ampPrice => _prefs.getDouble(_kAmpPrice) ?? 12000;
  double get nationalHoursPerDay =>
      _prefs.getDouble(_kNationalHours) ?? 12;

  Future<void> saveCapacity({
    required double national,
    required double generator,
    required double ampPrice,
    required double nationalHours,
  }) async {
    await _prefs.setDouble(_kNationalAmps, national);
    await _prefs.setDouble(_kGeneratorAmps, generator);
    await _prefs.setDouble(_kAmpPrice, ampPrice);
    await _prefs.setDouble(_kNationalHours, nationalHours);
  }
}

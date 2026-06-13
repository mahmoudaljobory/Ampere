import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../domain/telemetry.dart';

/// ============ مصادر بيانات الانفرتر ============
///
/// طرق الربط المتاحة عالمياً والمدعومة هنا:
/// 1) Modbus TCP محلياً عبر الواي فاي (مطبّق بالكامل أدناه):
///    يعمل مع الانفرترات ذات منفذ LAN/WiFi المباشر، أو عبر محوّل
///    RS485→WiFi رخيص (مثل Elfin EW11) يوصل بمنفذ RS485 في أي انفرتر هجين.
/// 2) سحابة الشركة المصنّعة (هيكل جاهز): Solarman/Deye Cloud، Growatt
///    ShinePhone — تحتاج مفاتيح API من المنصة وتُفعّل في CloudSource.
/// 3) وضع تجريبي ببيانات حية محاكاة ليعمل التطبيق فوراً بدون عتاد.

abstract class InverterSource {
  String get label;
  Future<void> connect();
  Future<SolarTelemetry> read();
  Future<void> disconnect();
}

/// ---------- 1) Modbus TCP عبر الشبكة المحلية ----------

/// خريطة سجلات قابلة للتبديل حسب ماركة الانفرتر.
/// ⚠️ العناوين أدناه شائعة لكن تختلف بين الموديلات — راجع وثيقة
/// Modbus الخاصة بانفرترك وعدّلها من شاشة الإعدادات أو من هنا.
class RegisterMap {
  const RegisterMap({
    required this.name,
    required this.pvPower,
    required this.batterySoc,
    required this.batteryPower,
    required this.loadPower,
    required this.gridPower,
    this.scale = 1.0,
  });

  final String name;
  final int pvPower;
  final int batterySoc;
  final int batteryPower; // موجب = شحن، سالب = تفريغ
  final int loadPower;
  final int gridPower;
  final double scale;

  static const deyeLv = RegisterMap(
    name: 'Deye / Sunsynk (جهد واطئ)',
    pvPower: 672,
    batterySoc: 588,
    batteryPower: 590,
    loadPower: 653,
    gridPower: 619,
  );

  static const growattSpf = RegisterMap(
    name: 'Growatt SPF (Offgrid)',
    pvPower: 3,
    batterySoc: 18,
    batteryPower: 77,
    loadPower: 9,
    gridPower: 36,
    scale: 0.1,
  );

  static const presets = [deyeLv, growattSpf];
}

class ModbusTcpSource implements InverterSource {
  ModbusTcpSource({
    required this.host,
    this.port = 502,
    this.unitId = 1,
    this.map = RegisterMap.deyeLv,
  });

  final String host;
  final int port;
  final int unitId;
  final RegisterMap map;

  Socket? _socket;
  int _transactionId = 0;
  final _buffer = <int>[];
  Completer<Uint8List>? _pending;
  StreamSubscription<Uint8List>? _sub;

  @override
  String get label => 'Modbus TCP — $host (${map.name})';

  @override
  Future<void> connect() async {
    _socket = await Socket.connect(host, port,
        timeout: const Duration(seconds: 6));
    _sub = _socket!.listen(_onData);
  }

  void _onData(Uint8List data) {
    _buffer.addAll(data);
    // رأس MBAP بطول 7 بايت + حقل الطول في البايتين 4-5
    if (_buffer.length >= 7) {
      final len = (_buffer[4] << 8) | _buffer[5];
      final total = 6 + len;
      if (_buffer.length >= total) {
        final frame = Uint8List.fromList(_buffer.sublist(0, total));
        _buffer.removeRange(0, total);
        _pending?.complete(frame);
        _pending = null;
      }
    }
  }

  /// قراءة سجلات Holding (دالة Modbus رقم 0x03).
  Future<List<int>> _readHolding(int address, int count) async {
    final socket = _socket;
    if (socket == null) throw const SocketException('غير متصل');
    _transactionId = (_transactionId + 1) & 0xFFFF;

    final req = Uint8List(12);
    final bd = ByteData.view(req.buffer);
    bd.setUint16(0, _transactionId); // Transaction ID
    bd.setUint16(2, 0); // Protocol = Modbus
    bd.setUint16(4, 6); // الطول المتبقي
    req[6] = unitId;
    req[7] = 0x03; // Read Holding Registers
    bd.setUint16(8, address);
    bd.setUint16(10, count);

    _pending = Completer<Uint8List>();
    socket.add(req);
    final res = await _pending!.future.timeout(const Duration(seconds: 5));

    if (res.length < 9 || res[7] != 0x03) {
      throw const SocketException('رد غير متوقع من الانفرتر');
    }
    final byteCount = res[8];
    final values = <int>[];
    for (var i = 0; i < byteCount ~/ 2; i++) {
      var v = (res[9 + i * 2] << 8) | res[10 + i * 2];
      if (v > 32767) v -= 65536; // قيم سالبة (تفريغ بطارية / سحب شبكة)
      values.add(v);
    }
    return values;
  }

  @override
  Future<SolarTelemetry> read() async {
    final pv = (await _readHolding(map.pvPower, 1)).first * map.scale;
    final soc = (await _readHolding(map.batterySoc, 1)).first.toDouble();
    final batt = (await _readHolding(map.batteryPower, 1)).first * map.scale;
    final load = (await _readHolding(map.loadPower, 1)).first * map.scale;
    final grid = (await _readHolding(map.gridPower, 1)).first * map.scale;

    return SolarTelemetry(
      timestamp: DateTime.now(),
      pvPowerW: pv,
      batterySocPercent: soc.clamp(0, 100),
      batteryPowerW: batt,
      loadPowerW: load,
      gridPowerW: grid,
    );
  }

  @override
  Future<void> disconnect() async {
    await _sub?.cancel();
    await _socket?.close();
    _socket = null;
  }
}

/// ---------- 2) سحابة المصنّع (هيكل جاهز للمرحلة القادمة) ----------

class CloudSource implements InverterSource {
  CloudSource({required this.provider});
  final String provider; // 'solarman' | 'growatt'

  @override
  String get label => 'سحابة $provider';

  @override
  Future<void> connect() async {
    throw UnimplementedError(
        'الربط السحابي يحتاج مفاتيح API من منصة $provider — '
        'يُفعَّل بالمرحلة القادمة عبر نفس واجهة InverterSource دون تغيير الشاشات.');
  }

  @override
  Future<SolarTelemetry> read() => throw UnimplementedError();

  @override
  Future<void> disconnect() async {}
}

/// ---------- 3) الوضع التجريبي — بيانات حية محاكاة ----------

class DemoSource implements InverterSource {
  final _rand = Random();
  double _soc = 68;

  @override
  String get label => 'وضع تجريبي (بيانات محاكاة)';

  @override
  Future<void> connect() async =>
      Future<void>.delayed(const Duration(milliseconds: 600));

  @override
  Future<SolarTelemetry> read() async {
    // منحنى شمس واقعي حسب ساعة اليوم + ضوضاء خفيفة
    final h = DateTime.now().hour + DateTime.now().minute / 60;
    final sun = max(0.0, sin((h - 6) / 13 * pi)); // شروق 6 — غروب 19
    final pv = 4200 * sun + _rand.nextDouble() * 150;
    final load = 1100 + 900 * _rand.nextDouble() + (h > 13 && h < 17 ? 1500 : 0);
    final batt = pv - load; // الفائض يشحن، العجز يفرّغ
    _soc = (_soc + batt / 5120 * (5 / 3600) * 100).clamp(12.0, 100.0);
    final grid = _soc < 15 && batt < 0 ? -batt : 0.0;

    return SolarTelemetry(
      timestamp: DateTime.now(),
      pvPowerW: pv,
      batterySocPercent: _soc,
      batteryPowerW: batt.clamp(-3000, 3000),
      loadPowerW: load,
      gridPowerW: grid,
    );
  }

  @override
  Future<void> disconnect() async {}
}

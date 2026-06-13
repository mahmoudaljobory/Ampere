import 'package:equatable/equatable.dart';

/// جهاز ضمن «ملف البيت الرقمي».
class HomeDevice extends Equatable {
  const HomeDevice({
    required this.deviceId,
    required this.name,
    required this.watts,
    this.quantity = 1,
    this.hoursPerDay = 6,
  });

  final String deviceId;
  final String name;
  final double watts;
  final int quantity;
  final double hoursPerDay;

  double get totalAmps => (watts * quantity) / 220;
  double get monthlyKwh => (watts * quantity / 1000) * hoursPerDay * 30;

  HomeDevice copyWith({int? quantity, double? hoursPerDay}) => HomeDevice(
        deviceId: deviceId,
        name: name,
        watts: watts,
        quantity: quantity ?? this.quantity,
        hoursPerDay: hoursPerDay ?? this.hoursPerDay,
      );

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'name': name,
        'watts': watts,
        'quantity': quantity,
        'hoursPerDay': hoursPerDay,
      };

  factory HomeDevice.fromJson(Map<String, dynamic> j) => HomeDevice(
        deviceId: j['deviceId'] as String,
        name: j['name'] as String,
        watts: (j['watts'] as num).toDouble(),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        hoursPerDay: (j['hoursPerDay'] as num?)?.toDouble() ?? 6,
      );

  @override
  List<Object?> get props => [deviceId, quantity, hoursPerDay];
}

import 'package:equatable/equatable.dart';

class Device extends Equatable {
  const Device({
    required this.id,
    required this.name,
    required this.category,
    required this.watts,
    this.surgeFactor = 1.0, // معامل إقلاع للمحركات والضواغط
  });

  final String id;
  final String name;
  final String category;
  final double watts;
  final double surgeFactor;

  double get runningAmps => watts / 220;
  double get startupAmps => (watts * surgeFactor) / 220;

  @override
  List<Object?> get props => [id];
}

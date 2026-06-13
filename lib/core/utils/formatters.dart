import 'package:intl/intl.dart';

final _n = NumberFormat.decimalPattern('ar');

String iqd(num v) => '${_n.format(v.round())} د.ع';
String amps(num v) => '${v.toStringAsFixed(1)} أمبير';
String fmtKwh(num v) => '${v.toStringAsFixed(0)} كواط·س';

import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/core/domain/iraqi_electricity_tariff.dart';

void main() {
  test('تطبيق أمبير — تحميل وحدة التعرفة', () {
    expect(IraqiElectricityTariff.residentialTiers.length, 4);
  });
}

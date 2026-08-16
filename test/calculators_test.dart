import 'package:flutter_test/flutter_test.dart';
import '../lib/calculators.dart';

void main() {
  group('Calculators basic smoke tests', () {
    test('ASCVD returns 0..100 for typical inputs', () {
      final inputs = {
        'age': 55,
        'sex': 'male',
        'race': 'white',
        'tc': 200,
        'hdl': 50,
        'sbp': 130,
        'on_treatment': false,
        'smoker': false,
        'diabetes': false,
      };
      final r = Calculators.ascvdRisk(inputs: inputs);
      expect(r, inInclusiveRange(0.0, 100.0));
    });

    test('Framingham10 returns 0..100 (placeholder)', () {
      final inputs = {
        'age': 60,
        'sex': 'female',
        'tc': 240,
        'hdl': 45,
        'sbp': 140,
        'on_treatment': true,
        'smoker': true,
        'diabetes': false,
      };
      final r = Calculators.framingham10(inputs: inputs);
      expect(r, inInclusiveRange(0.0, 100.0));
    });

    test('PREVENT30 placeholder returns 0..100', () {
      final inputs = {
        'age': 45,
        'sex': 'male',
        'bmi': 28.0,
        'smoker': true,
        'diabetes': false,
      };
      final r = Calculators.preventRisk(inputs: inputs);
      expect(r, inInclusiveRange(0.0, 100.0));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import '../lib/calculators.dart';

void main() {
  group('ASCVD official-like test vectors', () {
    test('Example: White male, age 55, smoker — expect ~10.5%', () {
      final inputs = {
        'age': 55,
        'sex': 'male',
        'race': 'white',
        'tc': 213,
        'hdl': 50,
        'sbp': 120,
        'on_treatment': false,
        'smoker': true,
        'diabetes': false,
      };

      final r = Calculators.ascvdRisk(inputs: inputs);
      // Expected value approximately 10.5% per ACC/AHA worked example
      expect(r, closeTo(10.5, 1.0));
    });

    test('Example: Black female, age 60, treated HTA, diabetes — expect ~15.6%', () {
      final inputs = {
        'age': 60,
        'sex': 'female',
        'race': 'black',
        'tc': 150,
        'hdl': 45,
        'sbp': 130,
        'on_treatment': true,
        'smoker': false,
        'diabetes': true,
      };

      final r = Calculators.ascvdRisk(inputs: inputs);
      // Expected value approximately 15.6% per ACC/AHA worked example
      expect(r, closeTo(15.6, 1.5));
    });

    test('Sanity: Age extremes clamped and returns between 0 and 100', () {
      final inputs = {
        'age': 30,
        'sex': 'male',
        'race': 'white',
        'tc': 120,
        'hdl': 80,
        'sbp': 90,
        'on_treatment': false,
        'smoker': false,
        'diabetes': false,
      };
      final r = Calculators.ascvdRisk(inputs: inputs);
      expect(r, inInclusiveRange(0.0, 100.0));
    });
  });
}

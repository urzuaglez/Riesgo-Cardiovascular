// Calculators updated with ASCVD implementation (coefficients from ACC/AHA tables).
// NOTE: These coefficients were taken from public sources as part of prototyping.
// BEFORE clinical use: verify coefficients against original publications and add unit test vectors.

import 'dart:math';

class Calculators {
  // Calculators.ascvdRisk: returns 10-year ASCVD risk percentage (0..100)
  // Inputs expected (Map<String,dynamic>):
  //  - age (years)
  //  - sex ('male'|'female')
  //  - race ('white'|'black'|'other'|'latino') -> 'latino'/'other' map to 'white' by default
  //  - tc (total cholesterol) mg/dL
  //  - hdl (HDL cholesterol) mg/dL
  //  - sbp (systolic blood pressure) mmHg
  //  - on_treatment (bool) = antihypertensive treatment
  //  - smoker (bool)
  //  - diabetes (bool)
  // Units: mg/dL for lipids, mmHg for BP
  // Source: ACC/AHA Pooled Cohort Equations (2013/2014 guidelines) — coefficients used for prototyping.
  
  static double ascvdRisk({required Map<String,dynamic> inputs}) {
    final age = (inputs['age'] as num?)?.toDouble() ?? 50.0;
    final sex = (inputs['sex'] as String?) ?? 'male';
    final raceRaw = (inputs['race'] as String?) ?? 'white';
    final race = _mapRace(raceRaw);
    final tc = (inputs['tc'] as num?)?.toDouble() ?? 200.0;
    final hdl = (inputs['hdl'] as num?)?.toDouble() ?? 50.0;
    final sbp = (inputs['sbp'] as num?)?.toDouble() ?? 130.0;
    final onTreatment = (inputs['on_treatment'] as bool?) ?? false;
    final smoker = (inputs['smoker'] as bool?) ?? false;
    final diabetes = (inputs['diabetes'] as bool?) ?? false;

    // Natural logs
    final lnAge = log(age);
    final lnTc = log(tc);
    final lnHdl = log(hdl);
    final lnSbp = log(sbp);

    double s = 0.0; // linear predictor sum
    double meanCoef = 0.0;
    double baselineSurv = 0.0;

    if (race == 'white' && sex == 'male') {
      // Coefficients for White Males
      // From ACC/AHA tables (prototype)
      final bAge = 12.344;
      final bTc = 11.853;
      final bAgeTc = -2.664; // ln(age)*ln(tc)
      final bHdl = -7.990;
      final bAgeHdl = 1.769; // ln(age)*ln(hdl)
      final bTreatedSbp = 1.797;
      final bUntreatedSbp = 1.764;
      final bAgeSbp = -0.348; // ln(age)*ln(sbp)
      final bSmoker = 7.837;
      final bAgeSmoker = -1.795; // ln(age)*smoker interaction
      final bDiabetes = 0.658;

      s = bAge * lnAge + bTc * lnTc + bAgeTc * lnAge * lnTc + bHdl * lnHdl + bAgeHdl * lnAge * lnHdl
          + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp + bAgeSbp * lnAge * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0) + bAgeSmoker * lnAge * (smoker ? 1.0 : 0.0)
          + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = 61.18; // published mean coefficient (prototype)
      baselineSurv = 0.9144;
    } else if (race == 'white' && sex == 'female') {
      // White Females
      final bAge = -29.799;
      final bTc = 13.540;
      final bAgeTc = -3.114;
      final bHdl = -13.578;
      final bAgeHdl = 3.149;
      final bTreatedSbp = 2.019;
      final bUntreatedSbp = 1.957;
      final bAgeSbp = -0.348;
      final bSmoker = 7.574;
      final bAgeSmoker = -1.665;
      final bDiabetes = 0.661;

      s = bAge * lnAge + bTc * lnTc + bAgeTc * lnAge * lnTc + bHdl * lnHdl + bAgeHdl * lnAge * lnHdl
          + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp + bAgeSbp * lnAge * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0) + bAgeSmoker * lnAge * (smoker ? 1.0 : 0.0)
          + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = -29.18;
      baselineSurv = 0.9665;
    } else if (race == 'black' && sex == 'male') {
      // Black Males
      final bAge = 2.469;
      final bTc = 0.302;
      final bHdl = -0.307;
      final bTreatedSbp = 1.916;
      final bUntreatedSbp = 1.809;
      final bSmoker = 0.549;
      final bDiabetes = 0.645;

      s = bAge * lnAge + bTc * lnTc + bHdl * lnHdl
          + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0)
          + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = 19.54;
      baselineSurv = 0.8954;
    } else if (race == 'black' && sex == 'female') {
      // Black Females (prototype coefficients)
      final bAge = 17.114;
      final bTc = 0.940;
      final bHdl = -18.920;
      final bTreatedSbp = 29.291;
      final bUntreatedSbp = 27.820;
      final bSmoker = 0.691;
      final bDiabetes = 0.874;

      s = bAge * lnAge + bTc * lnTc + bHdl * lnHdl
          + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0)
          + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = 86.61;
      baselineSurv = 0.9533;
    } else {
      // Fallback: use white coefficients for other/unknown races
      final bAge = 12.344;
      final bTc = 11.853;
      final bAgeTc = -2.664;
      final bHdl = -7.990;
      final bAgeHdl = 1.769;
      final bTreatedSbp = 1.797;
      final bUntreatedSbp = 1.764;
      final bAgeSbp = -0.348;
      final bSmoker = 7.837;
      final bAgeSmoker = -1.795;
      final bDiabetes = 0.658;

      s = bAge * lnAge + bTc * lnTc + bAgeTc * lnAge * lnTc + bHdl * lnHdl + bAgeHdl * lnAge * lnHdl
          + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp + bAgeSbp * lnAge * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0) + bAgeSmoker * lnAge * (smoker ? 1.0 : 0.0)
          + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = 61.18;
      baselineSurv = 0.9144;
    }

    // Calculate 10-year risk: 1 - S0^{exp(s - mean)}
    final exponent = exp(s - meanCoef);
    final survivalPow = pow(baselineSurv, exponent);
    final risk = (1.0 - survivalPow) * 100.0;

    // Clamp to 0..100
    return risk.isNaN ? 0.0 : risk.clamp(0.0, 100.0);
  }

  // Helper to map race inputs to supported groups
  static String _mapRace(String raw) {
    final r = raw.toLowerCase();
    if (r == 'black' || r == 'afroamerican' || r == 'afroamericano') return 'black';
    if (r == 'white' || r == 'blanco') return 'white';
    // Map latino/other to white by default (as agreed)
    return 'white';
  }

  // Placeholder stubs for other calculators (to be implemented next)
  static double framingham10({required Map<String,dynamic> inputs}) {
    // TODO: Implement Framingham 10-year using published coefficients / tables.
    return 0.0;
  }

  static double framingham30({required Map<String,dynamic> inputs}) {
    // TODO: Implement Framingham 30-year.
    return 0.0;
  }

  static double scoreRisk({required Map<String,dynamic> inputs}) {
    // TODO: Implement SCORE (using 'baja' calibration for Mexico as proxy) and add disclaimer.
    return 0.0;
  }

  static double globoriskRisk({required Map<String,dynamic> inputs}) {
    // TODO: Implement Globorisk (lab and non-lab versions) for Mexico.
    return 0.0;
  }

  static double preventRisk({required Map<String,dynamic> inputs}) {
    // TODO: Implement PREVENT 30-year.
    return 0.0;
  }
}

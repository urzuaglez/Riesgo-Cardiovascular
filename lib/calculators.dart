// Calculators updated with ASCVD implementation (coefficients from ACC/AHA tables).
// This file contains a working ASCVD implementation (prototype) and skeletons for
// Framingham (10/30) and PREVENT (30-year).  
//
// NEXT STEPS:
// - Validate ASCVD against official test vectors and adjust mean coefficients/baseline S0 if needed.
// - Implement Framingham coefficients (D'Agostino et al. 2008) and PREVENT 30-year coefficients.
// - Add unit tests with official test vectors and tighter assertions.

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

      meanCoef = 61.18; // prototype mean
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

  // ========== Framingham (D'Agostino et al.) ==========
  // NOTE: The exact coefficients and baseline survival must be taken from D'Agostino 2008
  // (General Cardiovascular Risk Profile). Below is a structured implementation that
  // applies the standard log-linear Framingham formula. Replace the coefficients,
  // mean coefficients and S0 with the official numbers when validating.
  
  static double framingham10({required Map<String,dynamic> inputs}) {
    final age = (inputs['age'] as num?)?.toDouble() ?? 50.0;
    final tc = (inputs['tc'] as num?)?.toDouble() ?? 200.0;
    final hdl = (inputs['hdl'] as num?)?.toDouble() ?? 50.0;
    final sbp = (inputs['sbp'] as num?)?.toDouble() ?? 130.0;
    final onTreatment = (inputs['on_treatment'] as bool?) ?? false;
    final smoker = (inputs['smoker'] as bool?) ?? false;
    final diabetes = (inputs['diabetes'] as bool?) ?? false;
    final sex = (inputs['sex'] as String?) ?? 'male';

    // Log transforms
    final lnAge = log(age);
    final lnTc = log(tc);
    final lnHdl = log(hdl);
    final lnSbp = log(sbp);

    double s = 0.0;
    double meanCoef = 0.0; // TODO: set to published mean
    double baselineSurv = 0.0; // TODO: set to published S0

    if (sex == 'male') {
      // TODO: replace these placeholders with D'Agostino male coefficients
      final bAge = 3.06117;
      final bTc = 1.12370;
      final bHdl = -0.93263;
      final bTreatedSbp = 1.99881;
      final bUntreatedSbp = 1.93303;
      final bSmoker = 0.65451;
      final bDiabetes = 0.57367;

      s = bAge * lnAge + bTc * lnTc + bHdl * lnHdl + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0) + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = 23.9802; // placeholder
      baselineSurv = 0.88936; // placeholder
    } else {
      // Female coefficients (placeholders)
      final bAge = 2.32888;
      final bTc = 1.20904;
      final bHdl = -0.70833;
      final bTreatedSbp = 2.82263;
      final bUntreatedSbp = 2.76157;
      final bSmoker = 0.52873;
      final bDiabetes = 0.69154;

      s = bAge * lnAge + bTc * lnTc + bHdl * lnHdl + (onTreatment ? bTreatedSbp : bUntreatedSbp) * lnSbp
          + bSmoker * (smoker ? 1.0 : 0.0) + bDiabetes * (diabetes ? 1.0 : 0.0);

      meanCoef = 26.1931; // placeholder
      baselineSurv = 0.95012; // placeholder
    }

    final exponent = exp(s - meanCoef);
    final survivalPow = pow(baselineSurv, exponent);
    final risk = (1.0 - survivalPow) * 100.0;
    return risk.isNaN ? 0.0 : risk.clamp(0.0, 100.0);
  }

  static double framingham30({required Map<String,dynamic> inputs}) {
    // The 30-year framingham model uses different coefficients/transformations.
    // Implement once the correct coefficients and baseline hazards are sourced.
    // For now return the 10-year result scaled (placeholder).
    final ten = framingham10(inputs: inputs);
    // crude scale to 30y—PLACEHOLDER
    final scale = 2.5;
    final r = (ten * scale).clamp(0.0, 100.0);
    return r;
  }

  // ========== PREVENT 30-year ==========
  // The PREVENT 30-year algorithm must be implemented using the official publication
  // for the 30-year model. Below is a placeholder structure. We'll fill coefficients
  // and add unit tests during the validation step.
  static double preventRisk({required Map<String,dynamic> inputs}) {
    // Expected inputs similar to others: age, sex, tc, hdl, sbp, on_treatment, smoker, diabetes, bmi
    final age = (inputs['age'] as num?)?.toDouble() ?? 50.0;
    final tc = (inputs['tc'] as num?)?.toDouble() ?? 200.0;
    final hdl = (inputs['hdl'] as num?)?.toDouble() ?? 50.0;
    final sbp = (inputs['sbp'] as num?)?.toDouble() ?? 130.0;
    final onTreatment = (inputs['on_treatment'] as bool?) ?? false;
    final smoker = (inputs['smoker'] as bool?) ?? false;
    final diabetes = (inputs['diabetes'] as bool?) ?? false;
    final bmi = (inputs['bmi'] as num?)?.toDouble() ?? 27.0;

    // Placeholder logic: use age and BMI to return an illustrative value
    double base = ((age - 40) * 0.3 + (bmi - 20) * 0.4 + (smoker ? 8.0 : 0.0) + (diabetes ? 10.0 : 0.0));
    final r = base.clamp(0.0, 100.0);
    return r;
  }

  // The remaining calculators (Globorisk, SCORE) will be implemented in subsequent commits.
  static double scoreRisk({required Map<String,dynamic> inputs}) {
    // Placeholder until SCORE tables are integrated (using 'baja' calibration for Mexico as proxy).
    return framingham10(inputs: inputs) * 0.6;
  }

  static double globoriskRisk({required Map<String,dynamic> inputs}) {
    // Placeholder: implement lab/non-lab models and country calibration.
    return preventRisk(inputs: inputs) * 0.9;
  }
}

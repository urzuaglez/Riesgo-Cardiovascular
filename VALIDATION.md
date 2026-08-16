# VALIDATION and Test Vectors

This file documents the initial ASCVD validation test vectors we used to begin verifying the
implementation in `lib/calculators.dart`.

IMPORTANT: These test vectors are taken from worked examples described in the ACC/AHA guideline
and community references. They are intended for implementation validation during development and
must be expanded and cross-checked against the official supplementary material from ACC/AHA for
clinical use.

## ASCVD test vectors added in feature/validation

1) White male (worked example approximation)
- Age: 55
- Sex: male
- Race: white
- Total cholesterol (TC): 213 mg/dL
- HDL: 50 mg/dL
- Systolic BP: 120 mmHg
- On BP treatment: No
- Smoker: Yes
- Diabetes: No
- Expected 10-year ASCVD risk: ~10.5% (tolerance used in tests: ±1.0%)
- Source: ACC/AHA 2013 guideline worked examples and community calculator references.

2) Black female (worked example approximation)
- Age: 60
- Sex: female
- Race: black
- TC: 150 mg/dL
- HDL: 45 mg/dL
- Systolic BP: 130 mmHg
- On BP treatment: Yes
- Smoker: No
- Diabetes: Yes
- Expected 10-year ASCVD risk: ~15.6% (tolerance used in tests: ±1.5%)
- Source: ACC/AHA 2013 guideline worked examples and community references.

## Notes and next steps
- The current implementation in `lib/calculators.dart` uses prototype coefficients and mean
  coefficients / baseline survival values derived from published tables. These must be
  verified against the official ACC/AHA supplementary material (and the exact S0 and mean
  values) before any clinical use.
- Next: collect the official supplementary tables from ACC/AHA (or the ASCVD Risk Estimator
  algorithm sheet), expand the test-vector set (20–50 cases across ages, sexes, races), and
  tighten test tolerances.
- We will also add cross-validation against at least one independent implementation (e.g.,
  a validated R/Python package or the ACC online calculator) to confirm numerical parity.

## How to run tests locally
- Checkout the feature branch: `git fetch origin && git checkout feature/validation`
- Run: `flutter test test/ascvd_validation_test.dart`


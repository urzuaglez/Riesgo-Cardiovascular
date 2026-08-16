# Validación y Plan de Implementación

Este repositorio contiene un prototipo Flutter para calcular y comparar riesgos cardiovasculares
(ASCVD, SCORE, Globorisk, Framingham, PREVENT). El objetivo de este documento es recoger el plan de
validación y las fuentes que utilizaremos para comprobar cada algoritmo antes de cualquier uso clínico.

1) Estado actual
- ASCVD: implementación prototipo en lib/calculators.dart con coeficientes para grupos White/Black sex-specific.
- Framingham 10/30: estructura implementada con coeficientes placeholder (D'Agostino). Requiere confirmación y test vectors.
- PREVENT 30y: implementación placeholder.
- SCORE/Globorisk: placeholders; se implementarán tras Framingham/PREVENT y validación inicial.

2) Fuentes y referencias primarias (a recopilar y citar en VALIDATION.md final)
- ACC/AHA Pooled Cohort Equations (2013/2014 guideline). Tabla de coeficientes y S0.
- D'Agostino RB et al. "General cardiovascular risk profile for use in primary care: the Framingham Heart Study" (2008).
- Globorisk original papers / website (para metodología lab / non-lab y calibración por país).
- SCORE (ESC) tables and documentation (nota: diseñada para poblaciones europeas).
- PREVENT 30-year publication (versión 30 años — confirmar DOI/paper exacto y coeficientes).

3) Plan de validación (acciones concretas)
- Recolectar test vectors (entradas y resultados esperados) desde las publicaciones y calculadoras oficiales.
- Implementar tests unitarios en `test/` que comparen la salida de cada función con los resultados esperados
  usando tolerancias apropiadas (ej. ±0.5% para ASCVD si los valores oficiales lo permiten).
- Comparar resultados con calculadoras web oficiales (ACC ASCVD Risk Estimator, Globorisk web tool, etc.).
- Registrar en VALIDATION.md cada caso de test, origen y fecha de la comprobación.

4) Seguridad y almacenamiento
- Historial local cifrado con SQLCipher + clave protegida en flutter_secure_storage.
- Acceso al historial protegido por PIN/biometría (opción configurada por el usuario).

5) Siguientes commits
- Añadir tests unitarios y primeros test vectors para ASCVD (primera tanda).
- Implementar coeficientes reales de Framingham y PREVENT y añadir tests.
- Implementar Globorisk (lab y non-lab) y SCORE('baja' proxy) con avisos sobre aplicabilidad.


Si estás de acuerdo, en el siguiente commit añadiré test/ con primeros tests para ASCVD (smoke tests)
y empezaremos la validación formal.

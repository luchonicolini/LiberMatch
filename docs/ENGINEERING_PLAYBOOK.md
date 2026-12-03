# LiberMatch — Playbook de Ingeniería

Cada funcionalidad o corrección significativa en LiberMatch debe seguir estas 9 etapas. Para cambios pequeños y sin ambigüedad, mantener el proceso proporcional, pero nunca omitir pruebas ni verificación.

## Etapa 1 — Understand (Comprender)

- Identificar la necesidad real del usuario.
- Aclarar qué debe ocurrir, quién puede ejecutar la acción y bajo qué condiciones.

## Etapa 2 — Inspect (Inspeccionar)

- Leer el código y la documentación relevante (`docs/PRODUCT.md`, `docs/SECURITY.md`, `docs/USER_FLOWS.md`, `docs/ACCEPTANCE_CRITERIA.md`).
- Identificar implementaciones, controladores, repositorios y dependencias existentes.
- Nunca crear una segunda implementación cuando deba extenderse una existente.

## Etapa 3 — Specify (Especificar)

Definir explícitamente:

- Recorrido principal y recorridos alternativos.
- Reglas de validación.
- Estados de carga, éxito, error, vacío, cancelación y reintento.
- Requisitos de permisos e implicaciones de seguridad.

## Etapa 4 — Plan (Planificar)

- Crear un plan claro con archivos afectados, dependencias, pruebas a escribir y criterios de aceptación.
- Presentar soluciones propuestas para aprobación cuando existan decisiones de producto o arquitectura.

## Etapa 5 — Test First (Pruebas primero)

- Escribir o actualizar pruebas unitarias, de widgets, de integración o Maestro que describan el comportamiento esperado.
- Cuando corresponda, demostrar que las pruebas fallan antes de la implementación.

## Etapa 6 — Implement (Implementar)

- Seguir la arquitectura existente (`lib/app/`, `lib/features/`, `lib/shared/`) y las convenciones de Riverpod/GoRouter.
- Evitar abstracciones innecesarias, dependencias nuevas y refactorizaciones no relacionadas.

## Etapa 7 — Verify (Verificar)

Ejecutar todas las verificaciones aplicables:

- `dart format --set-exit-if-changed .`
- `flutter analyze`
- `flutter test` (pruebas unitarias y de widgets)
- `flutter test integration_test/` (cuando corresponda)
- `maestro test maestro/...` (cuando corresponda)

## Etapa 8 — Review (Revisar)

Verificar ausencia de:

- Estados de navegación faltantes o rutas contradictorias.
- Mensajes de error faltantes o poco claros.
- Permisos incorrectos o falta de controles RLS/backend.
- Problemas de persistencia, lógica duplicada, accesibilidad (`Semantics`, áreas táctiles >= 48x48, escalado de texto) o regresiones de seguridad.
- Inconsistencias en la documentación.

## Etapa 9 — Report (Informar)

Informar:

- Resultados reales de pruebas (distinguiendo passed, failed, skipped, not configured).
- Archivos modificados, limitaciones conocidas y trabajo pendiente.
- Nunca afirmar que una prueba pasó si no fue ejecutada.

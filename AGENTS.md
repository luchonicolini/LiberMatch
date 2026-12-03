# Guía para agentes y colaboradores

## Rol y autoridad

- El Project Lead mantiene la dirección del producto, prioriza el trabajo y aprueba decisiones de alcance, diseño y arquitectura.
- Los colaboradores pueden proponer mejoras y desarrollar tareas asignadas.
- Los agentes deben inspeccionar el repositorio y la documentación antes de modificar archivos.

## Arquitectura del proyecto

- Cliente móvil en **Flutter** (`lib/app/` para bootstrap, configuración, router y tema; `lib/features/` para módulos funcionales; `lib/shared/` para componentes reutilizables).
- Gestión de estado con **Riverpod** (`flutter_riverpod`) y navegación declarativa con **GoRouter** (`go_router`).
- Backend en **Supabase** (Auth, Postgres con RLS, Storage privado, Edge Functions).
- Pruebas automatizadas en `test/` (unitarias y de widgets), `integration_test/` (integración in-app) y `maestro/` (flujos E2E móviles).

## Flujo de desarrollo obligatorio

Todo cambio significativo debe seguir `docs/ENGINEERING_PLAYBOOK.md`:

1. **Understand:** comprender el problema real del usuario.
2. **Inspect:** leer código, documentación y dependencias existentes.
3. **Specify:** definir recorridos, validaciones, estados de carga/error/vacío/cancelación/reintento y seguridad.
4. **Plan:** acordar plan de implementación, archivos y criterios de aceptación.
5. **Test First:** escribir o actualizar pruebas antes de implementar.
6. **Implement:** seguir la arquitectura existente sin abstracciones innecesarias.
7. **Verify:** ejecutar `dart format`, `flutter analyze`, `flutter test`, `integration_test` y flujos Maestro aplicables.
8. **Review:** revisar navegación, errores, permisos, persistencia, accesibilidad y seguridad.
9. **Report:** informar resultados reales, archivos modificados y limitaciones.

## Reglas obligatorias

1. No inventar requisitos, datos, integraciones, resultados de pruebas ni estados de implementación.
2. No implementar funcionalidades fuera del alcance de la tarea.
3. No reemplazar decisiones documentadas sin explicar el motivo y proponer el cambio.
4. Mantener los cambios acotados, legibles y testeables.
5. No agregar dependencias sin justificar necesidad, mantenimiento y costo.
6. Nunca incluir secretos, claves privadas ni credenciales en el repositorio o en la app cliente.
7. No afirmar que una tarea está terminada sin ejecutar y reportar las verificaciones aplicables.
8. Actualizar documentación cuando una implementación cambie un contrato o una decisión vigente.

## Reglas de seguridad y calidad

- Requisito de edad mínima: **18+** validado en backend; nunca confiar solo en controles de UI.
- **RLS obligatorio** en todas las tablas expuestas y almacenamiento privado (`profile-photos`, `verification-selfies`).
- Nunca incluir `service_role` ni secretos OAuth en la app Flutter.
- No asumir que una respuesta de registro equivale a una sesión autenticada ni que una sesión autenticada implica un perfil completo.
- No simular éxitos de autenticación en producción ni ocultar fallos silenciosamente.
- No dejar botones o interruptores no funcionales presentados como operativos.

## Antes de trabajar

- Leer `README.md`, `docs/ENGINEERING_PLAYBOOK.md`, `docs/USER_FLOWS.md`, `docs/ACCEPTANCE_CRITERIA.md`, `docs/QUALITY.md`, `docs/SECURITY.md` y `docs/WORKFLOW.md`.
- Utilizar las skills disponibles del entorno (Superpowers, Supabase, Flutter, `libermatch-editorial-ui`, `libermatch-privacy-security`) antes de iniciar trabajo significativo.
- Revisar rama, estado del repositorio y convenciones existentes.
- Trabajar en una rama dedicada desde `main` actualizado; no realizar commits directamente en `main` salvo autorización explícita del Project Lead.

## Definition of Done

Una funcionalidad solo se considera terminada cuando:

- El recorrido principal y los recorridos alternativos funcionan.
- Los estados de carga, error, vacío, cancelación y reintento están manejados.
- La navegación y la persistencia de datos son correctas.
- Se respetan los requisitos de seguridad y privacidad.
- Las pruebas relevantes pasan y fueron ejecutadas tras el último cambio.
- La documentación (`USER_FLOWS.md`, `ACCEPTANCE_CRITERIA.md`, etc.) está actualizada.

## Atajos prohibidos

- Saltar directamente de una solicitud breve a generar código sin inspeccionar ni planificar.
- Reportar pruebas como aprobadas si fueron omitidas o fallaron por falta de entorno.
- Duplicar implementaciones existentes en lugar de extenderlas.
- Omitir manejo de errores o estados de carga.

## Al entregar

Informar:
- resumen de cambios;
- archivos modificados;
- decisiones o supuestos;
- pruebas ejecutadas y resultado real (distinguiendo passed, failed, skipped);
- limitaciones o trabajo pendiente;
- riesgos conocidos.

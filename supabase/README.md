# Backend Supabase de LiberMatch

Este directorio contiene el esquema SQL y las Edge Functions del backend, diseñados según `docs/PRODUCT.md`, `docs/SECURITY.md` y `docs/ARCHITECTURE.md`.

## Migraciones

1. [`0001_initial_schema.sql`](migrations/0001_initial_schema.sql):
   - Tablas `profiles`, `profile_political_affinity` (consentimiento revocable y sin scoring), `profile_photos`, `swipes`, `matches`, `messages`, `blocks` y `reports`.
   - Validación de mayoría de edad (+18) en zona horaria argentina (`America/Argentina/Buenos_Aires`) mediante trigger en `profiles`.
2. [`0002_rls_policies.sql`](migrations/0002_rls_policies.sql):
   - Políticas RLS granulares (denegar por defecto) en todas las tablas expuestas.
   - Protección de flags gestionados por servidor (`is_verified`, `is_founder_gold`).
3. [`0003_storage_and_rpcs.sql`](migrations/0003_storage_and_rpcs.sql):
   - Buckets privados `profile-photos` y `verification-selfies` (`public = false`).
   - RPCs autoritativos `record_swipe` (creación de match mutuo en servidor) y `submit_report` (idempotencia, límite diario anti-brigading y bloqueo opcional sin suspensión automática).
4. [`0004_security_hardening.sql`](migrations/0004_security_hardening.sql):
   - `search_path` fijo en funciones, revocación de ejecución de RPCs para `anon` y helpers internos movidos al schema `private`.
5. [`0005_chat_realtime_and_read.sql`](migrations/0005_chat_realtime_and_read.sql):
   - Realtime para mensajes y RPC `mark_messages_read` para marcar mensajes entrantes como leídos sin exponer actualizaciones del cuerpo.
6. [`0006_onboarding_profile_fields.sql`](migrations/0006_onboarding_profile_fields.sql):
   - Agrega a `profiles` los campos de onboarding: `gender`, `show_gender_on_profile`, `looking_for`, `occupation`, hábitos (`exercise_habit`, `pets_habit`, `drink_habit`, `smoke_habit`) y `prompt_question`/`prompt_answer`.

## Edge Functions

- [`functions/profile-photos`](functions/profile-photos/index.ts):
  - Valida sesión y elegibilidad 18+.
  - Sube JPEG/PNG/WebP de hasta 5 MB, detecta el formato real y elimina metadatos EXIF/GPS antes de guardar.
  - Mantiene los binarios en el bucket privado `profile-photos` y entrega URLs firmadas de 15 minutos.
  - Aplica visibilidad por bloqueo, match, onboarding y `is_discovery_enabled`, y solo expone fotos `approved` a otras personas.
- [`functions/delete-account`](functions/delete-account/index.ts):
  - Elimina los objetos del usuario en los buckets privados y la cuenta de `auth.users`; el borrado en cascada limpia las tablas relacionadas.

## Estado

- El esquema y las Edge Functions están versionados en el repositorio.
- `docs/PLAY_STORE_CHECKLIST.md` menciona un proyecto Supabase de desarrollo, pero **el repositorio no incluye evidencia de que las migraciones `0001..0006` ni las Edge Functions estén aplicadas y validadas allí**. Antes de conectar datos reales, deben ejecutarse en un proyecto de desarrollo (`supabase db reset` / `supabase db push`), desplegarse las funciones y configurarse `SUPABASE_SERVICE_ROLE_KEY` como secreto del proyecto.
- No existen pruebas automatizadas de políticas RLS, aislamiento entre usuarios ni comportamiento de las Edge Functions.

## Pendientes conocidos

- `0006` agrega `show_gender_on_profile`, pero la visibilidad de género no se aplica en el servidor: las políticas RLS son a nivel fila y la fila completa de `profiles` queda accesible para la comunidad. La taxonomía y visibilidad de género siguen abiertas en `docs/UX_ONBOARDING_PROFILE.md` (Q-03, Q-04).
- `looking_for` se persiste pero todavía no se usa para filtrar Descubrimiento ni se muestra en perfiles.
- `0006` no define restricciones (`check`) para los valores de `gender` y `looking_for`; el cliente envía los nombres del enum Dart.
- La moderación de imágenes define estados (`pending_review`, `approved`, `rejected`, `removed`), pero no existe un pipeline de revisión automatizada ni humana en este repositorio.
- No hay pruebas de RLS en CI; las verificaciones actuales solo cubren el cliente Flutter.

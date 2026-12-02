# Migraciones SQL iniciales de LiberMatch (Supabase)

Este directorio contiene las migraciones base diseñadas según `docs/PRODUCT.md`, `docs/SECURITY.md` y `docs/ARCHITECTURE.md`:

1. [`0001_initial_schema.sql`](migrations/0001_initial_schema.sql):
   - Tablas `profiles`, `profile_political_affinity` (consentimiento revocable y sin scoring), `profile_photos`, `swipes`, `matches`, `messages`, `blocks` y `reports`.
   - Validación de mayoría de edad (+18) en zona horaria argentina (`America/Argentina/Buenos_Aires`) mediante trigger en `profiles`.
2. [`0002_rls_policies.sql`](migrations/0002_rls_policies.sql):
   - Políticas RLS granulares (denegar por defecto) en todas las tablas expuestas.
   - Protección de flags gestionados por servidor (`is_verified`, `is_founder_gold`).
3. [`0003_storage_and_rpcs.sql`](migrations/0003_storage_and_rpcs.sql):
   - Buckets privados `profile-photos` y `verification-selfies` (`public = false`).
   - RPCs autoritativos `record_swipe` (creación de match mutuo en servidor) y `submit_report` (idempotencia, límite diario anti-brigading y bloqueo opcional sin suspensión automática).

> **Nota:** estas migraciones aún no fueron ejecutadas contra una instancia real de Supabase. Antes de conectar datos reales en producción, deben aplicarse en un proyecto de desarrollo (`supabase db reset` / `supabase db push`), agregar pruebas automatizadas de RLS y configurar la Edge Function de URLs firmadas para lectura de `profile-photos`.

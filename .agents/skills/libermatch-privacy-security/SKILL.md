---
name: libermatch-privacy-security
description: >-
  Diseñar, implementar o auditar modelos de datos, formularios con datos
  sensibles, ubicación, autenticación, verificación, moderación, integración con
  Supabase y políticas RLS en LiberMatch. Usar siempre que una tarea involucre
  privacidad, consentimiento, afinidad política, matches, mensajería o backend.
---

# LiberMatch · Privacidad, Datos Sensibles y Seguridad

## 1. Fuente de verdad

1. Leer `AGENTS.md`, `docs/SECURITY.md`, `docs/ARCHITECTURE.md` y `docs/PRODUCT.md` antes de proponer esquemas, contratos, repositorios o pantallas que traten datos personales.
2. Si una política legal, de retención o de producto sigue abierta (por ejemplo alcance de verificación o reglas de visibilidad), exponerla explícitamente sin asumir supuestos silenciosos.

## 2. Frontera de confianza (Server-Authoritative)

- **El cliente móvil no es frontera de confianza:** ocultar un botón o ruta en Flutter nunca equivale a proteger un recurso.
- **Cero secretos en cliente:** nunca incluir `service_role`, claves privadas ni archivos `.env` con secretos en el repositorio o binario móvil.
- **Operaciones críticas en servidor:** el cliente no puede declarar ni crear por sí solo un match válido, habilitar conversaciones sin match mutuo confirmado en servidor, ni decidir permisos basándose en metadatos editables por el usuario.
- **Capas desacopladas:** `presentation` nunca consulta tablas de Supabase directamente ni contiene lógica de autorización; todo acceso pasa por contratos explícitos en `domain`/`data`.

## 3. Minimización, consentimiento y afinidad política

- **Categorías sensibles:** la afinidad u orientación política requiere minimización estricta, finalidad explícita y consentimiento informado y granular antes de almacenarse o mostrarse.
- **Revocación efectiva:** revocar el consentimiento debe eliminar los datos de afinidad/orientación asociados y desactivar de inmediato su visibilidad pública.
- **Sin scoring ideológico:** prohibido calcular, almacenar o mostrar porcentajes o puntuaciones de compatibilidad ideológica (`docs/PRODUCT.md`).
- **Persistencia local segura:** no guardar tokens, datos sensibles de perfil ni conversaciones privadas en `shared_preferences` plano o cachés SQLite sin cifrado/control de ciclo de vida al cerrar sesión.

## 4. Ubicación, confianza e insignias

- **Protección contra triangulación:** nunca exponer coordenadas exactas ni distancias exactas/incrementales repetidas a otros usuarios; usar únicamente bandas de distancia aprobadas y contemplar límites de frecuencia ante cambios de ubicación.
- **Separación estricta de señales de confianza:**
  - *Verificación telefónica* = control de línea, **no** identidad civil (nunca comunicarla como identidad verificada).
  - *Verificación de identidad (selfie/proveedor)* = sujeta a minimización biométrica, retención acotada y revisión/apelación definidas.
  - *Founder Gold (Mujeres Fundadoras)* = insignia comunitaria opcional, **desactivada por defecto**, intransferible, que no implica verificación de identidad ni otorga prioridad algorítmica en descubrimiento, likes o matches.

## 5. Autorización, RLS y verificación antes de entregar

1. **RLS obligatorio en toda tabla expuesta:** denegar por defecto y diseñar políticas específicas por operación (`SELECT`, `INSERT`, `UPDATE`, `DELETE`), nunca una política genérica permisiva.
2. **Aislamiento entre usuarios:** verificar que usuarios bloqueados, no matcheados o con onboarding/edad incompletos no puedan enumerar perfiles restringidos, crear conversaciones ni leer/enviar mensajes ajenos.
3. **Abuso e idempotencia:** contemplar claves de idempotencia e intervalos/límites de frecuencia en likes, mensajes, reportes y cambios de ubicación.
4. **Criterio de cierre:** no declarar validada una integración de datos o seguridad sin reportar las pruebas automatizadas ejecutadas (unitarias, contratos y pruebas de políticas RLS contra entorno local/prueba cuando aplique).

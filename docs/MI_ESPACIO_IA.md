# LiberMatch — Mi espacio (MSP-01)
## Arquitectura de Información, UX/UI Editorial y Propiedad de Datos

> **Estado del documento:** Propuesta arquitectónica y de diseño lista para revisión del Project Lead.  
> **Alcance:** Exclusivamente especificación funcional, UX/UI y contrato de datos para **Mi espacio**. No modifica código ni esquema de base de datos sin aprobación previa.  
> **Fuentes de verdad relacionadas:** `docs/PRODUCT.md`, `docs/SECURITY.md`, `docs/DESIGN_SYSTEM.md`, `docs/ARCHITECTURE.md`, `docs/QUALITY.md`.

---

## 1. Objetivos del producto

**Mi espacio** no es una pantalla genérica de ajustes. Es el centro de identidad, control personal y confianza del usuario dentro de LiberMatch.

Debe responder de inmediato tres preguntas:
1. **¿Quién soy en LiberMatch?** (identidad pública vs. estado privado de cuenta).
2. **¿Qué me falta completar o revisar?** (progreso real sobre datos persistidos, sin presión cuando está completo).
3. **¿Dónde controlo mi privacidad, mis preferencias y mi cuenta?** (jerarquía clara, etiquetas en español natural, sin jerga técnica).

---

## 2. Arquitectura de información final

La pantalla principal de **Mi espacio** se organiza en **8 bloques** con jerarquía editorial vertical, separados por espaciado intencional y líneas finas (`hairlines`), evitando grillas de tarjetas repetitivas:

### A. Encabezado de perfil (Profile Header)
- **Contenido:** fotografía principal del usuario, nombre, edad calculada, ciudad/zona (cuando está disponible y autorizada) y un estado conciso de perfil/cuenta (ej. *Activo en Descubrir* o *Pausado*).
- **Tratamiento:** composición editorial y humana (foto protagonista + tipografía `Figtree`), sin dashboard administrativo, sin exceso de badges ni tarjetas decorativas.
- **Distinción público/privado:** acceso directo y separado a **Ver mi perfil** (cómo me ven los demás) frente a los controles privados de cuenta.

### B. Completitud del perfil (Profile Completion)
- **Prominencia:** segundo elemento de la pantalla, inmediatamente debajo del encabezado.
- **Contenido:** porcentaje real de completitud, indicador de progreso sobrio, explicación breve de por qué importa completar el perfil (generar confianza y mejores coincidencias) y acción primaria **"Completar perfil"** (o **"Seguir completando"**) que lleva directo al primer campo requerido faltante.
- **Estado completado:** al alcanzar el 100% de los campos requeridos, el bloque se contrae a un estado silencioso y sereno (confirmación discreta sin barra dominante ni presión visual).

### C. Mi cuenta (My Account)
- **Propósito:** gestionar información personal, pública y credenciales de acceso.
- **Subsecciones:**
  - **Editar perfil** (nombre visible, bio, ocupación/estudios, prompt editorial, intereses, hábitos).
  - **Tus fotos** (hasta 6 fotos privadas en bucket `profile-photos`, con estado `pending_review` / `approved` y limpieza EXIF/GPS en servidor).
  - **Vista previa pública** (*Ver cómo me ven*, separada de la edición).
  - **Datos de acceso** (método de autenticación activo: Email o Google, estado +18).

### D. Seguridad (Security)
- **Propósito:** control granular de privacidad, visibilidad y protección comunitaria.
- **Subsecciones:**
  - **Visibilidad en Descubrir** (pausar/reactivar aparición pública).
  - **Visibilidad de género** (`show_gender_on_profile`, control independiente).
  - **Consentimiento y visibilidad de afinidad política** (dos controles separados: consentimiento de procesamiento y decisión de exhibición pública; revocar el consentimiento elimina la etiqueta en servidor).
  - **Usuarios bloqueados** *(solo visible cuando exista listado/gestión real de desbloqueo; actualmente los bloqueos se ejecutan desde perfil/chat).*
  - **Documentos legales y normas** (Política de privacidad Ley 25.326, Términos de uso, Estándares +18 / CSAE).

### E. Preferencias (Preferences)
- **Propósito:** configurar filtros de Descubrir y comportamiento de la app.
- **Subsecciones:**
  - **Rango de edad** (`minAge` – `maxAge`).
  - **Banda de distancia** (`under5Km`, `fiveTo10Km`, `tenTo25Km`, tratada exclusivamente como filtro de Descubrir, nunca como dato público).
  - **Disponibilidad en Descubrir** (sincronizada con la única fuente de verdad de `discoveryEnabled`).
  - **Solo perfiles verificados** (`verifiedOnly`).
  - *Nota:* `looking_for` y las preferencias de notificaciones **no** deben mostrarse como controles operativos mientras no tengan comportamiento persistente real en backend.

### F. Soporte (Support)
- **Propósito:** ayuda accesible sin recargar la pantalla principal.
- **Contenido:**
  - **Preguntas frecuentes** (contenido estático curado sobre privacidad, +18, fotos y matches).
  - **Guía de seguridad y reporte** (documentación in-app).
  - **Reportar un problema / Enviar comentarios** *(marcado como propuesta futura hasta definir canal oficial de soporte, sin inventar integraciones ni correos ficticios).*

### G. Modo Tester (Tester Mode)
- **Visibilidad:** **exclusivo para testers autorizados**. Invisible para usuarios comunes y **excluido de compilaciones de producción** salvo beta controlada aprobada.
- **Identidad visual:** discreta pero inequívoca (ej. etiqueta monoespaciada `ENTORNO TESTER`).
- **Detalle arquitectónico:** ver Sección 7.

### H. Información de la aplicación y acciones de cuenta (Pie de pantalla)
- Ubicado al **final absoluto** de Mi espacio, separado visualmente de la navegación principal.
- Incluye en este orden:
  1. **Versión de la aplicación y build:** obtenida dinámicamente de los metadatos de la app (`package_info_plus` o equivalente en runtime; nunca hardcodeada).
  2. **Cerrar sesión:** finaliza la sesión autenticada sin borrar cuenta ni datos.
  3. **Eliminar cuenta:** acción final, destructiva e irreversible (ver Sección 8).

---

## 3. Responsabilidades de pantalla y secciones

| Elemento | Responsabilidad principal | Qué NO debe hacer |
|---|---|---|
| `Mi espacio` (hub) | Identidad, progreso real y acceso limpio a secciones | No mezclar formularios extensos inline ni duplicar filtros |
| `Mi cuenta` | Edición de perfil, fotos, vista previa y acceso | No exponer campos privados en consultas públicas |
| `Seguridad` | Consentimientos, visibilidad, privacidad y legales | No simular protección ocultando botones solo en UI |
| `Preferencias` | Filtros reales de Descubrir (`DiscoveryPreferences`) | No mostrar switches locales no persistidos |
| `Soporte` | Ayuda documentada y canales reales | No inventar tickets, chats ni emails inexistentes |
| `Modo Tester` | Herramientas de QA/Beta validadas en servidor | No acceder nunca a datos privados de terceros |

---

## 4. Reglas de completitud del perfil

El indicador de completitud debe calcularse **exclusivamente sobre datos reales persistidos** (nunca decorativo).

### Campos que suman al 100% (requeridos para perfil completo — 6 bloques, ~16.7% c/u)
1. **Nombre visible** (`display_name` ≥ 2 caracteres).
2. **Al menos 1 foto activa** (`profile_photos` con estado distinto de `removed`).
3. **Biografía** (`bio` no vacía).
4. **Al menos 1 intención de conexión** (`intentions` no vacía).
5. **Ciudad o zona general** (`city` ≥ 2 caracteres).
6. **Al menos 2 intereses** (`interests.length >= 2`).

### Campos opcionales (no penalizan el 100%)
- Ocupación / estudios (`occupation`).
- Hábitos (`exercise_habit`, `pets_habit`, `drink_habit`, `smoke_habit`).
- Prompt editorial (`prompt_question`, `prompt_answer`).
- Género visible (`show_gender_on_profile`).
- Afinidad política (`political_affinity_consent` / `affinity_label`).

### Comportamiento ante cambios, carga y errores
- **Si el usuario borra un campo requerido** (ej. elimina su bio o queda sin fotos aprobadas/activas), el porcentaje se recalcula a la baja de inmediato y reaparece la acción **"Completar perfil"**.
- **Cargando:** mostrar estado neutro sin porcentaje falso (`—` o skeleton sutil) mientras se hidrata desde servidor.
- **Error de persistencia:** nunca marcar un campo como completado si el `upsert` falló; mostrar error recuperable con reintento.
- **Independencia:** la completitud del perfil es independiente de `is_discovery_enabled` (pausado) y de la elegibilidad +18.

---

## 5. Propiedad de datos (Estado actual vs. requerido)

| Dato / Control | Estado actual en el repo | Qué falta para cierre completo |
|---|---|---|
| `profiles` (nombre, bio, ciudad, banda, intenciones, intereses, género, ocupación, hábitos, prompt) | **Persistido en Supabase** (`0001`, `0006` + `saveOnboardingProfile`) | Sincronizar edición posterior desde *Mi espacio → Editar perfil* hacia Supabase (hoy *Editar perfil* actualiza estado local) |
| `profile_photos` + Storage privado | **Persistido en Supabase** (`profile-photos` Edge Function, sin EXIF, URLs firmadas) | — |
| `profile_political_affinity` | **Persistido en Supabase** con trigger de revocación | Conectar toggle de revocación en *Privacidad y visibilidad* directo al backend |
| `DiscoveryPreferences` (edad, distancia, `verifiedOnly`, `discoveryEnabled`) | **Solo estado local** (`DiscoveryController`) | Definir si se persisten en tabla `profile_preferences` o almacenamiento local seguro; sincronizar `is_discovery_enabled` en `profiles` |
| `looking_for` | **Recogido en Onboarding y persistido en `0006`**, sin lógica de filtrado en Descubrir | Definir regla de producto y filtro SQL antes de exponerlo en Preferencias |
| Notificaciones (`_matchNotifications`, `_messageNotifications`) | **Solo estado local efímero** en `SettingsSheet` | Ocultar hasta implementar push/preferencias reales |
| Versión de la app (`0.1.0 (1)`) | **Hardcodeada** en `ProfilePage` y `SettingsSheet` | Leer dinámicamente desde metadatos del paquete |
| `delete-account` | **Persistido en servidor** (`delete-account` Edge Function + UI en *Datos de acceso*) | Agregar pruebas automatizadas de integración y política formal de retención de logs/reportes |
| `Tester Mode` | **No implementado** (solo *Modo prueba* local en `SettingsSheet` oculto en `production`) | Requiere rol server-side (`tester_roles` o claim JWT), entorno Staging y exclusión en producción |

---

## 6. Matriz de privacidad y visibilidad

| Campo | ¿Visible al público (Descubrir / Match)? | ¿Visible solo al dueño? | Control en servidor |
|---|---|---|---|
| `birth_date` | **No** (solo edad calculada) | Sí | Trigger +18 en `profiles` y Edge Functions |
| `city` | Sí (zona general) | Sí | RLS `profiles` |
| `distance_band` | **No como dato público** (solo filtro) | Sí | Filtro de consulta en Descubrir |
| `gender` | Solo si `show_gender_on_profile = true` | Sí | Columna booleana en `profiles` |
| `political_affinity` | Solo si `consent_granted = true` y `is_visible = true` | Sí | Tabla separada + trigger de revocación |
| `profile_photos` | Solo `moderation_status = 'approved'` vía URL firmada | Propias (`pending_review` y `approved`) | Edge Function `profile-photos` + bucket privado |
| `blocks` / `reports` | **Nunca** | Solo propios / moderación | RLS estricto (`0002`, `0003`) |

---

## 7. Arquitectura de Modo Tester

Debe distinguirse estrictamente entre:
1. **Entorno Staging:** infraestructura Supabase aislada con datos ficticios.
2. **Beta Tester Program:** personas autorizadas probando versiones tempranas.

### Reglas de seguridad obligatorias
- **Autorización en servidor:** el rol de tester debe validarse en backend (tabla protegida por RLS o `app_metadata` firmado por servidor), **nunca** mediante flags locales, rutas ocultas o checks solo en Flutter.
- **Aislamiento total:** las herramientas de tester **nunca** pueden dar acceso a conversaciones privadas, datos sensibles ni cuentas de otros usuarios reales.
- **Edad mínima +18:** sigue siendo obligatoria sin excepciones.
- **Exclusión en producción:** compilaciones `APP_ENV=production` excluyen Modo Tester salvo habilitación explícita de beta controlada y auditada.
- **Revocación:** quitar el rol en servidor invalida de inmediato el acceso en el siguiente refresh de sesión/consulta.

---

## 8. Información de la aplicación y acciones de cuenta

- **Versión:** lectura dinámica del `versionName` y `versionCode` reales del binario.
- **Cerrar sesión:** limpia sesión local + `supabase.auth.signOut()` + `GoogleSignIn.signOut()`, redirigiendo a `/welcome` sin eliminar datos del servidor.
- **Eliminar cuenta (acción final, destructiva e irreversible):**
  1. Confirmación explícita en diálogo dedicado explicando consecuencias (borrado permanente de usuario, perfil, afinidad política, fotos privadas, matches y mensajes).
  2. Reautenticación reciente cuando la sesión supere el umbral de seguridad definido.
  3. Ejecución server-side (`delete-account` Edge Function): borra objetos en `profile-photos` y `verification-selfies`, y ejecuta `auth.admin.deleteUser` (cascada en PostgreSQL).
  4. Manejo explícito de estados: cargando (bloquea doble tap), éxito (limpia estado local y vuelve a `/welcome`) y error recuperable con reintento.
  5. **Retención:** no prometer borrado de registros legales/seguridad (ej. reportes ya emitidos o logs de auditoría anonimizados) si la política de retención exige conservarlos.

---

## 9. Principios de diseño visual

- **Dirección:** *Editorial Experimental*, intensidad equilibrada.
- **Paleta de referencia (`DESIGN_SYSTEM.md`):** `warmPaper` (`#F6F2EA`), `ink` (`#201D24`), `deepViolet` (`#43205F`), `lavender` (`#B99AD6`), `terracotta` (`#E6A17E`), `white` (`#FFFFFF`).
- **Qué evitar (anti-patrones genéricos):**
  - Grillas de tarjetas redondeadas idénticas.
  - Exceso de pills, badges, sombras o gradientes decorativos.
  - Íconos sobredimensionados en cajas de colores repetitivas.
  - Emojis como decoración de interfaz.
  - Estética genérica de panel SaaS/fintech.
- **Qué priorizar:**
  - Tipografía editorial (`Figtree` + `IBMPlexMono` tabular solo para metadatos/porcentajes).
  - Espaciado generoso, líneas divisoras sutiles, asimetría controlada y fotografía protagonista.

---

## 10. Especificaciones de interacción

- **Tap en "Completar perfil":** abre directamente la hoja o flujo del primer campo requerido pendiente.
- **Tap en "Ver cómo me ven":** abre vista previa de solo lectura; nunca mezcla controles de edición.
- **Tap en cada fila de sección:** navega o abre sheet modal con transición editorial suave (respetando `MediaQuery.disableAnimationsOf`).
- **Cerrar sesión / Eliminar cuenta:** requieren confirmación clara en acciones destructivas y deshabilitan interacciones repetidas mientras están en curso.

---

## 11. Requisitos de accesibilidad

- Contraste mínimo **WCAG AA** (`4.5:1` texto normal, `3:1` texto grande).
- Áreas táctiles mínimas de **48×48 dp** (Android) / **44×44 pt** (iOS).
- Soporte completo hasta **`TextScaler` 200%** sin desbordamientos (`Flexible`/`Expanded`, scroll vertical).
- `Semantics` explícitos en fotografía de perfil, barra de completitud, switches y acciones destructivas.
- Respeto de `disableAnimations` del sistema.

---

## 12. Estados de carga, vacío, éxito, error y deshabilitado

- **Carga:** indicadores discretos sin saltos de layout; porcentaje de completitud en estado neutro hasta hidratar.
- **Vacío:** si faltan fotos o bio, el bloque de completitud guía con texto claro qué falta.
- **Éxito:** confirmación breve tras guardar perfil, revocar afinidad o cerrar sesión.
- **Error:** mensajes en español natural con acción de reintento; nunca simular éxito local cuando falla el servidor.
- **Deshabilitado:** botones de envío/eliminación bloqueados durante operaciones asíncronas para evitar doble tap.

---

## 13. Dependencias y orden de implementación (cuando se apruebe)

1. Cerrar decisiones abiertas (Sección 15).
2. Sincronizar edición de *Mi espacio* (*Editar perfil*, *Privacidad y visibilidad*, `is_discovery_enabled`) con Supabase.
3. Implementar cálculo real de completitud de perfil y lectura dinámica de versión de app.
4. Rediseñar `ProfilePage` y sus sub-vistas siguiendo la nueva Arquitectura de Información y principios editoriales.
5. Ocultar controles no persistidos (notificaciones placeholder, `looking_for` si no filtra aún).
6. Añadir pruebas de widgets, accesibilidad (200% `TextScaler`) e integración RLS.

---

## 14. Criterios de aceptación

- [ ] La pantalla responde inmediatamente quién soy, qué falta completar y dónde controlar privacidad/cuenta.
- [ ] El porcentaje de completitud refleja datos reales persistidos y pasa a estado silencioso al llegar al 100%.
- [ ] Edición y vista previa pública están claramente separadas.
- [ ] No hay switches ni filtros visibles que solo guarden en memoria local fingiendo persistencia.
- [ ] Versión de app es dinámica; Cerrar sesión y Eliminar cuenta están al final y claramente diferenciados.
- [ ] Modo Tester es invisible para usuarios comunes y no está implementado en cliente sin validación server-side.
- [ ] Cumple WCAG AA, 48dp táctil y `TextScaler` al 200%.

---

## 15. Decisiones abiertas (requieren aprobación del Project Lead)

1. **Persistencia de `DiscoveryPreferences`:** ¿se guardan en una nueva tabla `profile_preferences` en Supabase (para sincronizar entre dispositivos) o en almacenamiento local del dispositivo?
2. **`looking_for`:** ¿cómo debe filtrar exactamente en `SupabaseDiscoveryRepository` antes de exponerlo en Preferencias?
3. **Soporte:** ¿cuál será el canal oficial de contacto/soporte (email, formulario web o módulo in-app) y qué preguntas frecuentes se publicarán?
4. **Política de retención al eliminar cuenta:** confirmar si los reportes de seguridad (`reports`) se anonimizan o se conservan por plazo legal antes de redactar la promesa exacta en el diálogo de eliminación.
5. **Reautenticación previa a Eliminar cuenta:** definir ventana máxima de sesión (ej. exigir re-login si la sesión tiene más de 5–15 minutos).
6. **Beta Tester Program:** definir si existirá en el MVP o se posterga para después del lanzamiento inicial en Play Store.

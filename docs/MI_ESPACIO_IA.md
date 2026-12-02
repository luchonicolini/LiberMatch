# Mi espacio — arquitectura de información aprobada

> **Estado:** árbol de navegación **aprobado** por dirección de producto (2026-12-02).
> **Decisiones D-05 a D-08:** **cerradas** y registradas en este documento.
> **Implementación:** Fase 2 (solo UI) implementada en el working tree, **sin commit**. Fases 3 y 4 no autorizadas.
> **Alcance:** hub MSP-01, edición de perfil, vista previa pública, preferencias de Descubrimiento, privacidad, seguridad, cuenta y ajustes.
> **Fuera de alcance:** onboarding, pantalla de Descubrimiento, mensajería, verificación de identidad, Founder Gold y lista de bloqueados.
> **Verificación Fase 2:** `flutter analyze` sin issues; `flutter test` con un fallo preexistente y ajeno a este cambio (router/onboarding, ver §12).

---

## 0. Estado de las decisiones

| ID | Decisión | Estado |
|---|---|---|
| D-01 | Ajustes se abre solo con el engranaje | **Aprobada** |
| D-02 | Se elimina "Ver mi perfil" | **Aprobada** |
| D-03 | Fotos dentro de Editar perfil | **Aprobada** |
| D-04 | Privacidad y Seguridad fusionadas | **Aprobada** |
| D-05 | Visibilidad de género resuelta en servidor | **Aprobada** |
| D-06 | Consentimiento y visibilidad de afinidad separados y persistentes | **Aprobada** |
| D-07 | Preferencias de Descubrimiento en tabla propia | **Aprobada** |
| D-08 | Distancia como filtro de búsqueda, no atributo público | **Aprobada** |
| D-09 | Uso de `looking_for` | Pendiente |
| D-10 | Filtros de edad/intenciones en cliente o servidor | Pendiente |
| D-11 | Guardado explícito del perfil | Pendiente |
| D-12 | Notificaciones persistentes | Pendiente |
| D-13 | Lista de bloqueados | Pendiente |
| D-14 | Cambio de correo/contraseña y sesiones | Pendiente |
| D-15 | Modelo de restricción/suspensión | Pendiente |
| D-16 | Persistencia de términos aceptados | Pendiente |
| D-17 | Defaults de Descubrimiento y criterio de completitud | Pendiente — **no aprobar valores todavía** |
| D-18 | Exclusión de Modo prueba por build | Pendiente |
| D-19 | Fuente de distancia para el filtro | Pendiente — derivada de D-08 |

---

## 1. Diagnóstico que motiva el cambio

### 1.1 Duplicaciones de navegación

| Hoy | Problema |
|---|---|
| Engranaje del encabezado + fila "Ajustes" | Abren la misma hoja. |
| "Ver cómo me ven" + "Ver mi perfil" | Abren la misma vista previa. |
| "Quién quiero conocer" + "Privacidad y visibilidad" | Repiten pausa y distancia; el primero abre una hoja que no filtra por `looking_for`. |
| "Datos de acceso" + "Seguridad" | Dos destinos para "cuenta"; el segundo es solo informativo. |
| "Probar Onboarding" en Ajustes + Preferencias | Herramienta de desarrollo duplicada. |
| Versión en el hub + Ajustes | Dato repetido. |

### 1.2 Estados engañosos

| Hoy | Realidad |
|---|---|
| La cabecera dice "Perfil completo" salvo que se pause | No calcula completitud; es un texto fijo. |
| "Perfil pausado" | Solo cambia un booleano en memoria; no se persiste ni pausa la visibilidad en servidor. |
| "Guardar cambios" en Editar perfil | Cierra la hoja; no persiste los cambios fuera del onboarding. |
| Switch "Mostrar mi género" | No se aplica en servidor: la fila completa de `profiles` sigue accesible por RLS. |
| Switch "Mostrar afinidad política" | La RLS protege la tabla, pero la UI pública no la muestra; la vista previa propia sí. |
| Ajustes de notificaciones | Son `setState`; no guardan ni integran permisos del sistema. |

### 1.3 Hallazgo crítico de privacidad

La política `profiles_select_community` es **RLS a nivel fila**. Mientras la comunidad pueda seleccionar la fila de `profiles`, puede leer **todas sus columnas**, incluidas `birth_date`, `gender` y `looking_for`, aunque la interfaz no las muestre.

Esto no se corrige ocultando campos en Flutter. **D-05 lo resuelve en servidor.**

---

## 2. Principios

1. **Una función, una entrada.** Ningún destino se alcanza por dos caminos.
2. **Un dato, un dueño.** Cada control tiene una sola fuente de verdad y un solo lugar de edición.
3. **Editar no es previsualizar.** Modificar el perfil y ver el perfil público son experiencias distintas.
4. **Consentimiento ≠ visibilidad ≠ ocultamiento.** Otorgar, mostrar y borrar son decisiones separadas.
5. **No mostrar controles decorativos.** Si no persiste, no tiene enforcement o no tiene efecto real, no se muestra.
6. **Estados honestos.** Completitud, disponibilidad y elegibilidad no se mezclan en una etiqueta.
7. **Diseño editorial, no panel administrativo.** La persona y su relato primero; la configuración, discreta.
8. **Mobile-first y accesible.** Toques ≥ 48 dp, texto hasta 200 %, foco y semántica explícitos.

---

## 3. Árbol de navegación aprobado

```text
Mi espacio (MSP-01)
│
├── [engranaje, única entrada] Ajustes (SET-01)
│   ├── Notificaciones                         [no mostrar hasta D-12]
│   ├── Vibración al deslizar                  [preferencia local]
│   ├── Versión de la app
│   └── Modo prueba                            [solo build no productiva; D-18]
│       └── Probar Onboarding
│
└── Cuerpo
    │
    ├── Cabecera
    │   ├── Retrato + nombre + edad + zona
    │   ├── Estado de perfil: completo / faltan datos
    │   ├── Estado de descubrimiento: visible / pausado
    │   ├── Aviso de elegibilidad (solo si existe un estado real)
    │   └── CTA: "Ver cómo me ven" → PRF-04
    │
    ├── 01 · PERFIL
    │   └── "Editar perfil" (PRF-02)  [n fotos]
    │       ├── Fotos
    │       ├── Identidad visible
    │       ├── Presentación
    │       ├── Intereses
    │       ├── Hábitos
    │       └── Lo que estoy buscando
    │
    ├── 02 · DESCUBRIMIENTO
    │   └── "Preferencias de descubrimiento" (PRF-05)
    │       ├── Disponibilidad: visible / pausado   [tras persistencia, Fase 3]
    │       ├── Rango de edad                      [tras persistencia, Fase 3]
    │       ├── Distancia máxima                   [no mostrar hasta D-19]
    │       ├── Intenciones que quiero ver         [tras persistencia, Fase 3]
    │       ├── Solo perfiles verificados          [tras persistencia, Fase 3]
    │       ├── Ampliar búsqueda si no hay resultados [tras persistencia, Fase 3]
    │       └── A quién quiero conocer             [no mostrar hasta D-09]
    │
    ├── 03 · PRIVACIDAD Y SEGURIDAD (PRV-01)
    │   ├── Visibilidad de género               [visible tras enforcement D-05]
    │   ├── Afinidad política
    │   │   ├── Consentimiento
    │   │   ├── Etiqueta
    │   │   └── Visibilidad en el perfil
    │   ├── Cómo cuidamos tus datos
    │   ├── Consejos de seguridad
    │   ├── Bloqueados y reportes               [futuro: no hay lista]
    │   └── Documentos legales
    │
    └── 04 · CUENTA Y SESIÓN (ACC-06)
        ├── Sesión actual
        ├── Edad +18
        ├── Cerrar sesión
        └── Eliminar cuenta y datos
```

**Reglas de entrada aprobadas:**

- Ajustes solo se abre con el engranaje; no hay fila "Ajustes".
- "Ver cómo me ven" es la única entrada a la vista previa.
- No se muestran controles que aún no persisten o no tienen enforcement.

### 3.1 Copy aprobado del hub

La dirección de producto aprobó estas filas y subtítulos; la implementación debe respetarlos.

| Sección | Título | Subtítulo aprobado |
|---|---|---|
| Cabecera | Nombre · Edad | Zona · Estado del perfil |
| CTA | — | "Ver cómo me ven" |
| 01 | Perfil | Editar información y fotografías |
| 02 | Descubrimiento | Preferencias y disponibilidad |
| 03 | Privacidad y seguridad | Consentimientos y protección |
| 04 | Cuenta y sesión | Acceso y administración de cuenta |
| Engranaje | Ajustes | Entrada independiente, fuera del cuerpo |

**Identificadores retirados:** `PRF-01` (Mi perfil) y `PRF-03` (Editar fotos) dejan de existir como pantallas. Sus funciones se absorben en PRF-02. `PRF-04` (vista previa) y `PRF-05` (preferencias) conservan su identificador para no romper la trazabilidad con `docs/UX_ONBOARDING_PROFILE.md`.

---

## 4. Responsabilidades por pantalla

| Pantalla | Propósito | Contiene | No contiene | Acción primaria | Estados |
|---|---|---|---|---|---|
| **MSP-01 Mi espacio** | Centro de cuenta y perfil | Cabecera, estados, 4 filas, CTA de vista previa, engranaje | Configuración inline, legales, datos de cuenta | "Ver cómo me ven" | Perfil vacío, incompleto, completo, pausado, error, sin conexión |
| **PRF-02 Editar perfil** | Modificar información del perfil | Fotos, identidad visible, presentación, intereses, hábitos, intenciones propias | Preferencias de Descubrimiento, afinidad, cuenta, legales | "Guardar cambios" | Sin foto, foto en revisión, error por sección, cambios sin guardar, guardando, error de guardado |
| **PRF-04 Vista previa** | Ver el perfil como lo ve otra persona | Solo lo público según reglas de visibilidad | Fecha de nacimiento, correo, teléfono, `looking_for`, preferencias, consentimientos, moderación, bloqueos, banda de distancia | Cerrar | Foto pendiente, campos ocultos, sin foto |
| **PRF-05 Preferencias de Descubrimiento** | Controlar a quién veo y quién me ve | Pausa, edad, filtro de intenciones, verificados, expansión | Perfil propio, afinidad, notificaciones, cuenta | "Guardar preferencias" | Sin resultados, preferencias sin guardar, guardando, error |
| **PRV-01 Privacidad y seguridad** | Controlar visibilidad y acceder a seguridad/legales | Género, afinidad, resumen de datos, consejos, legales | Perfil editable, preferencias de Descubrimiento, cuenta | Cambios persistentes | Consentimiento revocado, etiqueta ausente, documento abierto |
| **ACC-06 Cuenta y sesión** | Gestionar sesión y eliminación | Sesión, +18, cerrar sesión, eliminar cuenta | Perfil, privacidad, notificaciones | "Cerrar sesión" / "Eliminar cuenta" | Sesión activa/inactiva, eliminación en curso, error |
| **SET-01 Ajustes** | Preferencias globales de la app | Vibración, versión, modo prueba* | Legales, privacidad, cuenta, perfil, notificaciones** | Cambios inmediatos | Producción/no producción |

`*` Solo en build no productiva, excluida en compilación (D-18).
`**` No se muestran hasta que exista persistencia real (D-12).

**Nota de fases:** PRF-05 se implementa visualmente en la Fase 2, pero ningún control de preferencias se presenta como operativo hasta la Fase 3. En la Fase 2 la pantalla puede mostrar la sección con un estado editorial de "Disponible próximamente" o no mostrar la fila; lo que no puede ocurrir es un switch que cambie solo memoria local.

---

## 5. Editar perfil vs. vista previa pública

### 5.1 Separación

- **Editar perfil** modifica datos. Su acción es explícita: guardar, con estados de guardado, éxito y error.
- **Ver cómo me ven** es de solo lectura. No tiene acciones de edición; solo cierra.
- Ambas usan el mismo modelo de visibilidad, pero **no comparten pantalla ni estado de edición**.

### 5.2 Reglas de la vista previa

La vista previa debe:

1. Mostrar únicamente campos que el perfil público puede mostrar.
2. Aplicar los mismos predicados que el perfil público: `show_gender_on_profile`, `consent_granted && is_visible && affinity_label != null`, foto `approved`.
3. Indicar "Foto en revisión" cuando la principal no está aprobada, en lugar de mostrarla como publicada.
4. Mostrar edad, nunca fecha de nacimiento.
5. Mostrar zona/ciudad amplia, nunca coordenadas ni banda de distancia (D-08).
6. No mostrar `looking_for`, preferencias de Descubrimiento, consentimientos, estado de moderación, bloqueos ni datos de cuenta.
7. No inventar identidad cuando el perfil está vacío: mostrar un estado vacío editorial.

### 5.3 Brecha actual a resolver

Hoy la vista previa muestra género y afinidad si los flags están activos, pero **el perfil público de Descubrimiento no renderiza ninguno de los dos**. Es decir, la vista previa promete más visibilidad de la que existe.

Con D-05 y D-06 cerradas, la implementación debe alinear la vista previa con el perfil público real antes de declarar "así te ven". Mientras el perfil público no muestre esos campos, la vista previa tampoco debe mostrarlos.

---

## 6. Controles sensibles — decisiones cerradas

### 6.1 D-05 — Género y visibilidad

**Decisión aprobada:** la visibilidad de género se resuelve en servidor. No se confía en ocultar campos desde Flutter.

| Aspecto | Decisión |
|---|---|
| Dónde se almacena | `profiles.gender` y `profiles.show_gender_on_profile`. |
| Qué se guarda | Categoría de género y un booleano de visibilidad. |
| Acceso público objetivo | La comunidad **nunca** lee la fila base `profiles`. Lee una superficie pública con columnas explícitas. |
| Género visible | Solo si `show_gender_on_profile = true`; si es `false`, la superficie pública devuelve `null` o no incluye la columna. |
| Fecha de nacimiento | **Nunca** se expone; la superficie pública devuelve edad calculada. |
| `looking_for` | **No** se expone hasta cerrar D-09. |
| Quién accede | Comunidad elegible: +18, onboarding completo, descubrimiento activo y sin bloqueo. Titular: acceso completo a su fila. |
| Cómo se desactiva | El switch `show_gender_on_profile` deja de mostrar el género en la superficie pública. **No borra el dato.** |
| ¿Es consentimiento? | No. Es una preferencia de visualización. |
| Efecto de "ocultar" | El género deja de ser legible por la comunidad y de mostrarse en la vista previa. El valor sigue almacenado para el titular. |

**Diseño técnico a validar antes de SQL (sin implementar aún):**

- Retirar el acceso comunitario directo a `profiles`.
- Exponer una vista o RPC pública con columnas mínimas: identidad pública, edad calculada, ciudad, presentación, intereses, hábitos, verificación y flags públicos.
- Devolver género condicionado al flag; excluir `birth_date` y `looking_for`.
- Mantener el acceso completo del titular por política propia.
- Actualizar Descubrimiento y las Edge Functions que hoy leen `profiles` para usar la superficie pública.
- Probar con dos usuarios reales que A no puede leer `birth_date`, `looking_for` ni el género oculto de B.

> El mecanismo exacto (vista `security_invoker`, RPC `security definer` o permisos por columna) se define en la fase de seguridad. La invariante ya está cerrada: **el servidor no entrega esos datos a la comunidad**.

### 6.2 D-06 — Afinidad política: consentimiento y visibilidad

**Decisión aprobada:** consentimiento y visibilidad son dos controles independientes y persistentes.

| Aspecto | Decisión |
|---|---|
| Dónde se almacena | Tabla separada `profile_political_affinity`: `consent_granted`, `affinity_label`, `is_visible`, `consent_updated_at`. |
| Qué se guarda | Una etiqueta general (máx. 80 caracteres) y el estado del consentimiento. Sin historial ni texto libre. |
| Control 1 — consentimiento | "Permitir que LiberMatch use mi afinidad política". Habilita guardar la etiqueta. Sin consentimiento no hay etiqueta. |
| Control 2 — visibilidad | "Mostrar mi afinidad en mi perfil". Solo se habilita si hay consentimiento y etiqueta. |
| ¿Visible públicamente? | Solo si `consent_granted = true`, `is_visible = true` y hay etiqueta. La RLS ya lo exige. |
| Quién accede | Titular siempre; comunidad elegible solo con ambos flags y sin bloqueo; servidor para operación. |
| Cómo se oculta la visibilidad | `is_visible = false`: se conservan consentimiento y etiqueta; deja de mostrarse. |
| Cómo se revoca el consentimiento | `consent_granted = false`: el trigger borra `affinity_label`, fuerza `is_visible = false` y actualiza `consent_updated_at`. Es irreversible: volver a compartir exige nuevo consentimiento y nueva etiqueta. |
| Diferencia clave | **Consentir** habilita el tratamiento; **mostrar** decide si se exhibe. No son intercambiables. |

**Cambios de servidor requeridos (fase de seguridad):**

- Extender el trigger para que `is_visible` solo pueda ser `true` si hay consentimiento y etiqueta.
- Exponer la afinidad a la comunidad solo por la superficie pública condicionada, nunca por `select *` de `profiles`.
- Persistir ambos controles desde la UI; hoy el cliente expone un único switch.

### 6.3 Independencia entre género y afinidad

- El switch de género **no** puede apagar la afinidad ni al revés.
- No existe un "modo privacidad" maestro que mezcle ambos.
- Revocar afinidad no altera género, fotos ni preferencias.
- Ocultar género no cambia el consentimiento de afinidad.
- Cada control declara en una línea qué se guarda, quién lo ve y qué pasa al desactivarlo.

---

## 7. Matriz de visibilidad y privacidad

> **Situación actual:** `profiles_select_community` es RLS a nivel fila. Mientras no se implemente D-05, la comunidad elegible puede leer todas las columnas de la fila, aunque la UI no las muestre.
>
> **Objetivo D-05:** la comunidad lee solo una superficie pública con columnas explícitas; el titular conserva acceso completo.

| Dato | Almacenamiento | Visible en UI pública hoy | Acceso actual | Acceso objetivo (D-05/D-06/D-08) | Cómo se oculta | Efecto al revocar |
|---|---|---|---|---|---|---|
| Nombre | `profiles.display_name` | Sí | Fila completa | Superficie pública | No ocultable | N/A |
| Fecha de nacimiento | `profiles.birth_date` | No | **Sí, en la fila** | **Nunca**; solo edad calculada | Sin control de usuario | N/A |
| Edad | Derivada | Sí | Derivada | Calculada en servidor | N/A | N/A |
| Género | `profiles.gender` | No en Descubrimiento | **Sí, en la fila** | Solo si `show_gender_on_profile`; si no, `null` | Switch de visibilidad | No borra el dato |
| Flag mostrar género | `profiles.show_gender_on_profile` | Es un flag | Sí | Superficie pública | Switch | No aplica |
| Fotos | `profile_photos` + bucket privado | Solo `approved` | URLs firmadas 15 min | Igual, con RLS por estado/bloqueo | Eliminar o moderar | N/A |
| Bio, ocupación, pregunta, hábitos, intereses, ciudad | `profiles.*` | Sí | Fila completa | Superficie pública | Editar/borrar el campo | N/A |
| `looking_for` | `profiles.looking_for` | No | **Sí, en la fila** | **No expuesto hasta D-09** | Sin UI | N/A |
| Banda de distancia | `profiles.distance_band` | Sí, en detalle | Fila completa | **No es atributo público** (D-08); solo preferencia privada | Se quita de la superficie pública | N/A |
| Afinidad política | `profile_political_affinity.affinity_label` | No en Descubrimiento; sí en vista previa propia | Solo con consentimiento + visibilidad | Igual, más superficie pública condicionada | `is_visible = false` o revocación | Borra etiqueta, oculta y baja consentimiento |
| Consentimiento de afinidad | `profile_political_affinity.consent_granted` | No | Titular y servidor | Igual | Revocación explícita | Queda en `false` |
| Correo / teléfono | `auth.users` | No | No en `profiles` | Igual | N/A | N/A |
| Términos aceptados | Solo estado local | No | **No persistido** | Persistencia pendiente D-16 | N/A | N/A |
| `is_discovery_enabled` | `profiles.is_discovery_enabled` | No | RLS y Edge Functions | Espejo de enforcement de las preferencias | Cambiar flag | N/A |
| Bloqueos / reportes | `blocks`, `reports` | No como lista | RLS los usa | Igual | N/A | N/A |

### 7.1 Consecuencias

- No prometer "ocultar género" en la UI hasta que D-05 esté implementado en servidor. En la fase visual, el control se oculta o se etiqueta como no disponible.
- La fecha de nacimiento y `looking_for` no deben exponerse en la UI ni en consultas comunitarias.
- La banda de distancia desaparece del perfil público y de la vista previa (D-08).
- La afinidad requiere ambos flags; la RLS actual ya lo aplica, pero la UI pública aún no la renderiza.

---

## 8. Modelo de estados

Tres estados independientes, nunca fusionados en una sola etiqueta.

### 8.1 Completitud del perfil

| Aspecto | Definición |
|---|---|
| Fuente | Campos reales del perfil (`OnboardingProfile` / `is_onboarding_complete`). |
| Criterio | Pendiente de confirmar en D-17. Se propone el criterio implementado: nombre ≥ 2, fecha válida +18, género, `looking_for` no vacío, ≥ 1 intención, ≥ 1 foto, ciudad y reglas aceptadas. |
| Etiquetas | "Perfil completo" / "Faltan datos". |
| Acción | "Completar perfil" abre PRF-02 en la primera sección faltante. |
| No significa | No dice si el perfil está visible ni si la cuenta está habilitada. |

### 8.2 Disponibilidad en Descubrimiento

| Aspecto | Definición |
|---|---|
| Fuente | `profiles.is_discovery_enabled`, escrito en la misma operación que las preferencias (D-07). |
| Etiquetas | "Visible en Descubrimiento" / "Pausado". |
| Regla | Solo se muestra "Pausado" si el servidor confirma `is_discovery_enabled = false`. |
| Acción | Pausar/reanudar desde PRF-05, con persistencia. |
| No significa | Un perfil pausado **no** es un perfil incompleto. |

### 8.3 Elegibilidad y restricciones de cuenta

| Aspecto | Definición |
|---|---|
| Fuente | Edad +18 confirmada, onboarding completo, sesión válida y RLS del servidor. |
| Etiquetas | Solo si hay un estado real: "Verificación pendiente", "Cuenta restringida". |
| Restricciones | **No implementadas**: no existe modelo de suspensión ni motivo de restricción (D-15). |
| Regla | No inventar "cuenta pausada", "suspendida" ni porcentajes de completitud. |
| Acción | Si falta elegibilidad, explicar el requisito y ofrecer completar o contactar soporte cuando exista canal. |

### 8.4 Presentación en la cabecera

- Dos indicadores separados: completitud y disponibilidad.
- La elegibilidad solo aparece si hay un problema real.
- Ejemplos válidos: "Perfil completo · Visible", "Faltan datos · No visible", "Perfil completo · Pausado".
- Prohibido: "Perfil completo" fijo, "Perfil pausado" por un switch local, o un único estado que mezcle conceptos.

---

## 9. Inventario y clasificación de ajustes

Categorías:

- **[P] Implementado y persistido.**
- **[L] Implementado solo localmente** (se pierde al reiniciar o no llega al servidor).
- **[N] No implementado.**
- **[F] Propuesto para fase futura.**

| Ajuste / dato | Categoría | Evidencia / nota | Tratamiento |
|---|---|---|---|
| Fotos del perfil | **[P]** | Subida inmediata a Storage/Edge Function; RLS por estado. | PRF-02. |
| Nombre, bio, ocupación, pregunta, intereses, hábitos, intenciones propias | **[P] en onboarding / [L] en Mi espacio** | `completeOnboarding` guarda; los métodos de edición no llaman a `saveOnboardingProfile`. | PRF-02 debe persistir antes de mostrarse como "Guardar cambios" (D-11). |
| Fecha de nacimiento | **[P]**, no editable | Se guarda en onboarding; no hay edición. | Se muestra solo edad. |
| Género (valor) | **[P]**, no editable desde Mi espacio | Se guarda en onboarding. | Lectura; edición futura sujeta a Q-03. |
| Mostrar género | **[P] en onboarding / [L] en Mi espacio; sin enforcement** | Flag persistido; RLS expone la fila. | No mostrar hasta implementar D-05. |
| `looking_for` | **[P]**, sin uso | Persistido; no filtra ni se muestra. | No mostrar hasta D-09. |
| Afinidad: consentimiento y etiqueta | **[P] en onboarding / [L] en Mi espacio** | Tabla separada + trigger de revocación. | PRV-01 con guardado persistente (D-06). |
| Afinidad: visibilidad (`is_visible`) | **[P] en servidor, [N] en UI** | Existe en la tabla; el cliente no la expone. | Segundo control separado (D-06). |
| Distancia del perfil | **[P] en onboarding / [L] en Mi espacio** | `profiles.distance_band`; slider local. | No es atributo público (D-08); migrar a preferencia privada. |
| Rango de edad | **[L]** | `DiscoveryPreferences` en memoria; filtro cliente. | Persistir; validar servidor (D-10). |
| Distancia máxima de búsqueda | **[L]** | En memoria; no hay fuente de distancia real. | Persistir, pero **no mostrar** hasta D-19. |
| Filtro de intenciones | **[L]** | En memoria; se aplica al listado. | Persistir y distinguir de intenciones propias. |
| Solo perfiles verificados | **[L]** | En memoria; se aplica en query. | Persistir. |
| Ampliar edad/distancia si no hay resultados | **[L]** | En memoria. | Persistir o no mostrar. |
| Pausar Descubrimiento | **[L]**, con flag de servidor sin conectar | `is_discovery_enabled` existe; el switch no lo escribe. | Conectar antes de mostrar "Pausado" (D-07). |
| Vibración al deslizar | **[L]** | `hapticsEnabled` en memoria. | Preferencia local en Ajustes; puede persistirse localmente. |
| Notificaciones de matches y mensajes | **[L]**, sin permisos del sistema | `setState` en `SettingsSheet`. | No mostrar hasta persistir + permiso (D-12). |
| Probar Onboarding | **[P]**, gate por `isProduction` en runtime | Copia sin gate en Preferencias. | Única entrada en Ajustes, excluida por build (D-18). |
| Versión de la app | **[P]**, texto hardcodeado | "LiberMatch · v0.1.0 (1)". | Solo en Ajustes; idealmente desde `package_info`. |
| Documentos legales | **[P]**, contenido estático in-app | `LegalDocumentSheet`. | Solo en PRV-01. |
| Cerrar sesión | **[P]** | `accessController.signOut`. | ACC-06. |
| Eliminar cuenta | **[P]** con Supabase; local en preview | Edge Function `delete-account`. | ACC-06 con confirmación. |
| Cambiar correo / contraseña | **[N]** | No hay flujo ni verificación. | No mostrar (D-14). |
| Sesiones activas | **[N]** | Sin modelo. | No mostrar (D-14). |
| Lista de bloqueados | **[N]** | Solo acciones de bloquear/reportar. | No mostrar fila vacía (D-13). |
| Verificación telefónica / identidad | **[N]** | Sin flujo. | Fuera de alcance. |
| Founder Gold | **[N]** operativo | Concepto aprobado, sin operación. | Fuera de alcance. |
| Restricciones / suspensión de cuenta | **[N]** | Sin modelo. | No inventar estado (D-15). |
| Aceptación de términos | **[L]** | `acceptedRules` no se persiste. | Persistir si se usa como compuerta (D-16). |

**Regla de producto:** un control **[L]** puede mostrarse solo si el usuario entiende que el cambio es de esa sesión; si parece permanente, no se muestra. Un control **[N]** no se muestra. Un **[F]** se documenta, no se implementa.

---

## 10. Dueño de cada dato

| Dato / estado | Fuente de verdad | Persistencia actual | Dueño de UI |
|---|---|---|---|
| Identidad (nombre, edad, género, ciudad) | `profiles` + superficie pública D-05 | Sí (onboarding) | PRF-02 |
| Fotos | `profile_photos` + Storage | Sí | PRF-02 |
| Presentación, intereses, hábitos | `profiles` | Sí (onboarding) | PRF-02 |
| Intenciones propias | `profiles.intentions` | Sí (onboarding) | PRF-02 |
| `looking_for` | `profiles.looking_for` | Sí, sin uso | PRF-05 solo si D-09 |
| Visibilidad de género | `profiles.show_gender_on_profile` + superficie pública D-05 | Sí | PRV-01 tras D-05 |
| Afinidad y consentimiento | `profile_political_affinity` | Sí | PRV-01 |
| Distancia (filtro) | `profile_discovery_preferences.distance_band` (D-07) | Parcial (legacy en `profiles`) | PRF-05 solo si D-19 |
| Edad, intenciones, verificados, expansión | `profile_discovery_preferences` (D-07) | No | PRF-05 |
| Pausa de Descubrimiento | `profile_discovery_preferences.discovery_enabled` + espejo `profiles.is_discovery_enabled` | Parcial | PRF-05 |
| Notificaciones | Preferencias locales + SO | No | SET-01 cuando exista (D-12) |
| Vibración | Preferencias locales de la app | No | SET-01 |
| Sesión | Supabase Auth | Sí | ACC-06 |
| Aceptación de términos | Registro de consentimientos | No | ACC-06 / legal (D-16) |
| Versión | Build/paquete | Estática | SET-01 |

---

## 11. Preferencias de Descubrimiento: fuente única (D-07 / D-08)

### 11.1 Situación actual

| Campo | Dónde vive hoy | Persistencia | Se usa para |
|---|---|---|---|
| `distance_band` | `OnboardingProfile.distanceBand` y `profiles.distance_band` | Sí, al completar onboarding | Mostrar banda propia en vista previa |
| `distanceBand` | `DiscoveryPreferences.distanceBand` | No (memoria) | Filtrar candidatos por banda |
| `minAge` / `maxAge` | `DiscoveryPreferences` | No | Filtrar en cliente |
| `selectedIntentions` | `DiscoveryPreferences` | No | Filtrar en cliente |
| `verifiedOnly` | `DiscoveryPreferences` | No | Query al servidor |
| `expandAgeIfEmpty` / `expandDistanceIfEmpty` | `DiscoveryPreferences` | No | Relajar filtros en cliente |
| `discoveryEnabled` | `DiscoveryPreferences` + `profiles.is_discovery_enabled` | Parcial | Cortar listado; RLS/Edge Functions |
| `hapticsEnabled` | `DiscoveryPreferences` | No | UI |
| `looking_for` | `profiles.looking_for` | Sí | Nada |

Hoy no hay ninguna preferencia de Descubrimiento persistida. Al reiniciar se vuelven a los defaults y el switch de pausa no cambia el flag del servidor.

### 11.2 Tabla propia aprobada (D-07)

```text
profile_discovery_preferences
├── user_id (PK, FK profiles)
├── min_age
├── max_age
├── distance_band              ← filtro privado; no se expone en perfiles
├── selected_intentions[]
├── verified_only
├── expand_age_if_empty
├── expand_distance_if_empty
├── discovery_enabled          ← escribe también profiles.is_discovery_enabled
└── updated_at
```

Reglas:

1. **Rectora:** la tabla es la fuente de verdad de las preferencias.
2. **Privada:** RLS solo permite al titular leer y escribir; la comunidad no accede.
3. **Escritor único:** una RPC/operación atómica actualiza la tabla y el espejo `profiles.is_discovery_enabled`. Ningún cliente escribe el flag por separado.
4. **Hidratación:** al iniciar sesión se leen las preferencias persistidas; no se arranca con defaults si ya existen.
5. **Sin duplicación:** no queda ningún otro control que escriba distancia, edad, intenciones o pausa.
6. **Vibración fuera:** `haptics_enabled` no pertenece a Descubrimiento; pasa a preferencias locales de la app en Ajustes.

### 11.3 Distancia como filtro (D-08)

**Decisión aprobada:** la distancia es un filtro de búsqueda, no un atributo público del perfil.

Consecuencias:

- `profiles.distance_band` deja de mostrarse en el perfil público, en el detalle de Descubrimiento y en la vista previa.
- `profile_discovery_preferences.distance_band` guarda la preferencia privada.
- **La aplicación del filtro depende de una fuente de distancia que hoy no existe.** El modelo actual solo tiene ciudad y una banda declarada por el usuario; no hay coordenadas ni distancia calculada entre personas.
- Mientras D-19 no defina esa fuente, el control de distancia **no se muestra** y el filtro **no se declara como operativo**. La preferencia puede migrarse para conservar el valor histórico.
- Cuando D-19 se cierre, el filtrado debe resolverse en servidor, no en cliente.

> **D-19 — Fuente de distancia.** Opciones a evaluar: coordenadas aproximadas con geohash/PostGIS, zona/barrio declarada, o ciudad. Sin esta definición no se puede prometer "cerca de mí".

### 11.4 Migración y preservación

1. **Inventario:** leer `profiles.distance_band` e `is_discovery_enabled` por usuario.
2. **Backfill:** crear la fila `profile_discovery_preferences` con la distancia y la pausa existentes; el resto con defaults provisionales.
3. **Preservación:** solo se preserva lo que hoy está persistido (distancia declarada y flag de descubrimiento). Los filtros en memoria **no son recuperables** porque nunca se guardaron; no se simula una migración inexistente.
4. **Corte:** el cliente deja de leer `OnboardingProfile.distanceBand` para filtrar y de escribir dos campos; pasa a leer la tabla única.
5. **Legado:** `profiles.distance_band` queda como dato legado de solo lectura durante la transición; no se expone públicamente.
6. **Rollback:** si falla la hidratación, se usan defaults provisionales y se avisa; no se crean controles duplicados.

### 11.5 Defaults — pendientes de D-17

Los valores actuales del código son:

| Campo | Valor actual |
|---|---|
| `minAge` | 24 |
| `maxAge` | 36 |
| `distanceBand` | 5 a 10 km |
| `selectedIntentions` | Relación seria + Conocer personas |
| `verifiedOnly` | `false` |
| `expandAgeIfEmpty` | `false` |
| `expandDistanceIfEmpty` | `false` |
| `discoveryEnabled` | `true` |

**No están aprobados como decisión de producto.** Se usan solo como valores provisionales de migración, definidos en un único lugar, hasta que D-17 se cierre. No deben presentarse como recomendación editorial ni como criterio de matching.

### 11.6 `looking_for`, edad e intenciones

- **`looking_for`:** persistido, pero no usado ni mostrado. No se muestra en PRF-05 hasta D-09.
- **Rango de edad:** hoy es local y se aplica en cliente después de traer hasta 40 perfiles. Debe persistirse; el lugar del filtrado se define en D-10.
- **Intenciones:** distinguir siempre "Lo que estoy buscando" (perfil, PRF-02) de "Intenciones que quiero ver" (filtro, PRF-05). No comparten almacenamiento ni copy.
- **Distancia:** ver D-08 y D-19.

---

## 12. Plan de trabajo aprobado por dirección

> Reorganización de pantallas y cambios de base de datos son trabajos relacionados, pero **no se mezclan en un mismo cambio ni en una misma revisión**. Cada fase tiene criterios de aceptación propios.

### Fase 1 — Decisiones de arquitectura y privacidad (completada documentalmente)
- D-05 a D-08 cerradas y registradas.
- Árbol de navegación aprobado.
- Pendiente: aprobación formal de este documento y cierre de D-09 a D-19 según prioridad.
- **Sin código.**

### Fase 2 — Consolidar Mi espacio (solo UI, sin DB) — **implementada**
- Implementar el árbol aprobado. **Hecho:** hub con cabecera, CTA única, cuatro filas numeradas y engranaje único.
- Eliminar duplicaciones: engranaje único, sin "Ver mi perfil", sin fila "Ajustes", sin versión duplicada. **Hecho.**
- Unificar Fotos dentro de Editar perfil. **Hecho.**
- Fusionar Privacidad + Seguridad y Datos de acceso + Seguridad. **Hecho:** una sola hoja "Privacidad y seguridad" y una sola "Cuenta y sesión".
- Separar edición de vista previa. **Hecho:** la vista previa es de solo lectura y ya no muestra banda de distancia, género ni afinidad.
- **No mostrar** controles que aún no persisten o no tienen enforcement: género, afinidad, distancia, notificaciones y `looking_for`. **Hecho:** se retiraron de la UI; los valores existentes se preservan en el modelo.
- **Criterio de aceptación:** no hay duplicados, no hay controles falsos ni guardados simulados, no cambia el esquema.

**Decisiones de implementación de la Fase 2:**

1. **Controles en memoria restantes** (pausa, edad, intenciones, verificados, expansión) se mantienen porque todavía tienen efecto dentro de la sesión, pero con un aviso visible de que se reinician al cerrar la app. No se presentan como preferencias permanentes.
2. **Distancia:** se retiró el control del sheet compartido por falta de fuente real (D-19). El valor almacenado no se borra.
3. **Vibración** pasó de Preferencias de Descubrimiento a Ajustes, con aviso de que se reinicia al cerrar la app.
4. **Editar perfil** muestra "Aplicar cambios" con aviso explícito de que la sincronización llega en la próxima fase; no simula un guardado persistente.
5. **Modo prueba** se oculta en builds release (`kReleaseMode`) además de la configuración de entorno.
6. **Estados de la cabecera:** solo se muestra completitud real. No se muestra "Pausado" porque `is_discovery_enabled` aún no está conectado (D-07).
7. **Identidad vacía:** se eliminó el perfil ficticio "Valentina, 29 / Palermo, CABA"; se muestra un estado vacío editorial.

### Fase 3 — Persistencia real (cliente + backend)
- Guardado explícito de perfil con estados guardando/éxito/error (D-11).
- Preferencias de Descubrimiento en la tabla única (D-07).
- Sincronización de pausa con `profiles.is_discovery_enabled`.
- Consentimiento y visibilidad de afinidad como dos controles persistentes (D-06).
- Persistencia de términos si se aprueba D-16.
- **Criterio de aceptación:** los cambios sobreviven a reinicio y re-login; no hay dos fuentes para el mismo dato.

### Fase 4 — Seguridad y validación
- Implementar D-05 en servidor: superficie pública, permisos y pruebas entre usuarios.
- Extender el trigger de afinidad para `is_visible`.
- Migraciones y RLS.
- Pruebas de que A no puede leer `birth_date`, `looking_for` ni género oculto de B.
- Pruebas de afinidad: sin consentimiento o sin visibilidad, no se accede.
- `flutter analyze`, `flutter test` y validación en dispositivos.
- **Criterio de aceptación:** pruebas de permisos pasan; no hay datos privados expuestos.

---

## 13. Dependencias y riesgos

| # | Dependencia | Bloquea |
|---|---|---|
| 1 | Aprobación formal de este documento | Fase 2 |
| 2 | D-19: fuente de distancia | Control y filtro de distancia |
| 3 | D-05: superficie pública en servidor | Mostrar switch de género; alinear preview |
| 4 | D-07: tabla y RPC de preferencias | PRF-05, pausa, edad, intenciones |
| 5 | D-11: guardado de perfil | "Guardar cambios" |
| 6 | D-06: doble control de afinidad | PRV-01 |
| 7 | D-09: `looking_for` | Fila "A quién quiero conocer" |
| 8 | D-12: notificaciones | SET-01 |
| 9 | D-16: términos | Compuerta legal |
| 10 | D-18: exclusión por build | SET-01 |
| 11 | Coordinación con Descubrimiento | Quitar banda de distancia del detalle |
| 12 | Coordinación con Edge Functions | Dejar de leer `profiles` completo |

### Riesgos conocidos

- **Privacidad:** la RLS por fila expone columnas que la UI no muestra. No declarar privacidad efectiva sin D-05.
- **Distancia:** sin fuente real, el filtro no puede funcionar; mostrar el control sería engañoso.
- **Persistencia:** editar perfil hoy no guarda; publicar la UI sin D-11 pierde cambios.
- **Estado:** marcar "Pausado" sin escribir el flag del servidor da falsa sensación de control.
- **Consentimiento:** un solo switch para consentir y mostrar impide separar revocación de ocultamiento.
- **Migración:** las preferencias en memoria no son recuperables; no prometer preservación de datos que nunca se guardaron.
- **Visual:** una lista de switches genérica rompe la dirección editorial y aumenta la densidad.

---

## 14. Identidad visual

Mi espacio debe sentirse personal y editorial, no un panel de administración.

- **Cabecera:** titular serif de gran tamaño, retrato protagonista con marco editorial, metadatos en monoespaciada discreta.
- **Secciones:** numeración `01–04`, etiquetas en mayúsculas pequeñas, reglas finas; evitar tarjetas blancas repetidas y chips de icono por fila.
- **Filas:** una sola jerarquía tipográfica, altura generosa, chevron discreto; el color se reserva para estado y acción principal.
- **Ajustes:** lista agrupada por tema, no una grilla de switches; acciones destructivas separadas y con confirmación.
- **Vista previa:** fotografía y relato primero; sin metadatos administrativos.
- **Prohibido:** banderas, corazones, porcentajes de compatibilidad, dashboard genérico, menús anidados innecesarios.
- **Tokens:** usar `AppColors`, `AppSpacing`, `AppTypography`, `Theme.of(context)`; no introducir paletas paralelas ni dependencias visuales.
- **Accesibilidad:** contraste AA, toque ≥ 48 dp, `TextScaler` 200 %, semántica en retratos, estados y switches, y respeto a movimiento reducido.

---

## 15. Criterios de aceptación

### Fase 2 — UI
1. No existe ninguna función alcanzable por dos entradas.
2. Ajustes se abre solo con el engranaje; no hay fila "Ajustes".
3. "Ver cómo me ven" es la única entrada a la vista previa; "Ver mi perfil" no existe.
4. Editar y previsualizar son pantallas separadas; la vista previa es de solo lectura.
5. La vista previa no muestra fecha de nacimiento, correo, teléfono, `looking_for`, preferencias, consentimientos, moderación, bloqueos ni banda de distancia.
6. No se muestran controles de género, afinidad, distancia, notificaciones ni `looking_for` mientras no persistan o no tengan enforcement.
7. Tampoco se muestran como operativos los controles que hoy solo viven en memoria: pausa, rango de edad, filtro de intenciones, solo verificados y ampliación de búsqueda.
8. La cabecera muestra completitud y disponibilidad por separado.
9. El copy del hub coincide con §3.1; `PRF-01` y `PRF-03` no existen como pantallas.
10. La versión aparece una sola vez.
11. No hay cambios de esquema ni de RLS en esta fase.
12. Revisión visual y accesibilidad contra la dirección Editorial Experimental.

### Fase 3 — Persistencia
13. Editar perfil guarda explícitamente y muestra guardando/éxito/error.
14. Las preferencias de Descubrimiento sobreviven a reinicio y re-login.
15. La pausa se refleja en `is_discovery_enabled` y en la UI.
16. Consentimiento y visibilidad de afinidad son dos controles persistentes.
17. No hay dos controles escribiendo el mismo dato.
18. Los defaults están en un solo lugar y marcados como provisionales hasta D-17.

### Fase 4 — Seguridad
19. La comunidad no puede leer `birth_date`, `looking_for` ni género oculto.
20. La afinidad solo se accede con consentimiento + visibilidad.
21. Revocar consentimiento borra la etiqueta y oculta la afinidad.
22. Pruebas entre dos usuarios verifican aislamiento y bloqueos.
23. `flutter analyze` y `flutter test` pasan.
24. Validación en dispositivos y revisión de RLS en Supabase.

---

## 16. Decisiones

### 16.1 Cerradas

| ID | Decisión definitiva |
|---|---|
| D-01 | Ajustes se abre solo con el engranaje. |
| D-02 | Se elimina "Ver mi perfil"; queda "Ver cómo me ven". |
| D-03 | Fotos dentro de Editar perfil. |
| D-04 | Privacidad y Seguridad fusionadas. |
| D-05 | Visibilidad de género en servidor; nunca solo en Flutter. La comunidad no lee la fila base `profiles`. |
| D-06 | Consentimiento y visibilidad de afinidad son dos controles independientes y persistentes; revocar borra la etiqueta. |
| D-07 | Preferencias de Descubrimiento en tabla propia, privada, con escritor único y espejo de pausa. |
| D-08 | Distancia como filtro privado de búsqueda; no es atributo público del perfil. |

### 16.2 Pendientes

| ID | Decisión | Recomendación | Impacto |
|---|---|---|---|
| **D-09** | ¿Qué se hace con `looking_for`? | No mostrarlo como filtro hasta definir Q-11. | PRF-05, Descubrimiento |
| **D-10** | ¿Filtros de edad/intenciones en cliente o servidor? | Servidor, después de persistir. | Rendimiento, SQL |
| **D-11** | ¿Guardado explícito o autosave en Editar perfil? | Guardado explícito con estados. | PRF-02 |
| **D-12** | ¿Notificaciones persistentes? | Ocultar hasta implementar persistencia y permisos. | SET-01 |
| **D-13** | ¿Lista de bloqueados? | Fase futura; no mostrar fila vacía. | PRV-01 |
| **D-14** | ¿Cambio de correo/contraseña y sesiones? | Fase futura; no mostrar. | ACC-06 |
| **D-15** | ¿Modelo de restricción/suspensión? | Definir antes de mostrar estados. | Estados, backend |
| **D-16** | ¿Persistir aceptación de términos? | Sí, con versión y fecha. | Legal, SQL |
| **D-17** | ¿Defaults y criterio de completitud? | **No aprobar 24–36 / 5–10 km todavía**; revisar producto. | Producto, migración |
| **D-18** | ¿Exclusión de Modo prueba? | Build flag, no solo runtime. | Build, SET-01 |
| **D-19** | ¿Fuente de distancia para el filtro? | Definir coordenadas aproximadas, zona o ciudad; sin fuente, no mostrar el control. | D-08, Descubrimiento |

---

## 17. Impacto documental y registro

Al aprobarse este documento, actualizar:

- `docs/UX_ONBOARDING_PROFILE.md` §5.2, §5.4, §6 y wireframe 7.10; retirar `PRF-01` y `PRF-03` del catálogo de pantallas y marcar `PRF-05` como pendiente de persistencia.
- `docs/PLAY_STORE_CHECKLIST.md` (rutas de eliminación y legales).
- `lib/features/safety/presentation/widgets/legal_document_sheet.dart` (referencias "Mi espacio → …").
- `test/features/profile/profile_page_test.dart` y tests de preferencias.
- `supabase/README.md` (pendientes de género, `looking_for`, preferencias y RLS).

**Registro de decisiones cerradas:** D-01 a D-08 quedan como referencia vinculante para la Fase 2 y la Fase 4. Cualquier cambio posterior debe registrarse aquí con su motivo, no reemplazarse en silencio.

| Fecha | Cambio | Autor |
|---|---|---|
| 2026-12-02 | Propuesta inicial de árbol de Mi espacio. | Agente |
| 2026-12-02 | Revisión: separación edición/vista previa, controles sensibles, estados, clasificación de ajustes, fuente única y migración. | Agente |
| 2026-12-02 | Dirección de producto aprueba el árbol y cierra D-01 a D-08; se documentan decisiones definitivas y se reordena el plan de trabajo. | Agente |
| 2026-12-02 | Se agrega el copy aprobado del hub, la retirada de PRF-01/PRF-03, anotaciones de fase en el árbol y criterios de aceptación sobre controles en memoria. | Agente |
| 2026-12-02 | Fase 2 (solo UI) implementada: hub editorial, hojas consolidadas, controles sin enforcement retirados y avisos de sesión. Sin commit. | Agente |

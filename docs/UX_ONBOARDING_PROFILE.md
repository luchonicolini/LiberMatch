# UX de registro, onboarding y perfil

> **Estado del documento:** borrador para revisión del Project Lead. No aprueba decisiones de producto.
> **Alcance:** registro, creación de cuenta, onboarding inicial, creación y edición de perfil, y arquitectura de información de Mi espacio.
> **Fuera de alcance:** implementación Flutter, pantalla de Descubrimiento, lógica de matches, mensajería, moderación y verificación de identidad (solo se documentan sus puntos de contacto).
> **Rama prevista:** `docs/ux-onboarding-profile` (no creada: el directorio entregado no contiene repositorio Git; ver informe de entrega).

---

## 0. Cómo leer este documento

Cada decisión lleva una etiqueta:

| Etiqueta | Significado | Qué implica para desarrollo |
|---|---|---|
| **[A]** | **Aprobado.** Ya está documentado como decisión vigente en el repositorio. | Se puede implementar respetando la fuente citada. |
| **[P]** | **Propuesta.** Recomendación de este documento. | Requiere aprobación del Project Lead antes de implementarse. |
| **[?]** | **Abierto.** No existe decisión de producto. | **No implementar.** Debe resolverse y registrarse primero. |

Reglas aplicadas:

- No se introduce ninguna funcionalidad que no esté mencionada en `README.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md`, `docs/SECURITY.md`, `docs/DESIGN_SYSTEM.md` o `ROADMAP.md`.
- Cuando el repositorio no define un comportamiento, se propone una alternativa **marcada como propuesta** y se registra la pregunta abierta correspondiente.
- Los wireframes son de baja fidelidad: muestran jerarquía, navegación y contenido, no estilo final.
- Este documento no modifica código ni rutas existentes.

### 0.1 Trazabilidad de las decisiones existentes

| Decisión vigente | Fuente | Estado real |
|---|---|---|
| Cuatro destinos: Descubrir, Conexiones, Mensajes, Mi espacio | `README.md` §Navegación principal propuesta; `docs/ARCHITECTURE.md` §5 | Aprobado como **dirección conceptual**; mapa detallado pendiente. |
| Crear cuenta y completar perfil forman parte de la experiencia principal | `docs/PRODUCT.md` §Experiencia principal | Aprobado. |
| Intenciones: relación seria, algo casual, amistad, conocer personas, todavía no lo sé | `docs/PRODUCT.md` §Tipos de conexión | Lista inicial aprobada; **taxonomía y reglas a validar**. Se contempla más de una intención. |
| Prohibido mostrar porcentajes o puntuaciones de compatibilidad ideológica | `docs/PRODUCT.md` §No objetivos iniciales | Aprobado. Condiciona el diseño de afinidad. |
| Chat privado solo después de match mutuo | `docs/PRODUCT.md` §No objetivos iniciales | Aprobado. |
| Minimización de datos, finalidad, consentimiento, acceso/rectificación/eliminación/revocación | `docs/SECURITY.md` §Minimización y consentimiento | Aprobado como principio. |
| Opiniones políticas y datos sensibles requieren minimización, consentimiento explícito cuando corresponda, acceso restringido y revocación | `docs/ARCHITECTURE.md` §6; `docs/SECURITY.md` | Aprobado como principio; alcance y base legal **abiertos**. |
| La verificación telefónica confirma control de un número, no identidad civil | `docs/PRODUCT.md` §Confianza; `docs/SECURITY.md` §Cuenta y autenticación | Aprobado. No debe comunicarse como verificación de identidad. |
| Dirección visual Editorial experimental, intensidad equilibrada; onboarding cálido y conciso | `docs/DESIGN_SYSTEM.md` | Aprobado como dirección; tokens y componentes no definitivos. |
| Founder Gold: distintivo opcional, desactivado por defecto, no es verificación, no prioriza descubrimiento | `README.md` §Founder Gold | Aprobado como concepto; operación pendiente. |
| Revocar consentimiento elimina datos de afinidad/orientación y desactiva su visibilidad | `README.md` §Avances recientes | Documentado como control definido, **no reflejado en `PRODUCT.md`**. Requiere consolidación. |
| Criterios de mayoría de edad y onboarding completo para descubrir | `README.md` §Avances recientes | Documentado en README; `PRODUCT.md` deja la edad mínima como pregunta abierta. **Conflicto a resolver.** |
| Ubicación obligatoria | `README.md` §Avances recientes | Declarada explícitamente como **decisión revisable**. |
| Mostrar bandas de distancia en lugar de distancias exactas | `README.md` §Avances recientes | Formulada como propuesta, no como decisión cerrada. |

### 0.2 Inconsistencias detectadas y estado

1. **[Consolidado en `docs/PRODUCT.md`]** Las definiciones de producto sobre afinidad/orientación, mayoría de edad (18+), criterios de descubrimiento, bandas de distancia y ubicación que antes figuraban solo en `README.md` quedaron consolidadas en `docs/PRODUCT.md` como fuente única de verdad.
2. **[Consolidado en `docs/PRODUCT.md`]** `docs/PRODUCT.md` pasó la edad mínima a decisión cerrada (18+), manteniendo abiertas únicamente las definiciones operativas (proveedor/método de verificación, obligatoriedad final de ubicación y campos definitivos del perfil).
3. **[Aclarado en `README.md`]** No existen migraciones SQL en este repositorio todavía; las referencias previas fueron corregidas para evitar asumir artefactos inexistentes.
4. **[Pendiente de definición]** La carpeta de feature se llama `profile`, la ruta es `/profile` y la etiqueta de producto es "Mi espacio". Es una diferencia de nomenclatura a resolver cuando UX cierre el mapa de navegación.

---

## 1. Principios de diseño para este alcance

1. **Una decisión por pantalla.** El onboarding pide un dato o una decisión por paso, con progreso visible. [P]
2. **Pedir solo lo que se usa.** Cada campo debe tener finalidad declarada y un lugar donde se muestre o se use. Si no, no se pide. [A] (minimización) + [P] (aplicación).
3. **Lo sensible va al final y es opcional.** La afinidad política se pide después de que la persona entendió el producto, con consentimiento separado y posibilidad de omitir. [P]
4. **Nada de dark patterns.** Sin casillas premarcadas, sin "omitir" engañoso, sin culpa por no compartir datos sensibles. [P]
5. **Progreso recuperable.** Cerrar la app no debe perder el avance. [P]
6. **Editorial, no decorativo.** Titulares serif expresivos, numeración monoespaciada, reglas finas, fotografía protagonista; sin corazones, banderas ni estética partidaria. [A] (`DESIGN_SYSTEM.md`) + [P] (aplicación a pantallas).
7. **Lenguaje directo y cálido.** Explicar *por qué* se pide cada dato sensible en una línea, sin tecnicismos legales. [P]
8. **Accesible desde el wireframe.** Contraste, tamaño de toque, escalado de texto y lectores de pantalla se consideran en la estructura, no al final. [A] (`QUALITY.md` §Revisión visual) + [P].

---

## 2. Flujos de usuario

### 2.1 Mapa general

```text
                         ┌──────────────────────────────┐
   Primer inicio ───────► │ ACC-01  Bienvenida           │
   (sin sesión)          └──────────────┬───────────────┘
                                        │
                 ┌──────────────────────┼───────────────────────┐
                 │ Crear cuenta         │ Ya tengo cuenta       │
                 ▼                      ▼                       │
        ┌─────────────────┐    ┌─────────────────┐              │
        │ ACC-02 Crear    │    │ ACC-04 Ingresar │◄─────────────┘
        └────────┬────────┘    └────────┬────────┘
                 │                      │
                 ▼                      │ sesión válida
        ┌─────────────────┐             │
        │ ACC-03 Verificar│             │
        └────────┬────────┘             │
                 │ verificado           │
                 ▼                      ▼
        ┌──────────────────────────────────────────┐
        │ ¿Onboarding completo?                    │
        └───────┬───────────────────────┬──────────┘
                │ no                    │ sí
                ▼                       ▼
     ┌─────────────────────┐     ┌──────────────────┐
     │ ONB-00 … ONB-10     │     │ Shell principal  │
     │ (wizard reanudable) │     │ /discovery       │
     └──────────┬──────────┘     └────────┬─────────┘
                │ completo                │
                └────────────►            │
                                          ▼
                                 ┌──────────────────┐
                                 │ MSP-01 Mi espacio│
                                 └────────┬─────────┘
                                          │
              ┌───────────────────────────┼──────────────────────────┐
              ▼                           ▼                          ▼
        ┌───────────┐              ┌────────────┐             ┌────────────┐
        │ PRF-01/02 │              │ PRV-01/02  │             │ ACC-06/07  │
        │ Mi perfil │              │ Privacidad │             │ Cuenta     │
        └───────────┘              └────────────┘             └────────────┘
```

### 2.2 Puntos de entrada

| Entrada | Situación | Destino propuesto | Estado |
|---|---|---|---|
| Apertura en frío sin sesión | Primera vez o sesión cerrada | ACC-01 Bienvenida | [P] |
| Apertura en frío con sesión y onboarding incompleto | Abandonó el wizard | ONB en el último paso guardado, con aviso de retoma | [P] |
| Apertura en frío con sesión y onboarding completo | Uso normal | Shell, pestaña Descubrir | [A] (Descubrir es el foco) |
| Deep link a contenido protegido sin sesión | Enlace externo | ACC-04 Ingresar → destino original | [P] (deep links aún no definidos, `ARCHITECTURE.md` §5) |
| Deep link de verificación de correo | Enlace del email | ACC-03 con estado "verificado" → onboarding | [P] |
| Enlace "Editar perfil" desde Descubrimiento (perfil incompleto) | Aviso contextual | PRF-02 Editar perfil | [P], depende de coordinación con el equipo de Descubrimiento |
| Cierre de sesión | Acción explícita | ACC-01 Bienvenida | [P] |
| Sesión expirada durante una edición | Token vencido | Reautenticación y retorno al mismo punto con datos conservados | [P] |

> **Nota de coordinación:** Descubrimiento se desarrolla por separado. Este documento no propone cambios en su código. Cualquier CTA desde Descubrimiento hacia perfil debe acordarse como contrato de navegación.

### 2.3 Flujo A — Registro y creación de cuenta

**Objetivo:** crear una cuenta válida con el mínimo de fricción y sin afirmar identidad verificada.

**Pasos propuestos:**

1. **ACC-01 Bienvenida** — propuesta de valor, dos acciones (crear cuenta / ingresar), enlaces legales.
2. **ACC-02 Crear cuenta** — método de acceso, credenciales, aceptación explícita de Términos y Política de privacidad.
3. **ACC-03 Verificar cuenta** — código o enlace según el método elegido; reenvío con espera; cambio de correo/teléfono.
4. **Transición a onboarding** — mensaje breve que explica qué sigue y cuánto tarda.

**Información requerida (propuesta):**

| Dato | Motivo | Estado |
|---|---|---|
| Correo electrónico **o** teléfono | Identificador de cuenta y recuperación | [?] Q-01: el método no está definido |
| Contraseña (si es correo) | Acceso | [?] Q-01; política de longitud a definir |
| Aceptación de Términos y Política de privacidad | Requisito legal y de transparencia | [P] obligatorio, casilla vacía por defecto |

**Información opcional:** ninguna en este paso. [P]

**Validación y errores:**

| Caso | Comportamiento | Estado |
|---|---|---|
| Correo con formato inválido | Error en línea al salir del campo; no bloquea el resto del formulario | [P] |
| Contraseña débil | Regla visible antes de escribir y error en línea | [P]; política concreta [?] Q-01 |
| Correo ya registrado | Mensaje que ofrece ingresar o recuperar acceso | [P]; trade-off con enumeración de cuentas, ver Q-23 |
| Sin conexión | Error de red con reintento; no borrar lo escrito | [P] |
| Términos no aceptados | CTA deshabilitada + texto que indica qué falta | [P] |
| Proveedor no disponible | Error genérico, opción de reintentar, sin culpar al usuario | [P] |

**Salida:** cuenta creada pero **no verificada** hasta completar ACC-03. No se muestra "verificado" en el perfil por controlar un correo o teléfono. [A]

**Recuperación:** si el usuario abandona antes de verificar, al volver a abrir la app se retoma ACC-03 con opción de reenviar o cambiar el dato. [P]

### 2.4 Flujo B — Onboarding inicial

**Objetivo:** que la persona complete el conjunto mínimo de datos para poder descubrir y ser descubierta, entendiendo qué se muestra y qué no.

**Secuencia propuesta:**

| # | Pantalla | Pregunta | Obligatorio | Se puede omitir |
|---|---|---|---|---|
| 0 | ONB-00 | Qué vamos a pedir y para qué | — | Sí, vuelve a la compuerta |
| 1 | ONB-01 | Fecha de nacimiento (edad) | Sí (gate de edad) | No |
| 2 | ONB-02 | Nombre para mostrar y género | Nombre sí; género [?] | Nombre no |
| 3 | ONB-03 | Intenciones de conexión | Sí, al menos una [P] | No |
| 4 | ONB-04 | Preferencias: a quién querés conocer, rango de edad | [?] Q-11 | [?] |
| 5 | ONB-05 | Fotos | Sí, al menos una [P] | No [P] |
| 6 | ONB-06 | Presentación personal | No [P] | Sí |
| 7 | ONB-07 | Intereses | No [P] | Sí |
| 8 | ONB-08 | Zona / ubicación | Sí según README (revisable) | No, salvo decisión de producto |
| 9 | ONB-09 | Afinidad política (dato sensible) | **No** | Sí, con consentimiento separado |
| 10 | ONB-10 | Revisión "Así te van a ver" | — | No |
| 11 | ONB-11 | Verificación telefónica | [?] Q-12 | [?] |

**Justificación del orden [P]:**

- La edad va primero por la compuerta de elegibilidad.
- Nombre e intenciones antes de fotos: la persona invierte poco antes de exponerse.
- Fotos antes de texto: en una app de personas, la foto es el dato principal de descubrimiento.
- La ubicación va después de que la persona ya invirtió esfuerzo, pero antes de la revisión final.
- La afinidad va al final, separada del resto, para que el consentimiento sea informado y no una condición implícita para terminar.
- La verificación telefónica no bloquea el onboarding salvo decisión contraria. [A] (no equivale a identidad) + [?] Q-12.

**Información requerida vs. opcional:** ver §3. La lista definitiva de campos obligatorios es una **pregunta abierta** (`PRODUCT.md` §Preguntas abiertas).

**Validación y errores relevantes:**

- **Edad menor a la mínima:** pantalla de bloqueo, explicación, sin crear perfil público; política de eliminación de la cuenta recién creada [?] Q-02.
- **Fecha futura o imposible:** error en línea, sin avanzar.
- **Sin intención seleccionada:** CTA deshabilitada con texto "Elegí al menos una opción".
- **Sin foto:** CTA deshabilitada; explicar por qué se pide una foto y qué se muestra.
- **Permiso de ubicación denegado:** explicar el uso, ofrecer selección manual de zona, no bloquear con un callejón sin salida. [P] (ver Q-09).
- **Error de subida de foto:** reintento por foto, sin perder el resto del formulario.
- **Pérdida de conexión:** guardar borrador local y reintentar; avisar que el avance está guardado. [P]
- **Sesión expirada:** reautenticar y volver al mismo paso. [P]

**Completitud y recuperación [P]:**

- El avance se guarda por paso (servidor como fuente de verdad; caché local para uso sin conexión).
- Al reabrir, se muestra "Seguimos donde dejaste" y el número de paso.
- Se puede volver atrás sin perder datos ya confirmados.
- Los pasos opcionales muestran "Omitir por ahora" de forma visible y honesta.
- Salir del wizard no elimina la cuenta; deja el perfil en estado **incompleto**.
- Con perfil incompleto, Descubrimiento permanece bloqueado (README: onboarding completo requerido) y se ofrece "Completar perfil". El acceso a Mi espacio y al cierre de sesión debe seguir disponible. [P]

**Definición de "onboarding completo" [P]:** edad válida + nombre + al menos una foto + al menos una intención + zona + Términos/privacidad aceptados. Sujeto a aprobación; es la compuerta que habilitará Descubrimiento.

### 2.5 Flujo C — Edición de perfil

**Puntos de entrada:** MSP-01 → "Editar perfil"; PRF-01 → "Editar"; aviso de perfil incompleto; deep link interno (a definir). [P]

**Modelo propuesto:** edición por secciones, no un wizard repetido.

1. **PRF-02 Índice de edición** — lista de secciones con estado ("Completo", "Faltan fotos"), sin porcentajes ni gamificación.
2. **Edición de una sección** — formulario corto, guardado explícito por sección.
3. **Guardado** — confirmación breve; los cambios se reflejan en el perfil propio de inmediato y en Descubrimiento según la propagación del servidor (a definir).
4. **Salida con cambios sin guardar** — diálogo "Descartar cambios / Seguir editando". [P]

**Reglas específicas [P]:**

- **Fotos:** agregar, reordenar, elegir principal y eliminar; una foto no se borra hasta confirmar; la principal no puede quedar vacía si hay otras.
- **Fecha de nacimiento:** no editable libremente después de completar el onboarding, porque altera la elegibilidad; el cambio requiere un flujo de soporte. [?] Q-02.
- **Zona:** se puede actualizar, con límites de frecuencia por seguridad (README menciona límites de frecuencia pendientes). [?] Q-09.
- **Afinidad:** si el consentimiento fue revocado, editarla exige volver a otorgarlo; nunca se reactiva por defecto.
- **Nombre:** cambio permitido, con las mismas reglas de moderación que el alta. [?] Q-04/Q-06.

**Validación:** las mismas reglas que el onboarding, más conflicto de versión (edición simultánea en dos dispositivos) → recargar y avisar antes de sobrescribir. [P]

### 2.6 Flujo D — Privacidad y consentimiento

1. **PRV-01 Privacidad y visibilidad** — resumen de qué es visible, qué es privado y qué es sensible.
2. **PRV-02 Afinidad** — estado del consentimiento, qué se guarda, quién lo ve, cómo revocarlo.
3. **Revocación** — confirmación explícita e irreversible: se elimina el dato y se desactiva su visibilidad (README). [A]
4. **Resultado** — confirmación y estado "No comparto"; el resto del perfil no se modifica. [P]

**Regla:** revocar no debe castigar al usuario (por ejemplo, ocultar su perfil o reducir su acceso) salvo que Producto defina lo contrario. [?] Q-10.

### 2.7 Flujo E — Cuenta y sesión

| Acción | Pantalla | Notas |
|---|---|---|
| Cambiar correo o teléfono | ACC-06 | Requiere verificación del dato nuevo; controles contra suplantación (`SECURITY.md`). |
| Cambiar contraseña | ACC-07 | Pedir contraseña actual; cerrar otras sesiones es una opción a definir [?] Q-16. |
| Ver sesiones activas | ACC-07 | Mencionado como necesidad de seguridad, no especificado. [?] |
| Cerrar sesión | ACC-06 / MSP-01 | Confirmación simple; vuelve a ACC-01. |
| Eliminar cuenta | ACC-06 | Requisito de tiendas y de `SECURITY.md` (eliminación). Retención y confirmación [?] Q-14. |
| Recuperar acceso | ACC-05 | Por correo o teléfono según Q-01; no revelar si la cuenta existe. |

---

## 3. Estructura del perfil

### 3.1 Secciones propuestas

| Sección | Contenido | Estado de la sección |
|---|---|---|
| Identidad básica | Nombre para mostrar, fecha de nacimiento, género, pronombres | Parcialmente abierta |
| Fotografías | Foto principal, fotos adicionales, orden | Abierta (límites) |
| Presentación | Texto libre | Propuesta |
| Intereses | Etiquetas o selección múltiple | Abierta (taxonomía) |
| Ubicación | Zona / ciudad, bandas de distancia | Abierta (granularidad) |
| Preferencias de conexión | Intenciones, a quién quiere conocer, rango de edad, distancia | Parcialmente abierta |
| Afinidad | Afinidad política general | Sensible, abierta |
| Confianza | Verificación telefónica, verificación de identidad, Founder Gold | Abierta / pendiente |
| Cuenta (no pública) | Correo, teléfono, consentimientos, seguridad | Fuera del perfil público |

### 3.2 Definición de campos

Leyenda de obligatoriedad: **Req.** = requerido para completar onboarding; **Opc.** = opcional; **?** = sin decisión.

| Campo | Tipo | Obligatorio | Visible para otras personas | Finalidad | Estado / nota |
|---|---|---|---|---|---|
| Nombre para mostrar | Texto corto | **Req. [P]** | Sí | Identificar a la persona en Descubrimiento y chat | [?] ¿Nombre real, nombre elegido o ambos? Límite de longitud sin definir. |
| Fecha de nacimiento | Fecha | **Req. [P]** | **No**; se muestra edad o rango | Compuerta de edad y filtros | [?] Q-02: edad mínima, qué se muestra exactamente. |
| Género | Selección | **?** | **?** | Representación y filtros de descubrimiento | [?] Q-03: taxonomía, obligatoriedad y visibilidad. No inventar categorías. |
| Pronombres | Selección / texto | **Opc. [P]** | Sí, si se completa | Representación | [P] Campo no documentado; se propone solo si Producto lo aprueba. |
| Foto principal | Imagen | **Req. [P]** | Sí | Dato principal de descubrimiento | [?] Q-06: mínimo, máximo, moderación, requisitos técnicos. |
| Fotos adicionales | Imágenes | **Opc. [P]** | Sí | Contexto y confianza | [?] Q-06: cantidad máxima y orden. |
| Selfie de verificación | Imagen | **?** | **Nunca** | Verificación de identidad | [?] Q-13: proveedor, retención, revisión humana, apelación. No mostrar como foto de perfil. |
| Presentación | Texto libre | **Opc. [P]** | Sí | Dar contexto y personalidad | [?] Límite de caracteres y moderación. |
| Intereses | Selección múltiple | **Opc. [P]** | Sí | Punto de conversación | [?] Q-08: taxonomía, cantidad mínima/máxima. |
| Zona / ciudad | Selección | **Req. [P]**, revisable | Sí, aproximada | Cercanía y filtros | [?] Q-09: granularidad, permiso, obligatoriedad, bandas. |
| Ubicación exacta | Coordenadas | **No** | **Nunca** | Cálculo interno de distancia | [P] No mostrar ni almacenar más de lo necesario. |
| Intenciones | Selección múltiple | **Req. [P]** (≥1) | **?** | Explicar qué busca | [A] lista; [?] Q-04 visibilidad y reglas. |
| A quién quiere conocer | Selección múltiple | **?** | **No** | Filtros de descubrimiento | [?] Q-11: taxonomía y opción "todas las personas". |
| Rango de edad preferido | Rango | **?** | **No** | Filtros | [?] Q-11: límites y valores por defecto. |
| Distancia preferida | Rango / bandas | **?** | **No** | Filtros | [?] Q-09/Q-11; bandas no aprobadas. |
| Afinidad política | Selección | **Opc. con consentimiento** | **No por defecto** | Contexto de comunidad, no puntuación | [?] Q-10: definición, opciones, finalidad, base legal, visibilidad. |
| Founder Gold | Insignia | **Opc.**, desactivada por defecto | Solo si se activa | Reconocimiento de comunidad fundadora | [A] concepto; [?] ubicación exacta en el perfil. |
| Correo electrónico | Dato de cuenta | **Req. si Q-01 = correo** | **No** | Acceso, recuperación, avisos | [?] Q-01. |
| Teléfono | Dato de cuenta | **?** | **No** | Acceso, verificación, seguridad | [?] Q-01/Q-12. |
| Consentimientos | Registro | **Req.** | **No** | Cumplimiento y trazabilidad | [P] guardar versión, fecha y alcance; no usar como dato de perfil. |

### 3.3 Campos deliberadamente no propuestos

No se proponen altura, profesión, educación, religión, ingresos, orientación sexual, signo zodiacal, mascotas ni otros campos que no estén documentados. Cada campo adicional aumenta la superficie de datos personales y requiere justificación de producto y revisión de privacidad.

> Si "orientación" en `README.md` se refiere a orientación sexual y no a orientación política, es un dato sensible adicional y debe definirse explícitamente antes de diseñar cualquier pantalla. **Q-10.**

### 3.4 Principios de composición del perfil

- La foto y el nombre dominan; los metadatos acompañan. [A] (`DESIGN_SYSTEM.md` §Personas primero).
- La edad se muestra como número o rango, nunca la fecha de nacimiento. [P]
- La zona se muestra como ciudad/barrio amplio, nunca coordenadas. [P]
- La afinidad, si se comparte, se presenta como texto, sin porcentajes, barras ni "compatibilidad". [A] (no objetivos) + [P].
- El perfil no muestra correo, teléfono, preferencias ni estado de verificación detallado. [P]

---

## 4. Privacidad y consentimiento

### 4.1 Clasificación de datos

Definiciones operativas:

- **Público dentro de la app:** visible para personas que pueden ver el perfil (no implica indexación web ni acceso abierto a Internet).
- **Privado:** visible solo para la persona titular y, cuando la operación lo requiera, para el servidor.
- **Sensible:** categoría de protección reforzada; requiere finalidad definida, consentimiento explícito, acceso restringido y revocación.

| Dato | Clasificación | Quién lo ve | Control del usuario |
|---|---|---|---|
| Nombre para mostrar | Público en la app | Personas que ven el perfil | Editable |
| Edad / rango de edad | Público en la app | Personas que ven el perfil | Derivado; no editable libremente |
| Fecha de nacimiento | Privado | Titular y servidor | No visible públicamente |
| Fotos | Público en la app | Personas que ven el perfil | Agregar, ordenar, eliminar |
| Presentación e intereses | Público en la app | Personas que ven el perfil | Editable, opcional |
| Zona / ciudad | Público aproximado | Personas que ven el perfil | Editable con límites |
| Ubicación exacta | Privado / interno | Servidor | No expuesta; finalidad: distancia |
| Intenciones | **?** | **?** | Editable |
| Preferencias de descubrimiento | Privado | Titular y servidor | Editable |
| Afinidad política | **Sensible** | Nadie por defecto; visibilidad a definir | Consentimiento explícito + revocación |
| Correo y teléfono | Privado | Titular y servidor | Editable con verificación |
| Selfie de verificación | Sensible / privado | Servicio de verificación y revisión autorizada | Retención y eliminación a definir |
| Consentimientos | Privado / auditoría | Titular y servidor | Consulta y revocación cuando aplique |
| Founder Gold | Público si se activa | Personas que ven el perfil | Activar/desactivar, por defecto apagado |

### 4.2 Afinidad política: tratamiento específico

La afinidad es el dato de mayor riesgo del producto. El diseño propuesto:

1. **Finalidad explícita.** Se usa como contexto de comunidad; **no** genera puntuaciones, porcentajes ni ranking. [A]
2. **Consentimiento separado.** No se incluye en la aceptación general de Términos. Casilla vacía, texto claro, sin premarcar. [P]
3. **Opcional de verdad.** Omitir no bloquea el onboarding ni reduce funciones, salvo decisión expresa de Producto. [?] Q-10.
4. **Visible solo si la persona lo decide.** Valor por defecto: no compartido. [P]
5. **Minimización.** Una opción general, no historial, no texto libre, no inferencias. [P]
6. **Revocación real.** Al revocar se elimina el dato y se desactiva su visibilidad (README). [A] Confirmación previa e irreversible. [P]
7. **Acceso restringido.** RLS y mínimo privilegio; el cliente no decide visibilidad ni autorización. [A] (`ARCHITECTURE.md` §6).
8. **Sin analítica secundaria.** No usar la afinidad para entrenamiento, perfilado publicitario ni métricas de segmentación. [A] (`SECURITY.md` §Minimización).

**Copy propuesto para el consentimiento [P]:**

> "Este dato es sensible. Lo usamos solo para dar contexto a la comunidad y nunca para calcular compatibilidad. Podés no compartirlo y usar LiberMatch igual. Si lo compartís, elegís quién puede verlo y podés eliminarlo cuando quieras."

**Marco legal:** `SECURITY.md` indica revisar el marco argentino y los requisitos de las tiendas. La Ley 25.326 de Protección de Datos Personales de Argentina trata las opiniones políticas como datos sensibles y exige consentimiento expreso; esta afirmación debe ser validada por asesoría legal antes de publicar textos definitivos. Este documento no constituye asesoramiento legal. [?] Q-10.

### 4.3 Consentimientos y transparencia

| Consentimiento | Momento | Obligatorio | Revocable | Registro propuesto |
|---|---|---|---|---|
| Términos y Política de privacidad | ACC-02 | Sí | No (implica cierre de cuenta) | Versión + fecha |
| Afinidad política | ONB-09 o PRV-02 | No | Sí, con eliminación | Versión + fecha + alcance |
| Verificación telefónica | ONB-11 / ACC-06 | [?] | N/A | Estado, no el número en el perfil |
| Notificaciones push | Ajustes o primer uso | No | Sí (a nivel SO y app) | Preferencia |
| Analítica de producto | A definir | No | Sí | [?] Q-22 |

**Reglas de interfaz [P]:**

- Nunca premarcar consentimientos opcionales.
- Explicar en una frase qué se guarda, para qué, quién lo ve y cómo se borra.
- Enlazar la Política de privacidad en el punto de decisión, no solo en el pie.
- No usar patrones que dificulten rechazar (botón "Aceptar" dominante y "Rechazar" escondido).
- Si se revoca un consentimiento, confirmar el efecto exacto antes de ejecutarlo.

---

## 5. Mi espacio — arquitectura de información

### 5.1 Principios

- **Mi espacio** es el centro de control de la cuenta, no un segundo perfil público. [P]
- El perfil propio se ve primero; la configuración se organiza por intención, no por tipo de dato. [P]
- Las acciones destructivas o irreversibles se agrupan y se confirman. [P]
- No se agregan funciones no aprobadas: cada entrada indica su estado.

### 5.2 Árbol de información

```text
Mi espacio (MSP-01)
├── Cabecera
│   ├── Foto + nombre + edad/zona
│   ├── Estado del perfil: "Completo" / "Faltan 2 datos"   [P]
│   └── "Ver cómo me ven" → PRF-04
│
├── Mi perfil
│   ├── Ver mi perfil              → PRF-01   [P]
│   ├── Editar perfil              → PRF-02   [P]
│   ├── Fotos                      → PRF-03   [P]
│   └── Vista previa pública       → PRF-04   [P]
│
├── Preferencias
│   ├── Quién quiero conocer       → PRF-05   [?] Q-11
│   └── Privacidad y visibilidad   → PRV-01   [P]
│       ├── Visibilidad por campo  → PRV-01   [?] Q-04/Q-10
│       └── Afinidad política      → PRV-02   [P]
│
├── Cuenta
│   ├── Datos de acceso            → ACC-06   [P]
│   ├── Seguridad                  → ACC-07   [P]
│   ├── Sesiones activas           → ACC-07   [?] Q-16
│   └── Eliminar cuenta            → ACC-08   [?] Q-14
│
├── Ajustes
│   ├── Notificaciones             → SET-01   [P]
│   ├── Términos y privacidad      → LEG-01   [A] obligación de transparencia
│   ├── Ayuda y soporte            → SET-02   [?] canal no definido
│   └── Cerrar sesión              → ACC-01   [P]
│
└── Confianza
    ├── Verificación telefónica    → ONB-11   [?] Q-12
    ├── Verificación de identidad  → ?        [?] Q-13
    ├── Founder Gold               → SET-03   [A] concepto
    └── Bloqueados y reportes      → SAF-01   [A] mencionado en PRODUCT; especificación pendiente
```

### 5.3 Reglas de navegación

| Regla | Propuesta | Estado |
|---|---|---|
| Mi espacio conserva su propia pila dentro del shell | Sí, coherente con `StatefulShellRoute.indexedStack` | [A] implementación base; [P] uso |
| La barra inferior permanece en el hub | Sí | [P] |
| Se oculta en wizards y edición a pantalla completa | Sí, con "atrás" explícito | [P] |
| "Atrás" en Android nunca pierde cambios sin avisar | Diálogo de descarte | [P] |
| Las subpantallas no se convierten en destinos nuevos | Permanecen dentro de la rama de Mi espacio | [P] |
| Las rutas concretas se acuerdan antes de codificar | `/onboarding/...`, `/profile/...` | [?] contratos pendientes |

### 5.4 Estados de Mi espacio

| Estado | Contenido | Acción principal |
|---|---|---|
| Perfil completo | Hub normal | Editar / Descubrir |
| Perfil incompleto | Aviso "Faltan datos para empezar a descubrir" + lista | Completar perfil |
| Verificación pendiente | Aviso discreto, sin afirmar que está verificado | Ver estado |
| Cuenta restringida o suspendida | Explicación, canal de apelación | Contactar soporte |
| Sin conexión | Última versión en caché + aviso | Reintentar |
| Error de carga | Mensaje claro, sin datos inventados | Reintentar |

> "Cuenta pausada" aparece en `README.md` como estado a diseñar, no como funcionalidad aprobada. No se incluye un control de pausa en esta propuesta. **Q-24.**

---

## 6. Inventario de pantallas

Convención: **P** = pantalla completa, **S** = hoja inferior, **D** = diálogo, **E** = estado dentro de otra pantalla.

| ID | Pantalla | Tipo | Propósito | Entrada | Salida | Estado |
|---|---|---|---|---|---|---|
| ACC-01 | Bienvenida | P | Presentar la propuesta y elegir registro o ingreso | Inicio sin sesión, cierre de sesión | ACC-02, ACC-04 | [P] |
| ACC-02 | Crear cuenta | P | Crear credenciales y aceptar legales | ACC-01 | ACC-03 | [P] (método [?] Q-01) |
| ACC-03 | Verificar cuenta | P | Confirmar control de correo o teléfono | ACC-02, deep link | ONB-00 | [P] |
| ACC-04 | Ingresar | P | Iniciar sesión | ACC-01, deep link | Shell u ONB | [P] |
| ACC-05 | Recuperar acceso | P | Restablecer credenciales | ACC-04 | ACC-04 | [P] |
| ACC-06 | Datos de acceso | P | Ver/cambiar correo, teléfono, contraseña; eliminar cuenta | MSP-01 | MSP-01 | [P] |
| ACC-07 | Seguridad de la cuenta | P | Contraseña y sesiones | MSP-01 | MSP-01 | [P] (sesiones [?]) |
| ACC-08 | Eliminar cuenta | P/D | Confirmar eliminación y explicar retención | ACC-06 | ACC-01 | [?] Q-14 |
| ONB-00 | Introducción al onboarding | P | Explicar pasos, tiempo y privacidad | ACC-03, ACC-04 | ONB-01 | [P] |
| ONB-01 | Fecha de nacimiento | P | Compuerta de edad | ONB-00 | ONB-02 o bloqueo | [P] |
| ONB-02 | Nombre y género | P | Identidad básica | ONB-01 | ONB-03 | [P] (género [?]) |
| ONB-03 | Intenciones | P | Qué busca la persona | ONB-02 | ONB-04 | [A] lista; [P] UI |
| ONB-04 | Preferencias de descubrimiento | P | A quién quiere conocer | ONB-03 | ONB-05 | [?] Q-11 |
| ONB-05 | Fotos | P | Foto principal y adicionales | ONB-04 | ONB-06 | [P] |
| ONB-06 | Presentación | P | Texto personal | ONB-05 | ONB-07 | [P] |
| ONB-07 | Intereses | P | Etiquetas | ONB-06 | ONB-08 | [?] Q-08 |
| ONB-08 | Ubicación | P | Zona y permiso | ONB-07 | ONB-09 | [P] (obligatoriedad [?]) |
| ONB-09 | Afinidad y consentimiento | P | Consentimiento explícito | ONB-08 | ONB-10 | [P] (alcance [?] Q-10) |
| ONB-10 | Revisión de visibilidad | P | "Así te van a ver" + resumen | ONB-09 | ONB-11 o Shell | [P] |
| ONB-11 | Verificación telefónica | P | Verificar número | ONB-10, MSP-01 | Shell / MSP-01 | [?] Q-12 |
| ONB-E1 | Bloqueo por edad | E | Explicar inelegibilidad | ONB-01 | Salida | [P] (política [?]) |
| MSP-01 | Mi espacio (hub) | P | Centro de cuenta | Shell | Subpantallas | [P] |
| PRF-01 | Mi perfil | P | Ver el perfil propio | MSP-01 | PRF-02/04 | [P] |
| PRF-02 | Editar perfil | P | Índice de secciones | MSP-01, PRF-01 | Sección | [P] |
| PRF-03 | Editar fotos | P | Gestionar y ordenar fotos | PRF-02 | PRF-02 | [P] |
| PRF-04 | Vista previa pública | P | Ver como otra persona | MSP-01, PRF-01 | Volver | [P] |
| PRF-05 | Preferencias de descubrimiento | P | Filtros y rango | MSP-01 | MSP-01 | [?] Q-11 |
| PRV-01 | Privacidad y visibilidad | P | Visibilidad por campo | MSP-01 | PRV-02 | [P] |
| PRV-02 | Afinidad política | P | Consentimiento, visibilidad, revocación | PRV-01, ONB-09 | PRV-01 | [P] (opciones [?]) |
| PRV-D1 | Confirmar revocación | D | Confirmar eliminación del dato | PRV-02 | PRV-02 | [P] |
| SET-01 | Ajustes | P | Notificaciones, legales, ayuda | MSP-01 | Varias | [P] |
| SET-02 | Ayuda y soporte | P | Canal de ayuda | MSP-01, SET-01 | Externo | [?] |
| SET-03 | Founder Gold | P | Activar/desactivar distintivo | MSP-01 | MSP-01 | [A] concepto; [P] UI |
| LEG-01 | Términos y privacidad | P | Documentos legales | ACC-02, SET-01 | Volver | [A] obligación |
| SAF-01 | Bloqueados y reportes | P | Gestión de seguridad | MSP-01 | Volver | [?] especificación pendiente |

**Nota:** `README.md` estima 9 vistas para onboarding/perfil y 5 para ajustes. Este inventario incluye estados y hojas que el README no contabiliza. No se crean pantallas para alcanzar una cifra; varias pueden resolverse como hojas o estados.

---

## 7. Wireframes de baja fidelidad

### 7.1 Convenciones

- Marco de 375 × 812 pt aproximado, sin color ni tipografía final.
- `[foto]` = imagen; `[CTA]` = acción principal; `›` = navegación.
- Los bloques representan jerarquía, no componentes definitivos.
- Los textos son borradores de copy, no contenido legal aprobado.
- La dirección Editorial experimental se aplica en: titulares serif de gran tamaño, numeración monoespaciada, reglas finas, fotografía protagonista y asimetría controlada. No se usa corazón, bandera ni patrón de tarjeta tipo competidor.

### 7.2 ACC-01 — Bienvenida

```text
┌──────────────────────────────────────────────┐
│  ◉ LIBERMATCH                                │  ← wordmark sobre la foto
│                                              │
│        [FOTOGRAFÍA EDITORIAL A SANGRE]       │
│        dos personas, gesto natural           │
│        recorte asimétrico hacia un borde     │
│                                              │
│  01 ─── BIENVENIDA                           │
│                                              │
│  Conectar desde                              │
│  lo que nos une.                             │
│                                              │
│  Conocé personas que comparten               │
│  lo que te importa.                          │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Crear cuenta                          │  │
│  └────────────────────────────────────────┘  │
│  ¿Ya tenés cuenta?  Ingresá                  │
│                                              │
│  +18 · Términos · Privacidad                 │
└──────────────────────────────────────────────┘
```

**Notas:** sin carrusel de beneficios ni promesas de matches. La foto ocupa el 42 % superior, sangra hasta el borde y se disuelve en el papel; el wordmark y el índice monoespaciado dan identidad y hermanan la pantalla con Registro (`01 — CUENTA`). El titular es el elemento de marca.

**Implementación actual (diciembre 2026):** portada editorial con imagen a sangre, wordmark, índice `01 — BIENVENIDA`, titular, subtítulo afinado, CTA primario compartido con el resto del auth, ingreso secundario y pie legal con chip `+18`. Entrada escalonada con `AuthReveal` y respeto a movimiento reducido; 200 % de texto sin desbordes. El asset actual es la ilustración provisional: el layout es agnóstico y se reemplaza por la fotografía editorial aprobada cambiando `WelcomePage.coverAsset`.

### 7.3 ACC-02 — Crear cuenta

```text
┌──────────────────────────────────────────────┐
│  ←                                           │
│  01 — CUENTA                                 │
│                                              │
│  Creá tu cuenta                              │
│                                              │
│  Correo electrónico                          │
│  ┌────────────────────────────────────────┐  │
│  │ nombre@correo.com                      │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  Contraseña                                  │
│  ┌────────────────────────────────────────┐  │
│  │ ••••••••••                       ver   │  │
│  └────────────────────────────────────────┘  │
│  Al menos 8 caracteres.                      │
│                                              │
│  ☐  Acepto los Términos y la Política de     │
│     privacidad.                              │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Continuar                             │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  ¿Preferís tu teléfono?   Usar teléfono      │
│                                              │
│  ¿Ya tenés cuenta?   Ingresar                │
└──────────────────────────────────────────────┘
```

**Estados:** campo con error (borde + mensaje bajo el campo), CTA deshabilitada, carga en el botón, error de red como aviso superior. La variante por teléfono reemplaza correo/contraseña por número + código (Q-01).

**Implementación actual (diciembre 2026):** el registro se mantiene en una sola pantalla desplazable para no romper autofill ni gestores de contraseñas. Se agregó un indicador editorial de progreso secuencial (01 Cuenta → 02 Seguridad → 03 Términos), revelado escalonado de secciones, un medidor de seguridad de contraseña informativo (la regla dura sigue siendo 8 caracteres) y transiciones animadas de CTA/errores que respetan la preferencia de movimiento reducido. Un paso solo avanza cuando el anterior está completo, para no marcar “Cuenta” si solo se aceptaron los términos. Cada campo tiene etiqueta visible para conservar su significado al escribir, los errores de envío se muestran en línea (no como aviso transitorio) y el pie ofrece “¿Ya tenés cuenta? Ingresá”. Se conserva la confirmación de contraseña. El registro por teléfono sigue pendiente de Q-01.

### 7.3.1 ACC-03 — Confirmar correo

```text
┌──────────────────────────────────────────────┐
│  ←                                   Ingresar│
│  Confirmá tu correo                          │
│  Activá tu cuenta en un solo paso.           │
│  ╭──────────────────────────────────────────╮│
│  │  [sobre ✓]                               ││
│  │  CORREO ENVIADO                          ││
│  │  Revisá tu bandeja de entrada            ││
│  │  Enviamos un enlace de confirmación a:   ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │ @ valentina@correo.com             │  ││
│  │  └────────────────────────────────────┘  ││
│  │  [inbox]  Buscá el correo de LiberMatch  ││
│  │  [folder] Revisá spam, promociones o     ││
│  │           actualizaciones                ││
│  │  [reloj]  El enlace es personal y vence  ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │  Ya confirmé mi correo             │  ││
│  │  └────────────────────────────────────┘  ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │  Reenviar correo                   │  ││
│  │  └────────────────────────────────────┘  ││
│  │  ¿Usaste otro correo?  Cambiar correo    ││
│  │  Volver a ingresar                       ││
│  ╰──────────────────────────────────────────╯│
└──────────────────────────────────────────────┘
```

**Estados:** envío inicial confirmado con el correo destino visible; reenvío con carga y espera de 60 s; confirmación detectada o pendiente con mensaje en línea; error de red recuperable; cambio de correo y vuelta a Ingresar siempre disponibles.

**Implementación actual (diciembre 2026):** la confirmación pendiente reutiliza el encabezado violeta partido y la hoja warm paper de Login/Registro. Muestra el correo destino, explica dónde buscar el mensaje (bandeja, spam/promociones), aclara que el enlace es personal y vence, permite reenviar con espera de 60 s, verificar si la confirmación ya llegó y volver a Ingresar o cambiar el correo (Registro vuelve con la dirección precargada para editarla). La flecha de volver, “Cambiar correo” y “Volver a ingresar” cierran la sesión pendiente y navegan de forma explícita; el cierre local se completa aunque falle la red. Respeta movimiento reducido y 200 % de texto.

### 7.3.2 ACC-04 — Ingresar

```text
┌──────────────────────────────────────────────┐
│  ←                              Crear cuenta │
│  Ingresar                                    │
│  Nos alegra verte de nuevo.                  │
│  ╭──────────────────────────────────────────╮│
│  │  Correo electrónico                      ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │ nombre@correo.com                  │  ││
│  │  └────────────────────────────────────┘  ││
│  │  Contraseña                              ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │ ••••••••••                    ver  │  ││
│  │  └────────────────────────────────────┘  ││
│  │             ¿Olvidaste tu contraseña?    ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │  Ingresar                          │  ││
│  │  └────────────────────────────────────┘  ││
│  │  ─────────── o continuá con ───────────  ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │  [G]  Ingresar con Google          │  ││
│  │  └────────────────────────────────────┘  ││
│  │  ¿No tenés cuenta?  Creá una             ││
│  ╰──────────────────────────────────────────╯│
└──────────────────────────────────────────────┘
```

**Estados:** validación en línea, carga en el CTA, error de ingreso en línea, correo sin confirmar con acción “Reenviar”, error de Google en línea y movimiento reducido. Google queda como opción secundaria después del formulario para que el correo y la contraseña sean el camino principal.

**Implementación actual (diciembre 2026):** reutiliza el encabezado violeta partido, la hoja warm paper, las etiquetas de campo, los avisos en línea y el lenguaje de movimiento de Registro y Recuperar acceso. El formulario aparece primero; Google se ubica debajo del divisor “o continuá con”. Incluye mostrar/ocultar contraseña, recuperación, pie “¿No tenés cuenta? Creá una” y reenvío de confirmación sin perder el aviso. Respeta movimiento reducido y 200 % de texto.

### 7.3.3 ACC-05 — Recuperar acceso

```text
┌──────────────────────────────────────────────┐
│  ←                                           │
│  Recuperar acceso                            │
│  No te preocupes: te ayudamos a volver.      │
│  ╭──────────────────────────────────────────╮│
│  │  [llave]  RECUPERACIÓN SEGURA            ││
│  │           Un enlace, no tu contraseña.   ││
│  │                                          ││
│  │  Escribí el correo con el que te         ││
│  │  registraste y te enviaremos un enlace.  ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │ Correo electrónico                 │  ││
│  │  └────────────────────────────────────┘  ││
│  │  🔒 Por seguridad, no confirmamos si el  ││
│  │     correo existe.                       ││
│  │  ┌────────────────────────────────────┐  ││
│  │  │  Enviar enlace                     │  ││
│  │  └────────────────────────────────────┘  ││
│  ╰──────────────────────────────────────────╯│
└──────────────────────────────────────────────┘
```

**Estados:** validación en línea, carga en el CTA, error de red recuperable en línea, y aviso modal de éxito con el correo ingresado, instrucciones para revisar la bandeja de entrada y spam/promociones, vigencia y privacidad del enlace, y acciones para cerrar o volver al ingreso. La pantalla nunca confirma si el correo existe.

**Implementación actual (diciembre 2026):** reutiliza el encabezado violeta partido y la hoja warm paper de Login/Registro, con un bloque editorial de recuperación, revelado escalonado y transición animada al estado de éxito. Al enviar, se abre una hoja modal inferior con el detalle del envío (correo destino, revisión de spam, vencimiento y privacidad del enlace) y acciones “Entendido” / “Volver al inicio de sesión”. El botón de volver y las acciones del aviso usan un callback explícito del router; si la pantalla se abre por deep link, vuelven a Ingresar. La solicitud se envía al backend y no se simula el éxito cuando no hay conexión. Respeta movimiento reducido y 200 % de texto.

### 7.4 ONB-00 — Introducción al onboarding

```text
┌──────────────────────────────────────────────┐
│  ✕                                     1/9   │
│                                              │
│  Vamos a conocerte.                          │
│                                              │
│  En unos minutos armás tu perfil. Podés      │
│  volver atrás y retomar donde dejaste.       │
│                                              │
│  01  Quién sos            edad, nombre       │
│  02  Qué buscás           intenciones        │
│  03  Cómo te mostrás      fotos, texto       │
│  04  Dónde estás          zona               │
│  05  Qué te interesa      intereses          │
│                                              │
│  Solo pedimos lo necesario para que puedas   │
│  conocer personas.                           │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Empezar                               │  │
│  └────────────────────────────────────────┘  │
│  Más tarde                                   │
└──────────────────────────────────────────────┘
```

**Notas:** el índice anticipa el esfuerzo y reduce abandono. "Más tarde" solo es válido si el perfil incompleto bloquea Descubrimiento y se ofrece retomar (Q-05).

### 7.5 ONB-01 — Fecha de nacimiento

```text
┌──────────────────────────────────────────────┐
│  ←                                     2/9   │
│                                              │
│  ¿Cuándo naciste?                            │
│                                              │
│  Tu fecha de nacimiento no se muestra.       │
│  Solo mostramos tu edad.                     │
│                                              │
│  ┌──────────────┐ ┌──────────┐ ┌──────────┐  │
│  │  Día         │ │  Mes     │ │  Año     │  │
│  └──────────────┘ └──────────┘ └──────────┘  │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Continuar                             │  │
│  └────────────────────────────────────────┘  │
└──────────────────────────────────────────────┘

  Estado de error
  ┌────────────────────────────────────────┐
  │  Necesitamos confirmar que sos mayor   │
  │  de edad para continuar.               │
  │  [ Más información ]                   │
  └────────────────────────────────────────┘
```

**Notas:** se prefieren tres campos o un selector accesible antes que un calendario denso. No se muestra la fecha en la vista previa pública.

### 7.6 ONB-03 — Intenciones

```text
┌──────────────────────────────────────────────┐
│  ←                                     4/9   │
│                                              │
│  ¿Qué te gustaría encontrar?                 │
│                                              │
│  Podés elegir más de una.                    │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │ ☑  Relación seria                      │  │
│  └────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────┐  │
│  │ ☐  Algo casual                         │  │
│  └────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────┐  │
│  │ ☑  Amistad                             │  │
│  └────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────┐  │
│  │ ☐  Conocer personas                    │  │
│  └────────────────────────────────────────┘  │
│  ┌────────────────────────────────────────┐  │
│  │ ☐  Todavía no lo sé                    │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Continuar                             │  │
│  └────────────────────────────────────────┘  │
└──────────────────────────────────────────────┘
```

**Notas:** la lista es la aprobada en `PRODUCT.md`; no se agregan categorías. La visibilidad de las intenciones en el perfil está abierta (Q-04).

### 7.7 ONB-05 — Fotos

```text
┌──────────────────────────────────────────────┐
│  ←                                     6/9   │
│                                              │
│  Mostrate.                                   │
│                                              │
│  ┌────────────────┐  ┌────────────────┐      │
│  │                │  │                │      │
│  │   PRINCIPAL    │  │       +        │      │
│  │    [foto 1]    │  │    Agregar     │      │
│  │                │  │                │      │
│  └────────────────┘  └────────────────┘      │
│  ┌────────────────┐  ┌────────────────┐      │
│  │       +        │  │       +        │      │
│  └────────────────┘  └────────────────┘      │
│                                              │
│  La primera foto es la que se ve primero.    │
│  Mantené una foto para reordenar u opciones. │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Continuar                             │  │
│  └────────────────────────────────────────┘  │
│  Omitir por ahora                            │
└──────────────────────────────────────────────┘
```

**Estados:** subida en curso por foto, error con reintento, foto rechazada por moderación (política Q-06), límite alcanzado.

### 7.8 ONB-09 — Afinidad y consentimiento

```text
┌──────────────────────────────────────────────┐
│  ←                                     8/9   │
│                                              │
│  Afinidad política                           │
│  (opcional)                                  │
│                                              │
│  LiberMatch reúne personas con ideas afines  │
│  a la libertad. Si querés, podés compartir   │
│  tu afinidad general.                        │
│                                              │
│  Qué guardamos   Una opción general.         │
│  Para qué        Contexto de comunidad.      │
│  Quién lo ve     Según tu privacidad.        │
│  Cuánto tiempo   Hasta que lo elimines.      │
│                                              │
│  ☐  Doy mi consentimiento para guardar       │
│     este dato sensible.                      │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Guardar mi elección                   │  │
│  └────────────────────────────────────────┘  │
│  Ahora no                                   │
│                                              │
│  Podés revocarlo en Mi espacio → Privacidad. │
└──────────────────────────────────────────────┘
```

**Notas:** la casilla nace vacía. "Ahora no" tiene el mismo peso visual que la acción secundaria, no se esconde. No se muestra ninguna puntuación ni comparación.

### 7.9 ONB-10 — Revisión de visibilidad

```text
┌──────────────────────────────────────────────┐
│  ←                                     9/9   │
│                                              │
│  Así te van a ver.                           │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  [foto principal]                      │  │
│  │  Valentina, 29                         │  │
│  │  Palermo, CABA                         │  │
│  │  "Texto de presentación…"              │  │
│  │  Intereses: café · libros · trekking   │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  VISIBLE AHORA                               │
│   ✓ Nombre, edad, zona                       │
│   ✓ Fotos, presentación, intereses           │
│   – Afinidad: no compartida                  │
│   – Correo y teléfono: privados              │
│                                              │
│  Editar secciones                            │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Empezar a descubrir                   │  │
│  └────────────────────────────────────────┘  │
└──────────────────────────────────────────────┘
```

**Notas:** la distancia no se muestra si las bandas no están aprobadas (Q-09). El resumen debe reflejar exactamente lo que verá otra persona.

### 7.10 MSP-01 — Mi espacio

```text
┌──────────────────────────────────────────────┐
│  Mi espacio                                  │
│                                              │
│  ┌──────┐  Valentina                         │
│  │ foto │  29 · Palermo, CABA                │
│  └──────┘  Perfil completo                   │
│            Ver cómo me ven                   │
│                                              │
│  TU PERFIL                                   │
│  Ver mi perfil                            ›  │
│  Editar perfil                            ›  │
│  Fotos                                    ›  │
│                                              │
│  PREFERENCIAS                                │
│  Quién quiero conocer                     ›  │
│  Privacidad y visibilidad                 ›  │
│                                              │
│  CUENTA                                      │
│  Datos de acceso                          ›  │
│  Seguridad                                ›  │
│  Ajustes                                  ›  │
│                                              │
├──────────────────────────────────────────────┤
│ Descubrir  Conexiones  Mensajes  Mi espacio  │
└──────────────────────────────────────────────┘
```

**Notas:** "Perfil completo" es cualitativo, no un porcentaje. No hay insignias de engagement ni contadores de visitas (no aprobados).

### 7.11 PRF-02 — Editar perfil

```text
┌──────────────────────────────────────────────┐
│  ←  Editar perfil                            │
│                                              │
│  Fotos                        4 de 6      ›  │
│  Nombre y edad                Completo    ›  │
│  Presentación                 2 líneas    ›  │
│  Intereses                    3 elegidos  ›  │
│  Zona                         Palermo     ›  │
│  Intenciones                  2 elegidas  ›  │
│  Afinidad                     No comparto ›  │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │  Guardar cambios                       │  │
│  └────────────────────────────────────────┘  │
│  Descartar cambios                           │
└──────────────────────────────────────────────┘
```

**Notas:** el guardado por sección es la recomendación; si se adopta guardado global, el botón debe reflejar el estado "sin cambios". "4 de 6" depende de Q-06.

### 7.12 PRV-01 — Privacidad y visibilidad

```text
┌──────────────────────────────────────────────┐
│  ←  Privacidad y visibilidad                 │
│                                              │
│  TU PERFIL                                   │
│  Nombre y edad             Visible        ›  │
│  Zona                      Ciudad         ›  │
│  Fotos                     Visible        ›  │
│  Presentación              Visible        ›  │
│  Intereses                 Visible        ›  │
│  Intenciones               Visible        ›  │
│                                              │
│  DATOS SENSIBLES                             │
│  Afinidad política         No comparto    ›  │
│  Requiere consentimiento explícito.          │
│                                              │
│  SIEMPRE PRIVADOS                            │
│  Fecha de nacimiento                         │
│  Correo y teléfono                           │
│  Preferencias de descubrimiento              │
│  Ubicación exacta                            │
│                                              │
│  Bloqueados y reportes                    ›  │
└──────────────────────────────────────────────┘
```

**Notas:** las opciones de visibilidad por campo no están aprobadas (Q-04). Si Producto decide que un campo siempre es público, la fila debe explicarlo en lugar de ofrecer un control falso.

### 7.13 PRV-D1 — Confirmar revocación

```text
┌──────────────────────────────────────────────┐
│                                              │
│  ¿Revocar el consentimiento?                 │
│                                              │
│  Vamos a eliminar tu afinidad política y     │
│  dejar de mostrarla. No se puede deshacer.   │
│                                              │
│  El resto de tu perfil no cambia.            │
│                                              │
│  ┌──────────────────┐  ┌───────────────────┐ │
│  │  Cancelar        │  │  Revocar          │ │
│  └──────────────────┘  └───────────────────┘ │
└──────────────────────────────────────────────┘
```

**Notas:** "Revocar" no se presenta como acción primaria de marca; es destructiva y requiere confirmación. El texto sobre efectos debe validarse con Producto y Legal (Q-10).

### 7.14 Estados transversales (wireframe textual)

```text
┌─ Perfil incompleto ──────────────────────────┐
│  Falta poco para empezar a descubrir.        │
│  · Agregá una foto                           │
│  · Elegí tu zona                             │
│  [ Completar perfil ]                        │
└──────────────────────────────────────────────┘

┌─ Sin conexión ───────────────────────────────┐
│  No pudimos guardar los cambios.             │
│  Tus datos siguen en este dispositivo.       │
│  [ Reintentar ]                              │
└──────────────────────────────────────────────┘

┌─ Sesión vencida ─────────────────────────────┐
│  Por seguridad, volvé a ingresar.            │
│  Vamos a conservar lo que escribiste.        │
│  [ Ingresar ]                                │
└──────────────────────────────────────────────┘
```

---

## 8. Catálogo de validaciones y errores

| ID | Contexto | Regla / mensaje | Recuperación | Estado |
|---|---|---|---|---|
| E-01 | Correo | Formato inválido; "Revisá el correo" | Corregir en el campo | [P] |
| E-02 | Contraseña | Regla visible antes de escribir; error en línea | Corregir | [P] política [?] |
| E-03 | Correo existente | Ofrecer ingresar o recuperar; evitar confirmar existencia a terceros | ACC-04 / ACC-05 | [P] trade-off Q-23 |
| E-04 | Código OTP | Incorrecto o vencido; "Pedí uno nuevo" | Reenviar | [P] |
| E-05 | Reenvío | Espera con contador; no bloquear indefinidamente | Esperar / otro método | [P] |
| E-06 | Edad | Menor de la mínima; bloqueo y explicación | Salir / más información | [P] política [?] |
| E-07 | Fecha | Futura o inválida | Corregir | [P] |
| E-08 | Nombre | Vacío o fuera de límite | Corregir | [P] límite [?] |
| E-09 | Intenciones | Ninguna seleccionada | Elegir al menos una | [P] |
| E-10 | Foto | Formato, tamaño o subida fallida | Reintentar por foto | [P] límites [?] |
| E-11 | Foto rechazada | Motivo comprensible; no culpabilizar | Reemplazar / apelar [?] | [?] moderación |
| E-12 | Ubicación | Permiso denegado | Selección manual de zona | [P] |
| E-13 | Ubicación | Fuera de cobertura o no disponible | Carga manual / continuar si se permite | [?] Q-09 |
| E-14 | Red | Sin conexión al guardar | Reintentar; conservar borrador | [P] |
| E-15 | Sesión | Token vencido | Reautenticar y volver al punto | [P] |
| E-16 | Edición | Cambios sin guardar | Diálogo de descarte | [P] |
| E-17 | Consentimiento | Afinidad sin consentimiento | No guardar; explicar | [P] |
| E-18 | Conflicto | Edición concurrente | Recargar y comparar | [P] |
| E-19 | Cuenta | Restringida o suspendida | Explicación y apelación | [?] operación |
| E-20 | Compuerta | Perfil incompleto | Completar perfil | [P] |
| E-21 | Legal | Términos no aceptados | Marcar casilla | [P] |
| E-22 | Servidor | Error inesperado | Mensaje genérico + reintento + soporte | [P] |

**Reglas de forma [P]:** errores junto al campo, no solo al enviar; un resumen al inicio si hay varios; anuncio para lectores de pantalla; nunca borrar datos por un error; no usar rojo como único indicador.

---

## 9. Accesibilidad

| Requisito | Aplicación | Estado |
|---|---|---|
| Área de toque mínima 44 × 44 pt (iOS) / 48 dp (Android) | Botones, casillas, reordenar fotos | [P] |
| Escalado de texto hasta 200 % sin pérdida de contenido | Formularios y tarjetas de perfil | [P] |
| Contraste AA | Texto, placeholders, estados deshabilitados | [A] principio; validar tokens |
| No depender solo del color | Errores con texto e icono | [P] |
| Reordenar fotos sin arrastre exclusivo | Botones "mover antes/después" | [P] |
| Etiquetas accesibles | Progreso "Paso 4 de 9", campos, foto principal | [P] |
| Autofill | Correo, contraseña, código de un solo uso | [P] |
| Teclado y foco | Orden lógico, CTA alcanzable, sin trampas | [P] |
| Movimiento reducido | Respetar preferencia del sistema | [P] |
| Lectura de pantalla | Anunciar cambios de paso y errores | [P] |

---

## 10. Preguntas abiertas

Cada pregunta debe resolverse y registrarse en `PRODUCT.md` (y en `SECURITY.md` si afecta privacidad) antes de implementar la pantalla correspondiente.

| ID | Pregunta | Impacto | Bloquea |
|---|---|---|---|
| Q-01 | ¿Método de registro: correo + contraseña, teléfono + OTP, ambos, proveedores externos? | ACC-02, ACC-03, ACC-05, modelo de datos | Registro completo |
| Q-02 | ¿Edad mínima y cómo se verifica? ¿Qué ocurre con una cuenta que no cumple? | ONB-01, bloqueo, retención | Onboarding |
| Q-03 | ¿Taxonomía de género? ¿Es obligatorio? ¿Es público? | ONB-02, perfil, filtros | Perfil |
| Q-04 | ¿Qué campos puede ocultar el usuario y cuáles son siempre visibles? ¿Se muestran las intenciones? | PRV-01, ONB-10 | Privacidad |
| Q-05 | ¿Lista definitiva de campos obligatorios para completar el onboarding? | Compuerta de Descubrimiento | Onboarding |
| Q-06 | ¿Mínimo y máximo de fotos? ¿Moderación? ¿Requisitos técnicos? | ONB-05, PRF-03 | Fotos |
| Q-07 | ¿Límite y moderación de la presentación? | ONB-06 | Perfil |
| Q-08 | ¿Taxonomía de intereses y cantidad permitida? | ONB-07 | Perfil |
| Q-09 | ¿Ubicación obligatoria? ¿Granularidad? ¿Bandas de distancia? ¿Límites de cambio? | ONB-08, privacidad, Descubrimiento | Ubicación |
| Q-10 | ¿Qué es exactamente "afinidad/orientación"? ¿Finalidad, base legal, opciones, visibilidad, efecto de la revocación? | ONB-09, PRV-02, cumplimiento | Dato sensible |
| Q-11 | ¿Preferencias de descubrimiento: taxonomía, rangos, valores por defecto? | ONB-04, PRF-05 | Filtros |
| Q-12 | ¿La verificación telefónica es obligatoria? ¿En qué momento? | ONB-11 | Confianza |
| Q-13 | ¿Se implementa verificación de identidad? ¿Proveedor, retención, revisión, apelación? | Perfil, confianza | Verificación |
| Q-14 | ¿Proceso de eliminación de cuenta y plazos de retención? | ACC-08 | Cumplimiento |
| Q-15 | ¿Dónde se muestra Founder Gold y con qué reglas? | Perfil, SET-03 | Distintivo |
| Q-16 | ¿Gestión de sesiones y cierre remoto? | ACC-07 | Seguridad |
| Q-17 | ¿Puede una persona usar Mi espacio con el perfil incompleto? ¿Qué puede ver? | Compuerta | Onboarding |
| Q-18 | ¿Acceso, rectificación y exportación de datos desde la app? | PRV-01, ACC-06 | Cumplimiento |
| Q-19 | ¿Estándar de accesibilidad objetivo (WCAG 2.2 AA u otro)? | Todo el alcance | Calidad |
| Q-20 | ¿"Mi espacio" es el nombre final en la UI? ¿Cómo se concilia con `/profile`? | Navegación | Implementación |
| Q-21 | ¿Idioma y localización: solo es-AR? ¿Textos legales definitivos? | Todo el copy | Contenido |
| Q-22 | ¿Se medirá el embudo de onboarding? ¿Con qué datos y consentimiento? | Analítica | Privacidad |
| Q-23 | ¿Cómo se comunica "correo ya registrado" sin facilitar enumeración de cuentas? | ACC-02 | Seguridad/UX |
| Q-24 | ¿Existe la función de pausar u ocultar el perfil? | Mi espacio | Producto |

---

## 11. Recomendaciones para la próxima etapa de UX

1. **Sesión de decisiones con el Project Lead** para cerrar Q-01 a Q-12. Sin ellas, el onboarding no puede implementarse sin inventar reglas.
2. **Consolidar `PRODUCT.md`** con las decisiones de la versión 0.3 que hoy solo aparecen en el README (afinidad, edad, ubicación, onboarding completo).
3. **Revisión legal del consentimiento de afinidad** y de los textos de Términos/Privacidad antes de diseñar la UI final.
4. **Definir el contrato de datos y RLS** de perfil, fotos y consentimientos junto con arquitectura, antes de construir formularios.
5. **Prototipo navegable de baja fidelidad** de ACC-01 a ONB-10 y prueba con 5–8 personas, midiendo abandono por paso y comprensión del paso sensible.
6. **Especificar componentes de formulario** del sistema editorial: campo, selector, casilla de consentimiento, encabezado de paso, grilla de fotos, diálogo destructivo.
7. **Acordar el mapa de rutas** con quien mantiene el router; no editar archivos compartidos hasta tener el contrato.
8. **Diseñar los estados de error y vacío** como parte del mismo entregable, no después.
9. **Auditoría de accesibilidad** sobre el prototipo, con escalado de texto y lector de pantalla.
10. **Definir métricas de activación** que no requieran almacenar datos sensibles.

---

## 12. Registro de cambios

| Fecha | Cambio | Autor |
|---|---|---|
| 2026-11-30 | Versión inicial del documento de UX de registro, onboarding, perfil y Mi espacio. | Diseño UX (agente) |
| 2026-11-30 | Se agrega la sección 13 con el estado de implementación del prototipo Flutter (MSP-01 y ACC-04). | Diseño UX (agente) |

---

## 13. Estado de implementación del prototipo Flutter

Esta sección registra qué parte del documento ya existe como código. **No cambia ninguna decisión de producto**: las pantallas implementadas son presentación con datos de ejemplo y no incluyen autenticación, backend ni persistencia.

| Pantalla | Archivo | Alcance implementado | Pendiente |
|---|---|---|---|
| MSP-01 · Mi espacio | `lib/features/profile/presentation/profile_page.dart` | Encabezado, identidad de ejemplo, retrato abstracto, secciones de perfil, preferencias y cuenta; filas con acción. | Datos reales, navegación a cada subpantalla, estados vacíos y de error. |
| ACC-04 · Iniciar sesión | `lib/features/authentication/presentation/login_page.dart` | Formulario con validación local, mostrar/ocultar contraseña, estado de envío y errores en línea. | Autenticación real (Q-01), recuperación (ACC-05), creación de cuenta (ACC-02). |

Decisiones de implementación:

- **Sin ruta nueva.** MSP-01 ocupa el branch `/profile` que ya existía en el router. ACC-04 no se registró en el router: se previsualiza con un entrypoint aparte, `lib/login_preview.dart` (`flutter run -t lib/login_preview.dart`).
- **Sin lógica de sesión.** ACC-04 recibe `onSubmit`, `onForgotPassword`, `onCreateAccount` y `onBack` como callbacks. Si `onSubmit` es nulo, la pantalla avisa que la autenticación no está conectada; no simula un ingreso ni navega.
- **Datos de ejemplo.** El perfil muestra "Valentina, 29" y "Palermo, CABA" solo como maqueta visual, en línea con los prototipos HTML de `docs/prototype/`. No son datos de usuario ni un modelo de dominio.
- **Tokens del tema.** Ambas pantallas usan `Theme.of(context).colorScheme` y `AppSpacing`; no introducen colores ni tipografías nuevas.

Verificación ejecutada el 2026-11-30 con Flutter 3.44.9 / Dart 3.12.2 (la versión que fija `.github/workflows/flutter-ci.yml`, instalada en `G:\dev`):

| Comando | Resultado |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 29 archivos, 0 cambios pendientes. |
| `flutter analyze` | **No issues found!** |
| `flutter test` | 15 tests, todos en verde (5 nuevos de ACC-04). |
| `flutter build apk --debug` | APK de depuración generado sin errores. |

> El proyecto declara `sdk: ^3.12.2`, que corresponde a Flutter 3.44.x. La primera verificación se hizo con Flutter 3.50.1 y mostró 18 avisos por la deprecación de `package:flutter/material.dart`; ese SDK además exige Gradle ≥ 9.3.1 y el wrapper del proyecto declara 9.1.0. Con la versión del CI no hay avisos ni cambios de Gradle.



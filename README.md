# LiberMatch

**Una comunidad para conectar desde lo que nos une.**

LiberMatch es una aplicación móvil de descubrimiento y conexión entre personas con afinidades vinculadas a las ideas de la libertad y el liberalismo en Argentina. Busca facilitar vínculos auténticos —románticos, amistosos o sociales— en un entorno cuidado, confiable y respetuoso.

> La afinidad define el contexto de la comunidad; no convierte cada interacción en un debate político.

## Estado del proyecto

**Etapa:** MVP Android en integración avanzada (cliente Flutter + backend Supabase activos en entorno de desarrollo).  
**Plataformas objetivo:** Android (MVP prioritario en Google Play Store) e iOS (etapa posterior).  
**Aplicación:** Flutter (flujos editoriales completos, modo vista previa local y conexión real a Supabase mediante `--dart-define`).  
**Backend:** Supabase (`vvdlyaczgthxrpjdywax`, `sa-east-1`): 6 migraciones SQL aplicadas (`0001..0006`) y 2 Edge Functions activas (`profile-photos`, `delete-account`).

### Qué está listo
- **Autenticación y acceso:** Bienvenida editorial, Login, Registro (Email/Contraseña + Google Sign-In), barrera de mayoría de edad (+18) y `APP_ENV=production` con fail-closed obligatorio si faltan credenciales.
- **Onboarding (11 pasos):** bienvenida editorial con normas, validación +18, género, preferencias, ocupación, hábitos, selección de hasta 6 fotos, bio/prompt/intereses, ciudad manual sin GPS simulado, afinidad política opcional y revocable, y guardado bloqueante con reintento ante errores.
- **Fotos privadas:** selección desde galería (`image_picker`), Edge Function `profile-photos` con limpieza automática de metadatos EXIF/GPS/XMP, bucket privado y URLs firmadas temporales (15 min) filtradas por moderación y bloqueos.
- **Descubrir, Conexiones y Mensajes:** lectura de perfiles reales, `record_swipe` RPC en servidor, creación mutua de matches, chat en tiempo real (Supabase Realtime) y `mark_messages_read`.
- **Seguridad y cumplimiento Play Store:** bloqueo unilateral, reportes (`submit_report` RPC), documentos legales in-app (Términos, Privacidad Ley 25.326, Estándares +18/CSAE), eliminación real de cuenta y archivos (`delete-account`), y configuración Gradle para firma release (`docs/PLAY_STORE_CHECKLIST.md`).
- **Calidad:** análisis estático limpio (`flutter analyze`) y suite de pruebas unitarias y de widgets en `test/`.

### Qué falta por hacer
- **Pruebas en dispositivo físico Android:** validar end-to-end Google Sign-In, Photo Picker, Realtime y flujo completo conectado a Supabase en un teléfono/emulador real.
- **Pruebas automatizadas de RLS y Edge Functions:** verificar aislamiento entre usuarios, bloqueos y permisos directamente contra Supabase.
- **Lanzamiento en Google Play Store:** definir el nombre comercial y `applicationId` definitivo (reemplazar `com.example.libermatch`), generar el keystore de subida, registrar su SHA-1 en Google Cloud Console y publicar las 3 URLs públicas requeridas (Privacidad, Eliminación de cuenta y Estándares CSAE).
- **Verificación de identidad (+18) reforzada:** definir e implementar el mecanismo adicional más allá de la fecha declarada según `docs/SECURITY.md`.

### Progreso del roadmap

![Progreso de LiberMatch: 1 de 12 fases aprobadas; fases 1, 5 y 6 en progreso](docs/assets/project-progress.svg)

El indicador muestra la proporción de fases aprobadas sobre las 12 fases del roadmap. No estima el porcentaje de trabajo completado dentro de la fase actual.

### Seguimiento de fases

| Fase | Área | Estado |
|---|---|---|
| 0 | Fundamentos del proyecto | **Aprobada** |
| 1 | Identidad y dirección creativa | **En progreso** |
| 2 | Definición funcional del producto | Pendiente |
| 3 | UX y experiencia de usuario | Pendiente |
| 4 | Diseño UI y prototipo | Pendiente |
| 5 | Arquitectura y planificación técnica | **En progreso** |
| 6 | Preparación del entorno y base técnica | **En progreso** |
| 7 | Desarrollo del MVP | Pendiente |
| 8 | Integración, pruebas y endurecimiento | Pendiente |
| 9 | Beta cerrada | Pendiente |
| 10 | Preparación para publicación | Pendiente |
| 11 | Lanzamiento y evolución | Pendiente |

**Cómo leer el seguimiento:** los estados se mantienen alineados con `ROADMAP.md`. Una fase solo pasa a **Aprobada** cuando cumple sus criterios de cierre y recibe aprobación; tener tareas iniciadas o documentación parcial no alcanza para cerrarla. El roadmap contiene objetivos, entregables, criterios de aceptación y reglas para modificar el plan.

La foundation técnica inició las fases 5 y 6, pero no las cierra: la arquitectura todavía debe validarse con ADR y contratos definitivos, y la base técnica, aunque ya incluye cliente, autenticación y esquema Supabase, aún no tiene entornos de staging/producción, migraciones verificadas en un entorno real ni pruebas de RLS.

> **Actualización para el equipo:** cuando cambie el estado de una fase, actualizá su estado en `ROADMAP.md` y sincronizá esta tabla y el indicador visual del README en el mismo Pull Request. No se asignan porcentajes internos sin una medición verificable.

### Avances recientes

> **Fuente única de verdad:** las decisiones de producto vigentes se consolidan en [`docs/PRODUCT.md`](docs/PRODUCT.md), las de seguridad y privacidad en [`docs/SECURITY.md`](docs/SECURITY.md), las de arquitectura en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) y las de calidad en [`docs/QUALITY.md`](docs/QUALITY.md). Este README solo resume el estado general.

- **Cliente Flutter (UI editorial con datos locales):** se implementaron flujos de demostración para Bienvenida, Acceso, Registro, Onboarding de 11 pasos, Descubrir (tarjetas, detalle, preferencias y estados vacíos), Likes, Conexiones, Mensajes/Chat, Mi espacio y Seguridad, además de protección de rutas por estado de autenticación, mayoría de edad (18+) y onboarding completo en el router.
- **Base de backend Supabase versionada (`supabase/`):** autenticación email/contraseña y Google, perfiles, afinidad política separada con consentimiento revocable, fotos en buckets privados con URLs firmadas y limpieza de metadatos, RPCs `record_swipe`, `submit_report` y `mark_messages_read`, chat con Realtime, bloqueos, reportes y Edge Functions `profile-photos` y `delete-account`. El esquema se versiona en `supabase/migrations/0001..0006`.
- **Seguridad pendiente de validación (`docs/SECURITY.md`):** las migraciones definen RLS deny-by-default, triggers de edad y elegibilidad en servidor y buckets privados, pero no existen pruebas automatizadas de RLS ni evidencia en el repositorio de que las migraciones y Edge Functions estén aplicadas y verificadas en un entorno real. Antes de usar datos reales se deben ejecutar las migraciones, probar las políticas, revisar las Edge Functions y completar la auditoría.

Los avances visuales o de documentación no deben interpretarse como funcionalidades validadas en producción. La integración de backend existe en el repositorio, pero su despliegue, sus políticas de seguridad y su comportamiento end-to-end siguen pendientes de validación.

## Programa de comunidad: Mujeres Fundadoras

Se está definiendo **Mujeres Fundadoras**, un programa de lanzamiento para las primeras 100 mujeres que formen parte de la comunidad inicial de LiberMatch.

La dirección elegida es una **comunidad fundadora**, no un club VIP ni una promoción basada únicamente en registros.

### Beneficios definidos

- Acceso anticipado a LiberMatch, cuando exista una versión estable y segura.
- 12 meses de Premium sin costo, a partir del lanzamiento público de Premium.
- Participación voluntaria en encuestas, entrevistas y pruebas de producto.
- Acceso a un espacio privado y moderado de comunidad.
- Distintivo de fundadora opcional en el perfil.

### Founder Gold

El reconocimiento visual elegido es **Founder Gold**: un sello editorial dorado con un símbolo geométrico y un tilde integrado.

- Identifica la pertenencia al grupo de las primeras 100 mujeres fundadoras.
- Su exhibición será opcional y estará desactivada por defecto.
- No representa una verificación de identidad.
- No otorga prioridad en descubrimiento, likes ni matches.
- No se puede comprar ni transferir.

La insignia de fundadora y la verificación de identidad son conceptos separados. La seguridad y las herramientas de protección seguirán disponibles para toda la comunidad.

El programa está definido a nivel de propuesta funcional; sus criterios operativos, plataforma del espacio privado, moderación y condiciones finales todavía deben cerrarse antes de implementarlo.

## Identidad visual

La dirección creativa elegida es **Editorial experimental**, con intensidad equilibrada.

LiberMatch busca una identidad contemporánea, humana y cálida, con las personas como protagonistas. La referencia visual inspira principios, pero no se copiarán pantallas, composiciones, iconografía ni flujos de otras aplicaciones.

La paleta, tipografías, símbolo, logotipo y componentes continúan en exploración y deben validarse antes de considerarse definitivos.

## Experiencia de usuario y navegación

La experiencia debe combinar una **identidad editorial propia con una facilidad de uso clara**. La creatividad visual nunca debe dificultar la comprensión, la navegación ni las acciones principales.

### Objetivos de experiencia

- **Descubrir es el centro de la aplicación:** debe ser la experiencia principal y tener la mayor presencia visual.
- **Navegación simple y reconocible:** las secciones secundarias deben estar siempre localizables, pero con una jerarquía visual más discreta que Descubrir.
- **Diseño mobile-first real:** cada pantalla debe diseñarse para el uso móvil; no se debe reducir una composición de escritorio para adaptarla al teléfono.
- **Identidad sin imitar:** evitar reproducir el patrón visual de Tinder u otras aplicaciones. Las referencias sirven para estudiar problemas y principios, no para copiar pantallas, tarjetas, gestos o flujos.
- **Editorial sin sacrificar usabilidad:** se pueden explorar asimetrías, fotografía protagonista, tipografía expresiva, numeración y microinteracciones, siempre que las acciones sean evidentes y accesibles.
- **Consistencia entre módulos:** navegación, jerarquías, componentes, estados y patrones de interacción deben sentirse parte de un mismo producto.

### Navegación principal propuesta

La estructura conceptual elegida contempla cuatro destinos principales:

1. **Descubrir:** explorar perfiles y expresar interés o pasar.
2. **Likes:** ver quién ya mostró interés en tu perfil para aceptar (generar match) o pasar.
3. **Mensajes:** reunir las conexiones mutuas nuevas y acceder a las conversaciones habilitadas.
4. **Mi espacio:** consultar y gestionar el perfil propio, preferencias y ajustes.

Descubrir debe ser el punto focal. Likes, Mensajes y Mi espacio deben conservar acceso claro y consistente sin competir visualmente con la experiencia principal.

Esta estructura está aprobada como **dirección conceptual**. El mapa detallado, los nombres finales, la ubicación de cada acción y los patrones de navegación deben definirse durante UX antes de implementarse.

### Alcance preliminar de pantallas

Como estimación inicial de planificación, se identificaron aproximadamente **35 pantallas o vistas funcionales**, agrupadas en estos módulos:

| Módulo | Vistas estimadas | Alcance |
|---|---:|---|
| Acceso y autenticación | 6 | Bienvenida, inicio de sesión, registro, verificación telefónica, recuperación y gestión de sesión. |
| Onboarding y perfil | 9 | Edad, género, preferencias, intención, datos personales, fotos, intereses, presentación y ubicación. |
| Descubrimiento | 3 | Inicio de descubrimiento, detalle de perfil y filtros/preferencias de descubrimiento. |
| Conexiones y mensajería | 4 | Lista de conexiones, confirmación de match, lista de conversaciones y chat. |
| Perfil personal | 4 | Mi perfil, edición, gestión de fotos y vista previa del perfil. |
| Ajustes y preferencias | 5 | Ajustes principales, descubrimiento, privacidad, notificaciones y cuenta. |
| Seguridad y confianza | 4 | Verificación, bloqueados, reportes y ayuda/información legal. |
| **Total estimado** | **35** | Inventario preliminar sujeto a UX y definición funcional. |

Este número **no es un alcance cerrado ni una especificación de implementación**. Algunas funciones pueden resolverse como pasos de un flujo, hojas, diálogos o estados dentro de una pantalla, y el diseño UX puede dividir, combinar o eliminar vistas. No deben crearse pantallas únicamente para alcanzar esta estimación.

### Estados que también deben diseñarse

Además de las vistas principales, cada módulo debe contemplar los estados relevantes, según corresponda:

- Carga, error y falta de conexión.
- Sin perfiles disponibles o sin resultados.
- Sin conexiones y sin conversaciones.
- Permiso de ubicación denegado o ubicación no disponible.
- Perfil incompleto o verificación pendiente.
- Cuenta pausada, restringida o suspendida.
- Chat vacío, envío fallido y estados de mensajes.
- Estados vacíos, confirmaciones y errores de formularios.

Los estados no se cuentan automáticamente como pantallas independientes, pero forman parte de los criterios de diseño y calidad.

### Criterio para agentes de desarrollo

Antes de implementar una pantalla o flujo, el agente debe consultar la documentación vigente y verificar que el alcance esté definido. Debe respetar la jerarquía de navegación, la identidad Editorial experimental y los principios de accesibilidad y claridad. Si falta una decisión funcional o visual, debe señalarla como pendiente y solicitar definición; **no debe inventar funcionalidades, acciones, pantallas ni reglas de negocio**.

La estimación de 35 vistas sirve para dimensionar el trabajo y organizar UX. El entregable que habilitará la implementación será un mapa de navegación y un inventario de pantallas aprobados, con propósito, contenido, acciones, estados y criterios de aceptación por vista.

## Documentación

- [Roadmap del proyecto](ROADMAP.md) — plan vivo, sujeto a revisión y cambios.
- [Producto](docs/PRODUCT.md)
- [Identidad visual](docs/DESIGN_SYSTEM.md)
- [Arquitectura](docs/ARCHITECTURE.md)
- [Flujo de trabajo](docs/WORKFLOW.md)
- [Calidad](docs/QUALITY.md)
- [Seguridad y privacidad](docs/SECURITY.md)
- [UX de onboarding y perfil](docs/UX_ONBOARDING_PROFILE.md)
- [Preparación para Play Store](docs/PLAY_STORE_CHECKLIST.md)
- [Backend Supabase](supabase/README.md)
- [Guía para agentes](AGENTS.md)

> El README resume el estado general. Las reglas completas y vigentes deben mantenerse en los documentos específicos de producto, diseño, arquitectura y seguridad. Cuando una decisión se apruebe, se deben sincronizar los documentos correspondientes.

## Desarrollo

### Requisitos

- Flutter 3.44.9 stable (Dart 3.12.2), la versión usada para la foundation.
- Android Studio y un emulador o dispositivo Android para ejecutar la app Android.
- Xcode y macOS para compilar y ejecutar iOS.
- No se requiere backend para recorrer la UI de demostración con datos locales; los flujos contra Supabase necesitan un proyecto configurado y las migraciones aplicadas.

### Instalar dependencias

```bash
flutter pub get
```

### Ejecutar la aplicación

```bash
flutter run
```

La aplicación inicia en la bienvenida pública (`/welcome`). Con Supabase configurado o `APP_ENV=production`, el router exige sesión autenticada, elegibilidad 18+ y onboarding completo antes de habilitar los cuatro destinos; en desarrollo sin claves de backend se puede recorrer la UI de demostración con datos locales.

### Configuración local

La foundation usa configuración tipada leída con `--dart-define`:

```bash
flutter run --dart-define=APP_ENV=development
```

Para conectar Supabase y Google Sign-In en desarrollo sin guardar claves en el repositorio, pasá también:

```bash
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=SUPABASE_URL=https://TU_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=TU_PUBLISHABLE_ANON_KEY \
  --dart-define=GOOGLE_WEB_CLIENT_ID=TU_WEB_CLIENT_ID
```

`APP_ENV` acepta `development` (valor por defecto) y `production`. Un valor inválido detiene el arranque con un error de configuración. Las compilaciones de producción deben declarar `APP_ENV=production`.

No se commitean secretos ni archivos de entorno locales. El identificador de aplicación `com.example.libermatch` es un placeholder de desarrollo y debe reemplazarse antes de publicar en las tiendas.

### Verificaciones

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Estas mismas verificaciones se ejecutan en GitHub Actions para Pull Requests y para pushes a `feature/flutter-foundation`. Los pushes directos a `main` no disparan el workflow: el flujo esperado es rama y Pull Request.

## Principios

1. Personas antes que mecánicas de engagement.
2. Afinidad sin propaganda ni confrontación permanente.
3. Privacidad, consentimiento y seguridad desde el diseño.
4. Experiencia móvil diseñada específicamente para móvil.
5. Decisiones documentadas y cambios revisables.
6. Comunidad antes que crecimiento artificial: priorizar conexiones relevantes, confianza y actividad real.

## Contribuir

Antes de implementar, consultar la documentación vigente y trabajar mediante ramas y Pull Requests. No introducir decisiones de producto, diseño o arquitectura sin documentar su motivo y alcance.

# LiberMatch

**Una comunidad para conectar desde lo que nos une.**

LiberMatch es una aplicación móvil de descubrimiento y conexión entre personas con afinidades vinculadas a las ideas de la libertad y el liberalismo en Argentina. Busca facilitar vínculos auténticos —románticos, amistosos o sociales— en un entorno cuidado, confiable y respetuoso.

> La afinidad define el contexto de la comunidad; no convierte cada interacción en un debate político.

## Estado del proyecto

**Etapa:** definición y validación del producto, identidad visual y fundamentos técnicos.  
**Plataformas objetivo:** iOS y Android.  
**Aplicación:** Flutter (foundation técnica iniciada).  
**Backend candidato:** Supabase, sujeto a validación técnica.

La foundation técnica de la aplicación móvil ya comenzó: existe un proyecto Flutter para iOS y Android con Riverpod, GoRouter, tema provisional y CI básico. Todavía no hay autenticación, integración con Supabase, datos reales ni pantallas de producto; las decisiones de UX, alcance del MVP y backend siguen pendientes.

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

La foundation técnica inició las fases 5 y 6, pero no las cierra: la arquitectura todavía debe validarse y la base técnica aún no incluye backend, autenticación ni entornos de producción.

> **Actualización para el equipo:** cuando cambie el estado de una fase, actualizá su estado en `ROADMAP.md` y sincronizá esta tabla y el indicador visual del README en el mismo Pull Request. No se asignan porcentajes internos sin una medición verificable.

### Avances recientes

- **Foundation Flutter:** se creó la base técnica iOS/Android con Riverpod, GoRouter, tema provisional, pruebas y CI. No incluye funcionalidades de producto ni integración con backend.
- **Producto:** evolución de la definición funcional hacia la versión 0.3, con mayor detalle sobre perfiles, objetivos de conexión, privacidad, consentimiento, descubrimiento, verificación y moderación.
- **Privacidad y datos sensibles:** se definieron controles para que la revocación del consentimiento elimine los datos de afinidad y orientación asociados y desactive su visibilidad.
- **Descubrimiento:** se incorporaron criterios explícitos de mayoría de edad, onboarding completo, generación diaria y tratamiento de la zona horaria argentina. La ubicación obligatoria continúa siendo una decisión de producto revisable.
- **Protección de ubicación:** se propone mostrar bandas de distancia en lugar de distancias exactas o incrementos repetidos que puedan facilitar inferencias.
- **Esquema de base de datos:** se está trabajando sobre las migraciones SQL 001, 002 y 003. Todavía no fueron probadas contra una base real; la auditoría conjunta y las pruebas automatizadas de RLS siguen pendientes.
- **Seguridad pendiente:** falta completar, entre otros puntos, tokens y envío de notificaciones push, mensajes no leídos, límites de frecuencia para cambios de ubicación y políticas operativas de revisión y retención de selfies.

Los avances de esquema y seguridad no deben interpretarse como funcionalidades implementadas o validadas en producción. Las decisiones técnicas y de producto siguen sujetas a revisión y pruebas.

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
2. **Conexiones:** consultar los matches y conexiones mutuas.
3. **Mensajes:** acceder a las conversaciones habilitadas después de un match.
4. **Mi espacio:** consultar y gestionar el perfil propio, preferencias y ajustes.

Descubrir debe ser el punto focal. Conexiones, Mensajes y Mi espacio deben conservar acceso claro y consistente sin competir visualmente con la experiencia principal.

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
- [Guía para agentes](AGENTS.md)

> El README resume el estado general. Las reglas completas y vigentes deben mantenerse en los documentos específicos de producto, diseño, arquitectura y seguridad. Cuando una decisión se apruebe, se deben sincronizar los documentos correspondientes.

## Desarrollo

### Requisitos

- Flutter 3.44.9 stable (Dart 3.12.2), la versión usada para la foundation.
- Android Studio y un emulador o dispositivo Android para ejecutar la app Android.
- Xcode y macOS para compilar y ejecutar iOS.
- No se requiere backend para ejecutar la foundation actual.

### Instalar dependencias

```bash
flutter pub get
```

### Ejecutar la aplicación

```bash
flutter run
```

La aplicación inicia en la pantalla provisional de Descubrir y permite navegar entre los cuatro destinos conceptuales. Las pantallas son marcadores de posición; no hay funcionalidades de producto implementadas.

### Configuración local

La foundation usa configuración tipada leída con `--dart-define`:

```bash
flutter run --dart-define=APP_ENV=development
```

`APP_ENV` acepta `development` (valor por defecto) y `production`. Un valor inválido detiene el arranque con un error de configuración. Las compilaciones de producción deben declarar `APP_ENV=production`.

No se commitean secretos ni archivos de entorno locales. El identificador de aplicación `com.example.libermatch` es un placeholder de desarrollo y debe reemplazarse antes de publicar en las tiendas.

### Verificaciones

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Estas mismas verificaciones se ejecutan en GitHub Actions para Pull Requests y para pushes a `feature/flutter-foundation`.

## Principios

1. Personas antes que mecánicas de engagement.
2. Afinidad sin propaganda ni confrontación permanente.
3. Privacidad, consentimiento y seguridad desde el diseño.
4. Experiencia móvil diseñada específicamente para móvil.
5. Decisiones documentadas y cambios revisables.
6. Comunidad antes que crecimiento artificial: priorizar conexiones relevantes, confianza y actividad real.

## Contribuir

Antes de implementar, consultar la documentación vigente y trabajar mediante ramas y Pull Requests. No introducir decisiones de producto, diseño o arquitectura sin documentar su motivo y alcance.

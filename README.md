# LiberMatch

**Una comunidad para conectar desde lo que nos une.**

LiberMatch es una aplicación móvil de descubrimiento y conexión entre personas con afinidades vinculadas a las ideas de la libertad y el liberalismo en Argentina. Busca facilitar vínculos auténticos —románticos, amistosos o sociales— en un entorno cuidado, confiable y respetuoso.

> La afinidad define el contexto de la comunidad; no convierte cada interacción en un debate político.

## Estado del proyecto

**Etapa:** definición y validación del producto, identidad visual y fundamentos técnicos.  
**Plataformas objetivo:** iOS y Android.  
**Aplicación:** Flutter.  
**Backend candidato:** Supabase, sujeto a validación técnica.

La implementación de la aplicación móvil todavía no comenzó. El trabajo actual se concentra en cerrar reglas de producto, revisar el modelo de datos y validar las garantías de privacidad y seguridad antes de avanzar con funcionalidades.

### Progreso del roadmap

![Progreso de LiberMatch: 1 de 12 fases aprobadas; fase 1 en progreso](docs/assets/project-progress.svg)

El indicador muestra la proporción de fases aprobadas sobre las 12 fases del roadmap. No estima el porcentaje de trabajo completado dentro de la fase actual.

### Seguimiento de fases

| Fase | Área | Estado |
|---|---|---|
| 0 | Fundamentos del proyecto | **Aprobada** |
| 1 | Identidad y dirección creativa | **En progreso** |
| 2 | Definición funcional del producto | Pendiente |
| 3 | UX y experiencia de usuario | Pendiente |
| 4 | Diseño UI y prototipo | Pendiente |
| 5 | Arquitectura y planificación técnica | Pendiente |
| 6 | Preparación del entorno y base técnica | Pendiente |
| 7 | Desarrollo del MVP | Pendiente |
| 8 | Integración, pruebas y endurecimiento | Pendiente |
| 9 | Beta cerrada | Pendiente |
| 10 | Preparación para publicación | Pendiente |
| 11 | Lanzamiento y evolución | Pendiente |

**Cómo leer el seguimiento:** los estados se mantienen alineados con `ROADMAP.md`. Una fase solo pasa a **Aprobada** cuando cumple sus criterios de cierre y recibe aprobación; tener tareas iniciadas o documentación parcial no alcanza para cerrarla. El roadmap contiene objetivos, entregables, criterios de aceptación y reglas para modificar el plan.

> **Actualización para el equipo:** cuando cambie el estado de una fase, actualizá su estado en `ROADMAP.md` y sincronizá esta tabla y el indicador visual del README en el mismo Pull Request. No se asignan porcentajes internos sin una medición verificable.

### Avances recientes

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

## Principios

1. Personas antes que mecánicas de engagement.
2. Afinidad sin propaganda ni confrontación permanente.
3. Privacidad, consentimiento y seguridad desde el diseño.
4. Experiencia móvil diseñada específicamente para móvil.
5. Decisiones documentadas y cambios revisables.
6. Comunidad antes que crecimiento artificial: priorizar conexiones relevantes, confianza y actividad real.

## Contribuir

Antes de implementar, consultar la documentación vigente y trabajar mediante ramas y Pull Requests. No introducir decisiones de producto, diseño o arquitectura sin documentar su motivo y alcance.

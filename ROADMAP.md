# Roadmap de LiberMatch

> **Documento vivo — versión inicial.** Este roadmap orienta el trabajo, pero no es un contrato inmutable ni un calendario definitivo. Puede cambiar a medida que aprendamos, validemos hipótesis y aparezcan nuevas necesidades.

## Cómo interpretar este roadmap

El roadmap expresa la dirección de trabajo conocida hoy. No presupone que todas las funcionalidades estén aprobadas ni que las fases deban ejecutarse de forma estrictamente lineal.

- Las fases pueden reordenarse, dividirse, combinarse, ampliarse, reducirse o eliminarse.
- Pueden incorporarse nuevas fases o tareas si la investigación, las pruebas, el feedback o las restricciones técnicas lo justifican.
- Algunas actividades pueden avanzar en paralelo cuando sus dependencias lo permitan.
- El alcance del MVP puede ajustarse antes y durante su definición; todo cambio relevante debe quedar documentado.
- No se fijan fechas artificiales: se priorizan entregables verificables y dependencias resueltas.
- Una fase no se considera aprobada solo porque sus tareas estén escritas o parcialmente implementadas.

Este documento debe revisarse periódicamente y siempre que una decisión importante modifique el alcance, las prioridades, las dependencias o la dirección del producto.

## Estados de seguimiento

| Estado | Significado |
|---|---|
| Pendiente | Todavía no comenzó. |
| En progreso | Se está trabajando activamente. |
| En revisión | El entregable está preparado y espera revisión. |
| Aprobada | Cumplió sus criterios y recibió aprobación. |
| Bloqueada | No puede avanzar por una dependencia o impedimento. |
| Replanteada | Su alcance o enfoque está siendo reconsiderado. |
| Descartada | Se decidió no realizarla; conservar el motivo. |

## Roadmap de trabajo

### Fase 0 — Fundamentos del proyecto
**Estado: Aprobada**

**Objetivo:** establecer una base compartida para producto, diseño, arquitectura, seguridad y colaboración.

**Entregables iniciales:** README, AGENTS.md y documentación de producto, identidad visual, arquitectura, workflow, calidad y seguridad en la carpeta docs.

**Criterio de cierre:** existe una fuente documental inicial, accesible y compartida. Los puntos no decididos están identificados como pendientes o propuestas, no como decisiones aprobadas.

### Fase 1 — Identidad y dirección creativa
**Estado: En progreso**

**Objetivo:** construir una identidad reconocible, original y coherente para LiberMatch.

**Trabajo previsto:** concepto, personalidad, voz y posicionamiento; exploración de logo y símbolo; validación de paleta, tipografías y sistema gráfico; reglas de fotografía, composición, iconografía y movimiento; revisión de accesibilidad y viabilidad en Flutter.

**Punto de partida aprobado:** dirección visual editorial experimental, con intensidad equilibrada.

**Entregables:** identidad visual documentada, recursos de marca aprobados y actualización de docs/DESIGN_SYSTEM.md.

**Criterio de cierre:** la identidad tiene reglas claras y aplicables, revisadas en tamaños y contextos reales. Los elementos exploratorios no son definitivos hasta su aprobación.

### Fase 2 — Definición funcional del producto
**Estado: Pendiente**

**Objetivo:** decidir qué problema resolverá el MVP y qué experiencia mínima debe ofrecer.

**Trabajo previsto:** usuarios objetivo y propuesta de valor; priorización de funcionalidades; intenciones de conexión; descubrimiento, filtros, likes, matches y mensajería; perfiles, privacidad y visibilidad; verificación, bloqueo, reportes y moderación; identificación de supuestos y preguntas abiertas.

**Entregables:** alcance funcional del MVP, historias de usuario, reglas de negocio y criterios de aceptación.

**Criterio de cierre:** el equipo comparte una definición verificable del MVP y sus exclusiones. Las funcionalidades no validadas permanecen pendientes.

### Fase 3 — UX y experiencia de usuario
**Estado: Pendiente**

**Objetivo:** diseñar cómo las personas completan sus tareas y recorren la aplicación.

**Trabajo previsto:** mapa de navegación y arquitectura de información; flujos de registro, onboarding y perfil; descubrimiento, filtros, likes y match; chat y gestión de conexiones; privacidad, verificación, bloqueos y reportes; estados vacíos, carga, error, permisos y recuperación; accesibilidad y usabilidad.

**Entregables:** flujos, wireframes y especificaciones de comportamiento.

**Criterio de cierre:** los flujos principales pueden recorrerse y revisarse sin contradicciones funcionales relevantes.

### Fase 4 — Diseño UI y prototipo
**Estado: Pendiente**

**Objetivo:** convertir la dirección visual y los flujos UX en una interfaz consistente y comprobable.

**Trabajo previsto:** pantallas iOS y Android mobile-first; componentes, patrones, tokens y estados; interacciones y microanimaciones útiles; prototipo navegable; pruebas con personas y registro de observaciones; ajustes de jerarquía, legibilidad y accesibilidad.

**Entregables:** UI acordada, sistema de componentes y prototipo revisado.

**Criterio de cierre:** los recorridos críticos están representados y el diseño fue revisado; los problemas pendientes están registrados.

### Fase 5 — Arquitectura y planificación técnica
**Estado: En progreso**

**Avance actual:** la propuesta de arquitectura está documentada en `docs/ARCHITECTURE.md` y la foundation Flutter implementa las decisiones iniciales de estructura, Riverpod, GoRouter, tema, pruebas y CI. El repositorio incluye un modelo de datos y políticas RLS versionados en `supabase/migrations`. Faltan ADR, contratos definitivos, validación del modelo y de las políticas RLS en un entorno real, entornos y auditoría del backend.

**Objetivo:** transformar los requisitos aprobados en una arquitectura implementable y mantenible.

**Trabajo previsto:** validar Flutter y estructura; elegir navegación, gestión de estado, serialización y dependencias; definir límites entre features y contratos; diseñar datos y relaciones; autenticación, almacenamiento, realtime y notificaciones; RLS, permisos y operaciones sensibles del servidor; entornos, observabilidad y estrategia de errores.

**Entregables:** decisiones de arquitectura, diagramas, contratos, esquema inicial de datos y plan técnico.

**Criterio de cierre:** las decisiones críticas están justificadas y documentadas; los módulos tienen responsabilidades y contratos claros.

### Fase 6 — Preparación del entorno y base técnica
**Estado: En progreso**

**Avance actual:** existe un proyecto Flutter con soporte iOS/Android, bootstrap, Riverpod, GoRouter, tema provisional, pruebas y CI básico, además de integración Supabase en el cliente y esquema SQL/Edge Functions versionados. Faltan configuración de entornos/flavors, verificación de migraciones y RLS en un entorno real, autenticación validada en dispositivos y el resto de los controles de calidad.

**Objetivo:** dejar preparado el entorno de desarrollo y colaboración.

**Trabajo previsto:** crear la aplicación Flutter y su estructura; configurar entornos; preparar Supabase si se confirma; configurar análisis estático, formato y convenciones; CI y verificaciones; ramas, PRs y revisión; configuración local sin exponer secretos.

**Entregables:** repositorio ejecutable, entorno reproducible y controles básicos de calidad.

**Criterio de cierre:** un colaborador puede configurar el proyecto siguiendo la documentación y ejecutar las verificaciones acordadas.

### Fase 7 — Desarrollo del MVP
**Estado: Pendiente**

**Objetivo:** implementar el alcance aprobado por módulos, con integración incremental.

**Áreas previstas, sujetas al alcance final:** autenticación y onboarding; perfil e imágenes; descubrimiento y filtros; likes y matches validados en servidor; chat privado entre participantes autorizados; notificaciones; verificación, bloqueo, reportes y moderación.

**Entregables:** funcionalidades del MVP implementadas, integradas y documentadas.

**Criterio de cierre:** cada módulo cumple sus criterios de aceptación y las funciones críticas no dependen de validaciones inseguras exclusivamente en el cliente.

### Fase 8 — Integración, pruebas y endurecimiento
**Estado: Pendiente**

**Objetivo:** verificar el comportamiento integral y reducir riesgos antes de exponer la aplicación a usuarios externos.

**Trabajo previsto:** pruebas unitarias, de widgets e integración; flujos críticos en dispositivos reales; permisos, RLS y controles de acceso; privacidad y seguridad; rendimiento, conectividad y recuperación de errores; corrección de defectos y regresiones.

**Entregables:** resultados de pruebas, defectos resueltos y evaluación de preparación.

**Criterio de cierre:** los flujos críticos cumplen los criterios definidos y no quedan defectos bloqueantes conocidos sin una decisión explícita.

### Fase 9 — Beta cerrada
**Estado: Pendiente**

**Objetivo:** validar la experiencia con un grupo limitado de usuarios en condiciones cercanas al uso real.

**Trabajo previsto:** criterios y proceso de selección de testers; canal de feedback y soporte; observación de activación, comprensión y uso; revisión de seguridad, reportes y moderación; priorización de ajustes; decisión fundamentada sobre avanzar.

**Entregables:** informe de beta, prioridades de mejora y decisión documentada de salida.

**Criterio de cierre:** los problemas relevantes fueron priorizados y resueltos o aceptados explícitamente.

### Fase 10 — Preparación para publicación
**Estado: Pendiente**

**Objetivo:** preparar la operación, cumplimiento y distribución de la aplicación.

**Trabajo previsto:** revisar términos, política de privacidad y obligaciones legales; auditar permisos y datos recopilados; preparar fichas, capturas y recursos de publicación; configurar producción y monitoreo; checklist de lanzamiento y plan de reversión; confirmar capacidad de soporte y moderación.

**Entregables:** builds de publicación, documentación legal y operativa, fichas de tiendas y checklist aprobado.

**Criterio de cierre:** los requisitos técnicos, operativos y de las tiendas están verificados antes del envío.

### Fase 11 — Lanzamiento y evolución
**Estado: Pendiente**

**Objetivo:** lanzar de forma controlada y evolucionar el producto con evidencia.

**Trabajo previsto:** publicación gradual y monitoreo; estabilidad, errores y métricas; atención de usuarios, reportes y moderación; evaluación de feedback; priorización de mejoras; revisión de seguridad, privacidad y costos.

**Entregables:** seguimiento de lanzamiento, backlog priorizado y ciclos de mejora.

**Criterio de cierre:** fase continua; no tiene un cierre definitivo. Las nuevas iteraciones se incorporan al roadmap.

## Dependencias y ejecución en paralelo

El orden presentado es orientativo. Algunas actividades pueden avanzar en paralelo si sus dependencias lo permiten. Sin embargo, no se debe implementar una funcionalidad sensible o costosa sin requisitos, reglas de negocio y criterios de aceptación suficientemente claros.

Las dependencias reales deben registrarse en las tareas o decisiones correspondientes. Si una fase cambia, revisar qué otras fases quedan afectadas.

## Roles y responsabilidades

- **Project Lead:** coordina prioridades, alcance, decisiones de producto y diseño, revisa integraciones y PRs, y aprueba entregables.
- **Developers y colaboradores:** implementan tareas acordadas, proponen mejoras, prueban sus cambios y mantienen la documentación actualizada.
- **Agentes IA:** pueden asistir en investigación, documentación, implementación y auditoría; no aprueban decisiones ni reemplazan la revisión humana.

## Cómo modificar el roadmap

Cualquier integrante puede proponer un cambio. El Project Lead coordina la priorización y aprobación.

Para un cambio relevante:
1. Describir qué se propone cambiar y por qué.
2. Indicar qué problema, evidencia, feedback o restricción lo motiva.
3. Identificar fases, entregables y decisiones afectados.
4. Evaluar impacto en alcance, seguridad, experiencia, esfuerzo y dependencias.
5. Actualizar este documento y los documentos relacionados.
6. Registrar la decisión y su fecha en el historial de decisiones o en el PR correspondiente.

Los cambios menores de redacción o seguimiento no necesitan un proceso pesado. Los cambios que alteren el MVP, los datos personales, la seguridad, la arquitectura o la identidad aprobada requieren revisión explícita.

## Revisión del documento

Revisar el roadmap al cerrar o replantear una fase; cuando aparezca evidencia que cambie una hipótesis importante; si cambian recursos, equipo, presupuesto o restricciones; antes de comprometer un nuevo alcance del MVP; y durante las revisiones periódicas de planificación.

**Regla principal:** el roadmap debe representar el estado y la dirección reales del proyecto, no obligar al proyecto a seguir un plan que dejó de tener sentido.

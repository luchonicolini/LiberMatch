# Arquitectura técnica

## Estado de decisión

Flutter está elegido para la aplicación móvil iOS/Android. Supabase es el backend candidato para el MVP, pero el diseño de datos, políticas y límites de confianza todavía debe especificarse.

Las librerías y patrones concretos mencionados aquí son opciones para evaluar, no dependencias aprobadas.

## Principios

- Separación clara entre presentación, lógica de negocio y acceso a datos.
- Módulos organizados por funcionalidad.
- Contratos explícitos entre módulos para permitir trabajo paralelo.
- Validaciones y operaciones sensibles en el servidor.
- Seguridad por defecto y mínimo privilegio.
- Testabilidad y observabilidad desde las primeras iteraciones.
- Evitar archivos monolíticos y lógica de negocio en widgets.

## Organización propuesta

La estructura final se definirá después de diseñar los flujos y límites del dominio. Como punto de partida:

```text
lib/
├── main.dart
├── bootstrap/
├── core/
│   ├── theme/
│   ├── router/
│   ├── errors/
│   └── shared_widgets/
├── features/
│   ├── authentication/
│   ├── onboarding/
│   ├── discovery/
│   ├── likes/
│   ├── matches/
│   ├── chat/
│   ├── profile/
│   ├── filters/
│   ├── notifications/
│   └── verification/
└── shared/
```

Cada feature podrá separar presentación, dominio y datos según su complejidad. No crear capas vacías por formalismo.

## Backend candidato: Supabase

Capacidades a evaluar para el MVP:
- Auth para autenticación.
- PostgreSQL para datos relacionales.
- Storage para imágenes y medios.
- Realtime para mensajería y actualizaciones.
- Edge Functions para operaciones confiables del servidor.
- Row Level Security (RLS) para autorización en base de datos.

## Límites de confianza

- La app móvil nunca debe contener la clave service_role.
- El cliente no decide por sí solo si existe un match válido.
- El servidor debe validar la reciprocidad antes de crear o exponer una conversación.
- Los mensajes y datos privados deben estar protegidos por políticas que verifiquen la pertenencia al match.
- Las operaciones sensibles deben ser idempotentes y resistentes a abuso.
- Los secretos deben gestionarse fuera del repositorio.

## Trabajo paralelo

Las features deben exponer contratos acordados: modelos, interfaces, rutas, estados, errores y responsabilidades. Las tareas se integran mediante Pull Requests; no se copian manualmente bloques de código a un archivo central.

## Decisiones pendientes

- Patrón de estado y dependencias.
- Router y estrategia de navegación.
- División definitiva de capas y módulos.
- Modelo de datos y políticas RLS.
- Estrategia de imágenes y almacenamiento.
- Push notifications y proveedor.
- Entornos local, staging y producción.
- Logging, métricas, backups y recuperación.

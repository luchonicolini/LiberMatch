# Arquitectura técnica

## Estado de las decisiones

Este documento define la dirección arquitectónica inicial de LiberMatch. Las decisiones se revisarán mediante ADR cuando exista una razón técnica o de producto concreta para modificarlas.

| Área | Decisión | Estado |
|---|---|---|
| Plataforma | Flutter / Dart para iOS y Android | Elegido |
| Organización | Feature-First | Elegido |
| Separación interna | Presentation / Domain / Data cuando aporte claridad | Elegido como criterio |
| Estado y dependencias | Riverpod | Implementado en la foundation con `flutter_riverpod` 3.5.0 |
| Navegación | GoRouter | Implementado en la foundation con `go_router` 18.1.5; flujos y deep links pendientes |
| Configuración | `APP_ENV` tipado mediante `--dart-define` | Implementado como base; flavors y staging pendientes |
| Tema | Tokens provisionales centralizados para claro/oscuro | Implementado como base; identidad final pendiente |
| Backend | Supabase | Base implementada (`supabase_flutter`, PostgreSQL + RLS, Realtime, migraciones `0001..0006` y Edge Functions `profile-photos`/`delete-account`); pendiente de validación y auditoría en entorno real |
| Serialización | json_serializable; Freezed si los modelos/estados lo justifican | Pendiente de implementación |
| Testing | flutter_test; mocktail cuando se necesiten mocks | Base implementada con `flutter_test`; `mocktail` no se incorporó porque la foundation no lo necesita |
| CI | GitHub Actions | Implementado en `.github/workflows/flutter-ci.yml` para Pull Requests y pushes a `feature/flutter-foundation` |

La selección de una librería no implica que ya esté instalada ni configurada. La columna Estado indica qué se implementó realmente en la foundation.

## 1. Objetivos

La arquitectura debe permitir construir una aplicación móvil mantenible, segura y testeable, con módulos que puedan desarrollarse en paralelo por un equipo pequeño que puede crecer.

Principios:

- **Feature-First:** organizar el código por capacidades del producto, no por carpetas globales que concentren toda la aplicación.
- **Separación de responsabilidades:** presentación, reglas de negocio y acceso a datos no deben mezclarse.
- **Dependencias explícitas:** los módulos se comunican mediante contratos claros.
- **Seguridad por diseño:** el cliente móvil no es una frontera de confianza.
- **Testabilidad:** las reglas de negocio y los estados importantes deben poder probarse sin servicios reales.
- **Simplicidad deliberada:** no crear abstracciones, capas o paquetes sin una necesidad verificable.
- **Consistencia:** seguir convenciones compartidas y documentar cambios que afecten a otros módulos.

## 2. Estructura de carpetas propuesta

La estructura inicial será Feature-First. Se ajustará cuando los flujos y contratos del producto estén definidos.

```text
lib/
├── main.dart
├── bootstrap.dart
├── app/
│   ├── app.dart
│   ├── router/
│   ├── theme/
│   ├── localization/
│   └── configuration/
├── core/
│   ├── errors/
│   ├── logging/
│   ├── network/
│   ├── services/
│   ├── utils/
│   └── validators/
├── shared/
│   ├── widgets/
│   ├── models/
│   ├── extensions/
│   └── helpers/
└── features/
    ├── authentication/
    ├── onboarding/
    ├── profile/
    ├── discovery/
    ├── connections/
    ├── messaging/
    ├── privacy/
    ├── verification/
    ├── safety/
    ├── notifications/
    └── settings/
```

No todas las carpetas tienen que existir desde el primer commit. Se crean a medida que una funcionalidad real las necesita. No se agrega una carpeta `generated/` manualmente: los archivos generados se ubican según las convenciones de las herramientas elegidas y no se editan a mano.

### Estado implementado de la estructura

La foundation creó `lib/main.dart`, `lib/bootstrap.dart`, `lib/app/{app,configuration,router,theme}`, `lib/core/{errors,logging}`, `lib/shared/widgets` y las features `discovery`, `connections`, `messaging` y `profile` con una capa `presentation`. No se crearon carpetas vacías como `core/network`, `core/services`, `core/utils`, `core/validators`, `shared/models`, `shared/extensions` o features sin implementación. Se incorporarán cuando una necesidad real las requiera.

### Organización interna de una feature

Cuando la complejidad lo justifique, una feature podrá organizarse así:

```text
feature_name/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── pages/
    ├── widgets/
    └── state/
```

No se exige crear las tres capas para una pantalla sencilla. La capa Domain contiene reglas y contratos de negocio y no debe depender de Flutter, Supabase ni detalles de UI. Data implementa los contratos y traduce datos externos. Presentation representa estados y recibe acciones del usuario.

## 3. Responsabilidades de los módulos

- **authentication:** sesión, inicio/cierre de sesión y estado de autenticación. No debe decidir permisos de negocio basándose en datos editables por el usuario.
- **onboarding:** recopilación inicial de información y consentimiento necesario para completar el alta.
- **profile:** consulta y edición del perfil propio y representación de perfiles públicos.
- **discovery:** presentación de perfiles elegibles y acciones de interés/pasar, de acuerdo con las reglas aprobadas del producto.
- **connections:** estado y ciclo de vida de conexiones/matches mutuos. La validez final se determina en el servidor.
- **messaging:** conversaciones y mensajes accesibles únicamente a participantes autorizados.
- **privacy:** preferencias, consentimiento, controles y solicitudes relacionadas con los datos personales.
- **verification:** estados y flujos de verificación; no presentar una cuenta como verificada hasta recibir confirmación confiable.
- **safety:** bloqueo, reporte y controles de seguridad comunitaria cuando se definan en el alcance del producto.
- **notifications:** preferencias y recepción de notificaciones; no constituye una fuente de verdad para el estado de una conexión o mensaje.
- **settings:** preferencias generales de la aplicación.

La existencia de un módulo en esta lista no autoriza por sí sola funcionalidades que todavía no estén aprobadas en PRODUCT.md o en el roadmap.

## 4. Estado, dependencias e inyección

Riverpod será la solución inicial para gestión de estado e inyección de dependencias.

Criterios:

- Mantener el estado cerca de la feature que lo utiliza.
- Compartir estado global solo cuando represente una responsabilidad transversal real, como sesión, configuración o tema.
- Evitar que los widgets contengan reglas de negocio o consultas directas al backend.
- Exponer dependencias mediante providers y permitir sustituirlas en pruebas.
- No combinar Riverpod con otro framework de estado sin una ADR que justifique la duplicación.

La foundation usa `flutter_riverpod` 3.5.0 con providers manuales (`Provider`). `appConfigProvider` expone la configuración global y `appRouterProvider` depende de ella. No se incorporó code generation ni otro framework de estado. La convención de providers específicos de cada feature se definirá cuando exista estado de negocio real.

## 5. Navegación

GoRouter será la solución inicial de navegación declarativa.

La navegación conceptual aprobada contempla cuatro áreas principales:

1. Descubrir.
2. Conexiones.
3. Mensajes.
4. Mi espacio.

Las rutas concretas, rutas protegidas, redirecciones de autenticación, deep links y estados de onboarding se definirán junto con el mapa de navegación. La interfaz no debe asumir que ocultar una pantalla equivale a proteger un recurso: el backend también debe autorizar cada operación.

### Estado implementado en el cliente

`go_router` 18.1.5 está integrado con las rutas públicas `/welcome`, `/login` y `/register`, la compuerta de edad `/age-gate`, el onboarding `/onboarding` y un `StatefulShellRoute.indexedStack` con cuatro destinos nombrados: `/discovery`, `/likes`, `/messaging` y `/profile`. El router inicia en `/welcome` y, cuando el auth gate está activo, redirige según autenticación, mayoría de edad (+18) y onboarding completo en `accessControllerProvider`. El gate se activa con configuración Supabase o `APP_ENV=production`. Esta guarda de navegación es únicamente de UX y no reemplaza la autorización ni el control de edad en servidor (`docs/SECURITY.md`). Deep links externos y validación end-to-end del onboarding contra backend siguen pendientes.

## 6. Backend y acceso a datos

Supabase es el backend elegido para el MVP. El repositorio contiene una base implementada para el cliente y el esquema SQL, pero la selección definitiva para datos reales depende de validar el modelo de datos, los requisitos de privacidad, las políticas de acceso, las operaciones sensibles y las pruebas de RLS en un entorno real.

Capacidades utilizadas:

- **Auth:** autenticación y gestión de sesiones.
- **PostgreSQL:** persistencia relacional.
- **Storage:** almacenamiento privado de imágenes y otros medios.
- **Realtime:** actualizaciones en tiempo real cuando sean necesarias.
- **Edge Functions u otro servicio confiable:** operaciones que no deben quedar bajo control del cliente.
- **Row Level Security (RLS):** autorización a nivel de filas en la base de datos.

La capa Data encapsula el SDK y las consultas. Presentation no accede directamente a tablas ni contiene lógica de autorización.

### Límites de confianza y seguridad

- Nunca incluir claves `service_role` ni secretos privilegiados en la aplicación móvil.
- El cliente no puede crear ni declarar por sí solo un match válido.
- La reciprocidad y las condiciones para habilitar una conversación deben validarse en el servidor.
- Cada lectura y escritura de datos privados debe estar protegida por políticas de autorización específicas.
- Activar RLS en todas las tablas expuestas y diseñar políticas según el modelo real de acceso; no usar una política genérica para todas las tablas.
- No usar metadatos editables por el usuario como fuente de autorización.
- Las funciones privilegiadas deben minimizarse, revisarse y protegerse explícitamente.
- Las operaciones sensibles deben contemplar idempotencia, abuso, límites de frecuencia y manejo seguro de errores.
- Los secretos y archivos de entorno locales no deben subirse al repositorio.

Las opiniones políticas y otros datos personales sensibles requieren minimización, consentimiento explícito cuando corresponda, acceso restringido y mecanismos claros de revocación. La arquitectura debe facilitar esos controles; los detalles se definen en SECURITY.md y en el modelo de datos.

## 7. Configuración y entornos

La aplicación debe poder distinguir configuración local, staging y producción sin incluir secretos en el código.

- Usar configuración tipada y validada al iniciar la aplicación.
- Fallar de forma clara si falta una configuración obligatoria.
- Mantener credenciales fuera del control de versiones.
- No reutilizar datos reales de usuarios en entornos de prueba.
- Documentar cómo configurar cada entorno antes de habilitar integraciones reales.

La estrategia final de flavors, archivos de configuración y gestión de secretos se cerrará durante la foundation.

### Estado en la foundation

`AppConfig` valida `APP_ENV` al iniciar (`development` por defecto y `production` como alternativa). La configuración se inyecta con `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`) y `bootstrap` la pasa a Riverpod. No hay archivos `.env` ni secretos en el repositorio, y todavía no existen flavors ni configuración de staging. En producción, `bootstrap` exige Supabase configurado y falla si faltan las variables obligatorias.

## 8. Diseño visual

Los componentes compartidos deben seguir los fundamentos documentados en DESIGN_SYSTEM.md. Las features consumen tokens y componentes del sistema visual en lugar de definir estilos globales por su cuenta.

La arquitectura no debe imponer una estética de plantillas ni convertir el sistema visual en una colección rígida que impida la dirección editorial experimental de LiberMatch. Los componentes se extraen cuando existe un patrón real y consistente.

## 9. Estrategia de pruebas

La base será `flutter_test`. Se utilizarán mocks o fakes, incluyendo mocktail cuando aporte valor.

- **Unit tests:** reglas de dominio, validaciones, transformaciones y casos de uso.
- **Widget tests:** estados, interacciones y accesibilidad de componentes.
- **Integration tests:** flujos críticos entre módulos y servicios.
- **Backend/security tests:** políticas RLS, permisos, operaciones privilegiadas y aislamiento entre usuarios antes de habilitar datos reales.

Las pruebas deben cubrir, como mínimo, autorización y privacidad, reciprocidad de conexiones, acceso a conversaciones, estados de error y ausencia de datos. No se considera validada una política de seguridad solo porque la UI oculte una acción.

### Estado en la foundation

Se agregaron pruebas con `flutter_test` para validación de configuración, bootstrap, navegación entre los cuatro destinos, shell de la aplicación y contraste del tema. No se agregó `mocktail` porque esta etapa no necesita mocks. Las pruebas de integración, RLS y backend siguen pendientes.

## 10. Calidad y automatización

GitHub Actions está configurado en `.github/workflows/flutter-ci.yml` para Pull Requests y pushes a `feature/flutter-foundation`. Con Flutter 3.44.9 stable ejecuta:

- `flutter pub get`
- `dart format --set-exit-if-changed .`
- `flutter analyze`
- `flutter test`

No hay workflows de despliegue ni publicación. Los comandos deben mantenerse alineados con la versión de Flutter/Dart fijada por el proyecto.

## 11. Trabajo en equipo y contratos

- Cada feature debe tener responsabilidades y límites claros.
- Antes de trabajar en paralelo sobre una integración, acordar modelos, interfaces, estados, errores y rutas.
- Evitar que varias personas editen simultáneamente archivos centrales como router, bootstrap o configuración sin coordinación.
- Integrar cambios mediante Pull Requests y revisar efectos sobre arquitectura, seguridad, UX y documentación.
- Las decisiones que cambien contratos compartidos deben comunicarse y registrarse.

## 12. Dependencias previstas

| Necesidad | Opción inicial | Estado en la foundation |
|---|---|---|
| Estado e inyección | Riverpod | Implementado: `flutter_riverpod` 3.5.0 |
| Navegación | GoRouter | Implementado: `go_router` 18.1.5 |
| Configuración | `--dart-define` + `AppConfig` tipado | Implementado (`APP_ENV`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`); flavors pendientes |
| Backend | Supabase Flutter SDK | Implementado: `supabase_flutter` 2.18.3 + migraciones SQL (`0001..0006`) + Edge Functions `profile-photos` y `delete-account` |
| Inicio de sesión federado | Google Sign-In | Implementado: `google_sign_in` 7.2.0 para MVP Android |
| Selección de fotos | Image Picker | Implementado: `image_picker` 1.2.4 con subida privada y limpieza EXIF en servidor |
| Serialización | json_serializable | Pendiente |
| Modelos/estados inmutables | Freezed | Pendiente; incorporar solo si reduce complejidad |
| Pruebas | flutter_test / mocktail | `flutter_test` implementado; `mocktail` no incorporado |
| Calidad continua | GitHub Actions | Implementado para la foundation |

Las versiones deben ser compatibles, estar fijadas mediante el lockfile y revisarse antes de agregar o actualizar dependencias. No se agregan paquetes por preferencia personal sin explicar el problema que resuelven.

## 13. Registro de decisiones (ADR)

Las decisiones con impacto duradero deben documentarse en ADR cuando afecten, por ejemplo, al backend, autenticación, privacidad, estructura de módulos, navegación o contratos entre features.

Cada ADR debe incluir contexto, decisión, alternativas consideradas, consecuencias y estado (propuesta, aceptada o reemplazada). Una ADR aceptada prevalece sobre notas antiguas de propuestas, y este documento debe mantenerse sincronizado.

## 14. Criterios para considerar lista la foundation

La foundation se considerará lista cuando:

- La estructura inicial de Flutter esté creada y documentada.
- Riverpod y GoRouter estén integrados con convenciones claras.
- Bootstrap y configuración de entornos funcionen.
- Exista un sistema visual base conectado a DESIGN_SYSTEM.md.
- El análisis estático y las pruebas automatizadas se ejecuten correctamente.
- Haya una estrategia documentada para configuración y secretos.
- Los límites de acceso al backend estén definidos antes de conectar datos reales.
- Un desarrollador nuevo pueda ejecutar el proyecto siguiendo instrucciones del repositorio.

### Estado actual (foundation)

Cumplidos en esta etapa: estructura Flutter, integración de Riverpod y GoRouter, bootstrap con configuración validada, tema provisional centralizado, análisis estático, pruebas, CI y una base de backend Supabase versionada.

Pendientes para cerrar la foundation: validar la arquitectura con ADR y contratos definitivos, definir entornos staging/producción y flavors si hacen falta, aplicar y probar las migraciones y políticas RLS en un entorno real, revisar las Edge Functions y verificar la ejecución en dispositivos o simuladores iOS y Android.

Este documento describe la dirección arquitectónica y el estado real de lo implementado. No afirma que las integraciones pendientes ya existan.

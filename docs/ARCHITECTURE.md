# Arquitectura técnica

## Estado de las decisiones

Este documento define la dirección arquitectónica inicial de LiberMatch. Las decisiones se revisarán mediante ADR cuando exista una razón técnica o de producto concreta para modificarlas.

| Área | Decisión | Estado |
|---|---|---|
| Plataforma | Flutter / Dart para iOS y Android | Elegido |
| Organización | Feature-First | Elegido |
| Separación interna | Presentation / Domain / Data cuando aporte claridad | Elegido como criterio |
| Estado y dependencias | Riverpod | Elegido para la foundation; validar versión y APIs al implementarlo |
| Navegación | GoRouter | Elegido para la foundation; validar flujos y deep links |
| Backend | Supabase | Candidato preferido para el MVP; sujeto a validación del modelo y seguridad |
| Serialización | json_serializable; Freezed si los modelos/estados lo justifican | Pendiente de implementación |
| Testing | flutter_test; mocktail cuando se necesiten mocks | Elegido como base |
| CI | GitHub Actions | Propuesta para la foundation |

La selección de una librería no implica que ya esté instalada ni configurada en el repositorio.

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

La estructura concreta de providers y convenciones de nomenclatura se definirá durante la foundation, con las versiones estables compatibles con el SDK de Flutter del proyecto.

## 5. Navegación

GoRouter será la solución inicial de navegación declarativa.

La navegación conceptual aprobada contempla cuatro áreas principales:

1. Descubrir.
2. Conexiones.
3. Mensajes.
4. Mi espacio.

Las rutas concretas, rutas protegidas, redirecciones de autenticación, deep links y estados de onboarding se definirán junto con el mapa de navegación. La interfaz no debe asumir que ocultar una pantalla equivale a proteger un recurso: el backend también debe autorizar cada operación.

## 6. Backend y acceso a datos

Supabase es el backend candidato preferido para el MVP. La selección definitiva depende de validar el modelo de datos, los requisitos de privacidad, las políticas de acceso y las operaciones sensibles.

Capacidades previstas para evaluar:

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

## 10. Calidad y automatización

Se propone GitHub Actions para automatizar en Pull Requests:

- `dart format --set-exit-if-changed .`
- `flutter analyze`
- `flutter test`

Los comandos definitivos deben coincidir con la versión de Flutter/Dart fijada por el proyecto. Los checks se incorporarán cuando la foundation esté preparada; este documento no afirma que el pipeline ya exista.

## 11. Trabajo en equipo y contratos

- Cada feature debe tener responsabilidades y límites claros.
- Antes de trabajar en paralelo sobre una integración, acordar modelos, interfaces, estados, errores y rutas.
- Evitar que varias personas editen simultáneamente archivos centrales como router, bootstrap o configuración sin coordinación.
- Integrar cambios mediante Pull Requests y revisar efectos sobre arquitectura, seguridad, UX y documentación.
- Las decisiones que cambien contratos compartidos deben comunicarse y registrarse.

## 12. Dependencias previstas

| Necesidad | Opción inicial | Criterio |
|---|---|---|
| Estado e inyección | Riverpod | Solución inicial elegida |
| Navegación | GoRouter | Solución inicial elegida |
| Backend | Supabase Flutter SDK | Tras validar backend y configuración |
| Serialización | json_serializable | Si se necesitan modelos generados |
| Modelos/estados inmutables | Freezed | Incorporar solo si reduce complejidad |
| Pruebas | flutter_test / mocktail | Base de pruebas |
| Calidad continua | GitHub Actions | Incorporar en la foundation |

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

Este documento describe la dirección arquitectónica. No afirma que estas tareas o integraciones ya estén implementadas.

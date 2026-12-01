# Definición de producto

## Visión

LiberMatch busca facilitar conexiones auténticas entre personas que comparten una afinidad general con las ideas de la libertad y el liberalismo, comenzando por Argentina.

La propuesta no es crear un espacio de debate partidario ni una red de propaganda. La afinidad funciona como contexto de comunidad y punto de partida; las relaciones y conversaciones deben centrarse en las personas.

## Necesidad

En aplicaciones generalistas, algunas personas experimentan fricción al descubrir tarde diferencias importantes de valores o visión de vida. LiberMatch busca reducir esa fricción reuniendo a una comunidad con un contexto de afinidad compartido.

## Tipos de conexión

La aplicación contempla tanto vínculos románticos como amistades y otras formas de conocer personas. Las intenciones consideradas para el perfil son:

- Relación seria.
- Algo casual.
- Amistad.
- Conocer personas.
- Todavía no lo sé.

Se contempla permitir más de una intención. La taxonomía y sus reglas definitivas deberán validarse durante el diseño funcional.

## Experiencia principal

- Crear una cuenta y completar un perfil personal.
- Descubrir perfiles de otras personas.
- Expresar interés o pasar un perfil.
- Crear un match cuando el interés sea mutuo.
- Habilitar conversación privada después del match.
- Gestionar preferencias, privacidad, bloqueos y reportes.

La interacción debe ser familiar y clara, pero la estructura visual y los detalles de experiencia deben ser propios de LiberMatch. No se busca copiar pantallas, composición, iconografía ni flujos propietarios de otras aplicaciones.

## Bienvenida pública y demostración previa al registro

**Decisión de producto:** LiberMatch será una plataforma exclusiva para personas mayores de 18 años. La experiencia pública previa al registro no dará acceso a perfiles ni contenido personal de miembros reales.

El recorrido inicial previsto es:

1. **Bienvenida pública:** explicar qué es LiberMatch, su propósito y cómo funciona.
2. **Demostración controlada:** permitir explorar una muestra de la experiencia Descubrir con perfiles, nombres, fotografías y datos completamente ficticios o recursos visuales debidamente licenciados. La interfaz debe identificar claramente que se trata de contenido de demostración.
3. **Registro e inicio de sesión:** ofrecer crear una cuenta o acceder a una cuenta existente cuando la persona quiera incorporarse.
4. **Control de edad:** solicitar fecha de nacimiento y comprobar la elegibilidad antes de habilitar la creación del perfil y cualquier función de la comunidad.
5. **Creación del perfil:** completar los datos necesarios y revisar permisos y preferencias.
6. **Acceso a Descubrir:** habilitar la experiencia real una vez cumplidos los requisitos de acceso (autenticación, mayoría de edad 18+ y onboarding completo).

La demostración pública no permitirá:
- Ver fotografías, perfiles ni otra información de miembros reales.
- Expresar interés sobre perfiles reales, generar matches ni enviar mensajes.
- Consultar la ubicación de miembros o buscar personas.
- Eludir el control de edad mediante rutas alternativas o enlaces profundos.

La demostración podrá incluir interacciones locales y reversibles —por ejemplo, avanzar entre perfiles ficticios o explorar intenciones de conexión— sin crear acciones, cuentas ni datos de comunidad en el backend.

La ubicación no es requisito para visitar la bienvenida, ver la demostración ni crear una cuenta. Para la experiencia de descubrimiento, la obligatoriedad de ubicación continúa siendo una decisión de producto revisable; cuando se utilice, se podrá ofrecer permiso de ubicación del dispositivo o selección manual de ciudad/localidad, explicando la finalidad antes de solicitar permisos y mostrando únicamente **bandas de distancia aproximadas** (nunca distancias exactas ni incrementos repetidos que faciliten triangulación).

El flujo y sus pantallas deben validarse durante UX/UI. Los mecanismos definitivos de verificación de edad, proveedores, umbrales de confianza, tratamiento de excepciones y apelaciones siguen sujetos a especificación y revisión legal.

## Privacidad, consentimiento y criterios de Descubrimiento

- **Datos sensibles y revocación:** la afinidad u orientación política requiere minimización estricta y consentimiento explícito. La revocación del consentimiento elimina los datos de afinidad y orientación asociados y desactiva de inmediato su visibilidad.
- **Acceso a Descubrimiento:** requiere mayoría de edad (18+), onboarding completo y sesión autenticada válida.
- **Generación diaria y zona horaria:** la selección diaria de Descubrimiento contempla generación diaria con tratamiento consistente de la zona horaria argentina (`America/Argentina/Buenos_Aires`).
- **Nomenclatura de navegación:** los cuatro destinos conceptuales son **Descubrir** (`/discovery`), **Conexiones** (`/connections`), **Mensajes** (`/messaging`) y **Mi espacio** (ruta técnica actual `/profile`, carpeta `profile`, pendiente de unificación de nomenclatura si UX lo requiere).

## Programa de comunidad: Mujeres Fundadoras y Founder Gold

Se define **Mujeres Fundadoras**, un programa de lanzamiento para las primeras 100 mujeres de la comunidad inicial, bajo una dirección de **comunidad fundadora** (no un club VIP ni una promoción basada únicamente en registros).

El reconocimiento visual asociado es **Founder Gold**, un sello editorial dorado con las siguientes reglas de producto:
- Su exhibición es opcional y está desactivada por defecto.
- No representa verificación de identidad.
- No otorga prioridad en descubrimiento, likes ni matches.
- No se puede comprar ni transferir.

Los criterios operativos, plataforma del espacio privado, moderación y condiciones finales del programa siguen pendientes de cierre antes de su implementación.

## Confianza y autenticidad

Se considera importante reducir perfiles falsos, bots, suplantación y troleo. Se explorarán mecanismos como verificación telefónica y verificación de identidad mediante selfie o proveedor especializado.

La verificación telefónica no equivale a verificar identidad. Los métodos, niveles de confianza, revisión humana, apelaciones y retención de datos siguen pendientes de especificación.

## No objetivos iniciales

- No ser una plataforma de debate político.
- No convertirse en un canal de propaganda partidaria.
- No mostrar porcentajes o puntuaciones de compatibilidad ideológica.
- No habilitar chat privado antes de un match mutuo.
- No lanzar una versión web como parte del primer alcance móvil.
- No exponer perfiles ni fotografías de miembros reales a visitantes no autenticados.

## Plataformas

Aplicación móvil para iOS y Android. Flutter es la tecnología elegida para el cliente.

## Preguntas abiertas

- Proveedor, método y nivel de garantía de la verificación de edad; manejo de falsos positivos, apelaciones y excepciones.
- Alcance geográfico del lanzamiento inicial y obligatoriedad final de ubicación en Descubrimiento.
- Campos definitivos del perfil y datos estrictamente necesarios.
- Reglas de descubrimiento, filtros, likes y límites diarios.
- Verificación de identidad, reportes, bloqueos, retención de selfies y apelaciones.
- Condiciones operativas del programa Mujeres Fundadoras.
- Modelo de negocio y límites de uso.
- Métricas de éxito y criterios para el MVP.

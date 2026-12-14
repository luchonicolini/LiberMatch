# LiberMatch — Criterios de Aceptación

Toda funcionalidad debe contar con criterios de aceptación objetivos antes de considerarse terminada.

---

### Registro con correo electrónico

**Historia de usuario**

Como usuario nuevo, quiero registrarme con mi correo y contraseña para crear una cuenta en LiberMatch y verificar mi correo antes de acceder a la comunidad.

**Precondiciones**

- El usuario se encuentra en estado `unauthenticated`.

**Comportamiento esperado**

- La pantalla valida formato de correo y requisitos de contraseña antes de enviar.
- Al enviar credenciales válidas, se muestra estado de carga y se evitan envíos duplicados.
- Cuando Supabase requiere confirmación de correo (sin sesión devuelta), la app navega a una pantalla dedicada de confirmación pendiente (`Pending Implementation`).

**Escenarios alternativos**

- Correo inválido o contraseña débil muestran errores de validación en línea.
- Cancelar o volver a Bienvenida/Ingresar no provoca errores.

**Escenarios de error**

- Fallos de red o de Supabase muestran un mensaje claro y reintentable.

**Requisitos de seguridad**

- Un usuario sin sesión activa nunca es tratado como autenticado ni accede a `/discovery` u `/onboarding`.

**Pruebas**

- `test/features/authentication/register_page_test.dart`
- `maestro/authentication/email_registration.yaml` (especificación; pendiente de ejecución)

**Criterios de aceptación**

- [ ] Campos obligatorios y formatos de correo/contraseña validados.
- [ ] El estado de carga deshabilita envíos duplicados.
- [ ] Pantalla de confirmación pendiente cuando no hay sesión (`Pending Implementation`).
- [ ] Usuario no confirmado no accede a rutas autenticadas.

---

### Inicio de sesión con correo electrónico

**Historia de usuario**

Como usuario recurrente, quiero ingresar con mi correo y contraseña para retomar mi cuenta en el estado exacto donde la dejé.

**Precondiciones**

- El usuario se encuentra en estado `unauthenticated`.

**Comportamiento esperado**

- Credenciales válidas autentican al usuario y navegan según el estado real de la cuenta (compuerta de edad, onboarding o Descubrir).
- El estado de carga evita envíos duplicados.

**Escenarios alternativos**

- Cuenta sin confirmar recibe guía clara para confirmar su correo (`Pending Implementation`).

**Escenarios de error**

- Credenciales inválidas o fallos de red muestran mensajes comprensibles y no técnicos.

**Requisitos de seguridad**

- Sin credenciales hardcodeadas ni éxitos simulados en producción.

**Pruebas**

- `test/features/authentication/login_page_test.dart`
- `maestro/authentication/email_login.yaml` (especificación; pendiente de ejecución)

**Criterios de aceptación**

- [ ] Credenciales válidas navegan según estado real de perfil y elegibilidad.
- [ ] Credenciales inválidas muestran errores comprensibles.
- [ ] El estado de carga evita envíos duplicados.

---

### Autenticación con Google

**Historia de usuario**

Como usuario, quiero continuar con Google para iniciar sesión o crear una cuenta rápidamente sin contraseña separada.

**Precondiciones**

- El usuario se encuentra en estado `unauthenticated`.

**Comportamiento esperado**

- Al tocar **Ingresar con Google** se inicia el flujo OAuth.
- Usuarios nuevos pasan a elegibilidad 18+ / onboarding.
- Usuarios existentes con perfil incompleto retoman onboarding.
- Usuarios existentes con perfil completo y 18+ ingresan a Descubrir (`/discovery`).

**Escenarios alternativos**

- Cancelar el flujo OAuth devuelve al usuario limpiamente a la pantalla anterior.

**Escenarios de error**

- Fallos de OAuth o red muestran un mensaje de error comprensible.

**Requisitos de seguridad**

- Sin secretos OAuth en el cliente; la navegación post-auth consulta el estado real del perfil en backend.

**Pruebas**

- `test/app/router/app_router_test.dart`
- `maestro/authentication/google_auth.yaml` (especificación; pendiente de ejecución)

**Criterios de aceptación**

- [ ] La cancelación devuelve a un estado coherente sin error.
- [ ] Usuarios existentes completos ingresan a Descubrir, no a registro/onboarding.
- [ ] Usuarios nuevos/incompletos siguen el recorrido de onboarding correspondiente.

## Presentación de perfiles en beta

- Los perfiles ficticios muestran una etiqueta de prueba en lugar de insignias de confianza.
- En Likes la cruz permite pasar y el corazón permite conectar.
- Mi espacio solo indica «Perfil completo» cuando se cumplen todos los criterios de progreso. La pausa de visibilidad tiene prioridad.
- Al entrar al chat se oculta la barra de navegación principal y al volver se recupera la pantalla anterior.

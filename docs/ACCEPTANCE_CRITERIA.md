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
- Cuando Supabase requiere confirmación de correo (sin sesión devuelta), la app navega a la pantalla dedicada de confirmación pendiente (ACC-03).
- Cada campo conserva una etiqueta visible al escribir y los errores de envío se muestran en línea.
- El pie ofrece “¿Ya tenés cuenta? Ingresá” además de la acción del encabezado.

**Escenarios alternativos**

- Correo inválido o contraseña débil muestran errores de validación en línea.
- Cancelar o volver a Bienvenida/Ingresar no provoca errores.

**Escenarios de error**

- Fallos de red o de Supabase muestran un mensaje claro y reintentable.

**Requisitos de seguridad**

- Un usuario sin sesión activa nunca es tratado como autenticado ni accede a `/discovery` u `/onboarding`.

**Pruebas**

- `test/features/authentication/register_page_test.dart`
- `test/features/authentication/password_strength_test.dart`
- `test/features/authentication/password_strength_meter_test.dart`
- `maestro/authentication/email_registration.yaml` (especificación; pendiente de ejecución)

**Criterios de aceptación**

- [ ] Campos obligatorios y formatos de correo/contraseña validados.
- [ ] El estado de carga deshabilita envíos duplicados.
- [ ] El medidor de seguridad es informativo y no bloquea una contraseña válida de 8 caracteres.
- [ ] Las animaciones respetan la preferencia de movimiento reducido y no impiden enviar el formulario.
- [ ] El indicador de progreso avanza de forma secuencial (correo, contraseña/confirmación y términos) sin marcar pasos posteriores si falta uno anterior.
- [ ] Cada campo conserva una etiqueta visible y los errores de envío aparecen en línea.
- [ ] La pantalla de confirmación pendiente muestra el correo destino y las instrucciones para encontrarlo.
- [ ] Usuario no confirmado no accede a rutas autenticadas.

---

### Confirmación de correo

**Historia de usuario**

Como usuario que acaba de registrarse, quiero saber con claridad a qué correo se envió el enlace y poder volver atrás si me equivoqué, para activar mi cuenta sin quedar atrapado en la espera.

**Precondiciones**

- El usuario se encuentra en estado `emailConfirmationPending`.
- La cuenta existe pero todavía no tiene sesión activa.

**Comportamiento esperado**

- La pantalla muestra el correo destino y explica dónde buscar el mensaje (bandeja de entrada, spam, promociones o actualizaciones).
- Aclara que el enlace es personal y vence, y que la app se actualiza sola al confirmarlo.
- Permite reenviar el correo con estado de carga y una espera visible de 60 segundos.
- Permite verificar si la confirmación ya llegó y muestra un mensaje en línea con el resultado.
- La flecha de volver, “Cambiar correo” y “Volver a ingresar” salen del estado pendiente y navegan a Ingresar o Registro.

**Escenarios alternativos**

- Si el correo es incorrecto, “Cambiar correo” cierra la sesión pendiente y vuelve a Registro.
- Si el enlace expiró, se puede reenviar desde la misma pantalla.

**Escenarios de error**

- Fallos de red al reenviar o verificar muestran un mensaje en línea recuperable sin bloquear la pantalla.
- Un fallo de red al cerrar la sesión no impide volver: el estado local se limpia igualmente.

**Requisitos de seguridad**

- La pantalla no revela información de otras cuentas ni permite entrar sin confirmar.
- El reenvío y la verificación usan el backend; no se simulan éxitos.

**Pruebas**

- `test/features/authentication/email_confirmation_page_test.dart`
- `test/features/authentication/auth_lifecycle_test.dart`

**Criterios de aceptación**

- [ ] Correo destino visible y pasos para encontrarlo.
- [ ] Reenvío con carga, mensaje de resultado y espera de 60 s.
- [ ] Verificación de confirmación con resultado en línea.
- [ ] Volver, cambiar correo y volver a ingresar funcionan desde la pantalla.
- [ ] Movimiento reducido y 200 % de texto sin desbordes.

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
- [ ] El formulario de correo y contraseña es el camino principal; Google aparece como opción secundaria debajo del divisor “o continuá con”.
- [ ] Los campos muestran etiqueta visible, validación en línea, mostrar/ocultar contraseña y recuperación de acceso.
- [ ] La pantalla respeta movimiento reducido y 200 % de texto sin desbordes.

---

### Recuperación de acceso

**Historia de usuario**

Como usuario que olvidó su contraseña, quiero solicitar un enlace de recuperación para volver a entrar sin exponer si mi correo está registrado.

**Precondiciones**

- El usuario se encuentra en estado `unauthenticated`.

**Comportamiento esperado**

- La pantalla valida el formato del correo y evita envíos duplicados mientras carga.
- Al enviar, muestra un aviso modal detallado con el correo ingresado, instrucciones para revisar la bandeja de entrada y spam/promociones, vigencia y privacidad del enlace, y acciones para cerrar o volver al inicio de sesión.
- El botón de volver regresa a Ingresar, incluso si la pantalla se abrió por deep link.

**Escenarios alternativos**

- Un correo sin cuenta recibe la misma confirmación genérica (sin enumeración de cuentas).

**Escenarios de error**

- Fallos de red muestran un mensaje recuperable en línea sin bloquear el formulario.

**Requisitos de seguridad**

- La respuesta no revela si el correo existe.
- El enlace de recuperación se envía por el backend; la app no simula el envío cuando no está conectada.

**Pruebas**

- `test/features/authentication/forgot_password_page_test.dart`
- `test/app/router/app_router_test.dart`

**Criterios de aceptación**

- [ ] Validación de correo y estado de carga sin envíos duplicados.
- [ ] Aviso modal de envío con correo destino, revisión de spam, vigencia/privacidad del enlace y acciones de cierre o vuelta a Ingresar.
- [ ] Confirmación genérica que no revela existencia de la cuenta.
- [ ] Error de red recuperable en línea.
- [ ] Volver regresa a Ingresar desde el botón y desde el estado de éxito.
- [ ] Movimiento reducido y 200 % de texto sin desbordes.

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

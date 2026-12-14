# LiberMatch — Especificación de Flujos de Usuario

Este documento define el comportamiento esperado de los recorridos de usuario en LiberMatch. Los estados o comportamientos aún no implementados en código se marcan explícitamente como **`Pending Implementation`**.

## 1. Modelo de estados de autenticación

La aplicación debe modelar los estados de autenticación y acceso de forma explícita:

- `unauthenticated`: Sin sesión activa en Supabase. Acceso a Bienvenida, Demostración, Ingresar, Crear cuenta y Recuperar contraseña.
- `authenticating` (`Pending Implementation` como estado explícito global): Solicitud de autenticación en curso; debe evitar envíos duplicados.
- `emailConfirmationPending` (`Pending Implementation`): Cuenta creada en Supabase sin sesión activa porque requiere confirmación de correo. El usuario **no** está autenticado.
- `authenticated`: Sesión válida y activa en Supabase.
- `ageEligibilityPending`: Usuario autenticado que aún no completó o superó la compuerta de edad 18+.
- `profileIncomplete` / `eligibleForOnboarding`: Usuario autenticado y mayor de 18 años con onboarding pendiente.
- `eligibleForDiscovery`: Usuario autenticado, mayor de 18 años y con onboarding completo.
- `accountRestricted` (`Pending Implementation`): Cuenta suspendida, menor de 18 años o bloqueada de funciones de comunidad.
- `authenticationError` (`Pending Implementation` como estado explícito): Fallo de autenticación con mensaje accionable para el usuario.

## 2. Flujo de registro con correo electrónico

1. El usuario abre **Crear cuenta** desde Bienvenida o Ingresar.
2. Ingresa correo electrónico y contraseña.
3. Se ejecuta la validación en cliente (campos obligatorios, formato de correo, requisitos de contraseña).
4. Supabase crea la cuenta.
5. La aplicación verifica si se devolvió una sesión activa (`Pending Implementation`).
6. Si requiere confirmación de correo y no hay sesión activa, pasa a `emailConfirmationPending` y muestra una pantalla dedicada (`Pending Implementation`).
7. Se explica que debe revisar su bandeja de entrada y se ofrece reenviar el correo de confirmación cuando esté soportado (`Pending Implementation`).
8. Manejar enlaces inválidos o expirados con guía clara de recuperación (`Pending Implementation`).
9. Reverificar el estado de autenticación tras confirmar y continuar a `ageEligibilityPending` / `eligibleForOnboarding`.

> **Regla:** La aplicación nunca debe asumir silenciosamente que el registro equivale a un usuario autenticado.

## 3. Flujo de autenticación con Google

1. El usuario selecciona **Ingresar con Google** (o equivalente en registro).
2. Se inicia el flujo OAuth nativo o soportado.
3. El usuario autentica o cancela:
   - Si cancela, vuelve limpiamente a la pantalla anterior sin error.
   - Si falla, muestra un error comprensible.
4. La aplicación recibe y valida la sesión en Supabase y consulta el estado del perfil en el backend.
5. Según el estado real de la cuenta:
   - Usuario nuevo → `ageEligibilityPending` / `eligibleForOnboarding`.
   - Usuario existente con perfil incompleto → retoma onboarding.
   - Usuario existente con perfil completo y 18+ → `eligibleForDiscovery` (`/discovery`).
   - Cuenta restringida → `accountRestricted` (`Pending Implementation`).

> **Regla:** Ingresar y Crear cuenta no deben producir navegación contradictoria; el destino post-autenticación siempre depende del estado real de la cuenta.

## 4. Flujos adicionales

- **Recuperación de contraseña:** Solicitar correo de restablecimiento sin filtrar existencia de cuenta; manejar enlaces inválidos/expirados.
- **Cierre de sesión:** Limpiar sesión y estado local y volver a Bienvenida (`unauthenticated`).
- **Eliminación de cuenta:** Requerir confirmación explícita; eliminar/anonimizar datos en backend; cerrar sesión.
- **Persistencia de onboarding:** Guardar progreso para retomar donde se dejó.
- **Permisos y fallos de red:** Explicar finalidad antes de pedir permisos y mostrar estado reintentable sin perder datos.

## 5. Deep Links y Configuración Externa Requerida

- **Callback configurado en cliente:** `libermatch://login-callback` (`SupabaseAuthRepository.authCallbackUrl`, usado en `signUp`, `resend` y `resetPasswordForEmail`).
- **Android (`android/app/src/main/AndroidManifest.xml`):** `<intent-filter>` para `android:scheme="libermatch"` y `android:host="login-callback"` en `MainActivity`.
- **iOS (`ios/Runner/Info.plist`):** `CFBundleURLTypes` con esquema `libermatch`.
- **Pendiente de verificación manual en Supabase Dashboard:**
  1. Agregar `libermatch://login-callback` en **Authentication → URL Configuration → Redirect URLs**.
  2. Verificar si **Confirm email** está habilitado en Staging/Producción.
  3. Verificar Client IDs de Google OAuth (Web, Android, iOS) y probar deep links en dispositivos reales.

## Perfiles de prueba

Descubrir, Likes y visitas identifican las tarjetas de prueba. Al aceptar un like ficticio, el diálogo indica «Conexión de prueba». El chat ocupa la pantalla completa y permite volver a la vista de origen. La etiqueta de prueba identifica al interlocutor ficticio en la lista y en el chat.

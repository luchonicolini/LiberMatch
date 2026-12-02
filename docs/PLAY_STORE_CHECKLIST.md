# Guía de preparación y lanzamiento en Google Play Store (MVP Android)

Este documento reúne los pasos exactos para ejecutar, firmar y publicar la aplicación Android en Google Play Console una vez que el nombre comercial definitivo esté confirmado.

---

## 1. Ejecutar y probar ahora mismo con Supabase real

Los identificadores actuales del entorno de desarrollo ya están operativos:
- **Proyecto Supabase:** `vvdlyaczgthxrpjdywax` (`https://vvdlyaczgthxrpjdywax.supabase.co`)
- **Google Web Client ID (`serverClientId`):** `355104140844-cp0rcjm987m0ic460du8872410kksgo7.apps.googleusercontent.com`
- **Google Android Client ID (debug, `com.example.libermatch`):** `355104140844-tbkhd4aprbmlfom8igtbthc5441ap5oj.apps.googleusercontent.com`

Comando para correr en un teléfono o emulador Android conectado:

```powershell
flutter run `
  --dart-define=APP_ENV=development `
  --dart-define=SUPABASE_URL=https://vvdlyaczgthxrpjdywax.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<TU_PUBLISHABLE_KEY_DE_SUPABASE> `
  --dart-define=GOOGLE_WEB_CLIENT_ID=355104140844-cp0rcjm987m0ic460du8872410kksgo7.apps.googleusercontent.com
```

> Nunca subas `SUPABASE_SERVICE_ROLE_KEY`, contraseñas de base de datos ni `key.properties` al repositorio.

---

## 2. Qué actualizar cuando definas el nombre definitivo de la app

Google Play Console bloquea paquetes con prefijo `com.example.*`. Cuando elijas el nombre final (por ejemplo, `com.tunombre.app`):

1. **`android/app/build.gradle.kts`:** actualizar `namespace` y `applicationId` con el identificador definitivo.
2. **`android/app/src/main/AndroidManifest.xml`:** actualizar `android:label` con el nombre visible de la app.
3. **`android/app/src/main/kotlin/.../MainActivity.kt`:** mover el archivo a la carpeta del nuevo paquete y actualizar la primera línea `package ...`.
4. **Google Cloud Console → Credenciales:** crear un nuevo **ID de cliente OAuth para Android** con:
   - el nuevo `applicationId`, y
   - el **SHA-1 del certificado de subida (Upload Key)** y el **SHA-1 de App Signing de Google Play Console** (sección *Integridad de la app*).
   *(El Web Client ID configurado en Supabase Auth se mantiene igual; solo podés actualizar el nombre visible en la Pantalla de consentimiento OAuth).*

---

## 3. Firma de Release (`keystore` + `android/key.properties`)

`android/app/build.gradle.kts` ya está preparado para leer `android/key.properties` automáticamente si existe (y está excluido en `.gitignore`).

1. Generar tu keystore de subida fuera del repositorio (guardá copia de respaldo segura; si se pierde no se puede actualizar la app):
   ```powershell
   keytool -genkey -v -keystore C:\Users\luciano\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copiar `android/key.properties.example` a `android/key.properties` y completar tus rutas y contraseñas locales.
3. Compilar el Android App Bundle (`.aab`) de producción (`APP_ENV=production` oculta automáticamente las herramientas de *Modo prueba* en Ajustes):
   ```powershell
   flutter build appbundle --release `
     --dart-define=APP_ENV=production `
     --dart-define=SUPABASE_URL=https://vvdlyaczgthxrpjdywax.supabase.co `
     --dart-define=SUPABASE_ANON_KEY=<TU_PUBLISHABLE_KEY_DE_SUPABASE> `
     --dart-define=GOOGLE_WEB_CLIENT_ID=355104140844-cp0rcjm987m0ic460du8872410kksgo7.apps.googleusercontent.com
   ```
   El bundle firmado queda en `build/app/outputs/bundle/release/app-release.aab`.

---

## 4. Requisitos obligatorios en Google Play Console (Citas / +18)

La app ya incluye en cliente y servidor los controles exigidos por Google Play:
- **Restricción +18 real:** validada en UI, triggers PostgreSQL (zona horaria Argentina) y Edge Functions.
- **Moderación y seguridad UGC:** bloqueo unilateral inmediato (`public.blocks`), reporte con motivo obligatorio (`submit_report` RPC) accesible desde cada perfil y chat, fotos privadas sin metadatos EXIF/GPS y URLs firmadas temporales (`profile-photos`).
- **Eliminación real de cuenta y datos:** implementada in-app en *Mi espacio → Cuenta y sesión → Eliminar mi cuenta y datos* mediante la Edge Function `delete-account` (borra archivos en Storage y cuenta en `auth.users` con cascada en todas las tablas).
- **Documentos legales in-app:** accesibles desde Registro y desde *Mi espacio → Privacidad y seguridad* (`LegalDocumentSheet`: Términos de uso, Política de privacidad Ley 25.326 y Estándares de seguridad +18 / CSAE).

Antes de enviar a revisión en Play Console vas a necesitar publicar 3 URLs web públicas estáticas (pueden alojarse gratis en GitHub Pages o Vercel con el mismo contenido de `LegalDocumentSheet`):
1. **URL de Política de Privacidad.**
2. **URL de Eliminación de Cuenta** (explicando cómo borrarla desde *Mi espacio → Cuenta y sesión* o por correo de soporte).
3. **URL de Estándares de Seguridad Infantil (CSAE)** (obligatorio en Google Play para toda app de citas/social +18).

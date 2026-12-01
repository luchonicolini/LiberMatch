# Seguridad, privacidad y confianza

## Principio

La seguridad y la privacidad son requisitos de producto. LiberMatch puede tratar información personal y potencialmente sensible relacionada con opiniones o afinidades políticas. Debe aplicarse minimización de datos, transparencia, consentimiento válido y controles estrictos de acceso.

Este documento es una base de ingeniería, no asesoramiento legal. Antes de operar se deberá revisar el marco normativo aplicable en Argentina y los requisitos de las tiendas.

## Elegibilidad por edad y acceso a la comunidad

LiberMatch está destinada exclusivamente a personas mayores de 18 años. Este requisito debe aplicarse en el backend y en todos los puntos de entrada a funciones de la comunidad; no alcanza con ocultar pantallas o bloquear botones en Flutter.

Requisitos de seguridad:

- Solicitar la fecha de nacimiento durante el registro y determinar la elegibilidad con una validación fiable, teniendo en cuenta la fecha actual y la zona horaria de forma consistente.
- No permitir que una cuenta cuya edad declarada sea inferior a 18 años complete el alta ni acceda a perfiles reales, descubrimiento, likes, matches, mensajería o cualquier otra función de la comunidad.
- No tratar la fecha de nacimiento declarada como una verificación de edad. Antes del lanzamiento debe definirse si se requiere un método adicional, qué nivel de garantía aporta, cómo se gestionan errores y apelaciones y qué datos conserva el proveedor.
- Aplicar controles del lado del servidor y denegar por defecto si el estado de elegibilidad falta, es inválido o no está resuelto. Las políticas RLS y las funciones del backend deben impedir el acceso aunque se manipule el cliente o se invoquen endpoints directamente.
- No confiar en un indicador editable enviado por el cliente como prueba de mayoría de edad. El estado de elegibilidad debe derivarse o validarse en un entorno confiable.
- Minimizar el tratamiento de la fecha de nacimiento: definir finalidad, acceso, retención y eliminación; evitar exponerla en perfiles públicos o respuestas innecesarias de API.
- Definir un proceso de bloqueo, revisión y apelación para casos de edad no confirmada o disputada, sin revelar información sensible a otros usuarios.

La bienvenida pública y la demostración previa al registro pueden ser accesibles sin conocer la edad del visitante únicamente si no exponen contenido ni funciones de miembros reales. La demostración debe usar perfiles, fotografías y datos ficticios o recursos licenciados, claramente identificados como contenido de ejemplo. No debe consultar ni revelar ubicación de miembros.

No se debe mostrar contenido real de miembros ni habilitar interacciones de comunidad antes de completar el registro y superar los controles de elegibilidad. La demostración puede tener interacciones locales, sin persistencia en backend ni efectos sobre usuarios reales.

## Minimización y consentimiento

- Recopilar solamente datos necesarios para una finalidad definida.
- Explicar qué datos se recogen, por qué, quién puede acceder y durante cuánto tiempo.
- No inferir ni almacenar categorías sensibles innecesarias.
- Definir mecanismos para acceso, rectificación, eliminación y revocación cuando corresponda.
- Establecer plazos de retención y procesos de eliminación.
- No utilizar datos de perfiles para entrenamiento o analítica secundaria sin base y transparencia adecuadas.

## Cuenta y autenticación

- Usar proveedores y flujos seguros de autenticación.
- Proteger sesiones y credenciales.
- Diseñar recuperación de cuenta y cambio de teléfono con controles contra suplantación.
- La verificación telefónica confirma control de un número, no identidad civil.

## Verificación de identidad

Si se incorpora selfie, biometría o validación documental:
- evaluar proveedor, finalidad, base legal y necesidad;
- minimizar almacenamiento de imágenes y plantillas biométricas;
- definir retención, eliminación, revisión humana y apelación;
- evitar afirmar que un perfil está verificado si el proceso no lo respalda;
- proteger los datos durante transmisión y almacenamiento.

## Autorización y backend

- Aplicar RLS en todas las tablas expuestas.
- Denegar por defecto y conceder mínimo privilegio.
- El cliente no puede crear matches arbitrarios ni acceder a conversaciones ajenas.
- Solo participantes autorizados pueden leer o enviar mensajes.
- Proteger Edge Functions y endpoints frente a abuso, enumeración y repetición.
- Nunca incluir service_role ni secretos administrativos en la app.

## Seguridad de fotografías, almacenamiento privado y moderación

Las fotografías de perfil y las imágenes de verificación son datos personales sensibles y no deben exponerse en buckets públicos ni URLs predecibles. Antes de conectar datos reales, deben cumplirse estos controles:

### Almacenamiento privado y separación de buckets
- Utilizar buckets privados separados en Supabase Storage:
  - `profile-photos` para fotografías visibles dentro de la comunidad autenticada.
  - `verification-selfies` para imágenes de verificación de identidad, completamente aisladas del acceso de otros usuarios.
- Prohibido habilitar acceso público anónimo (`public = true`) o listar directorios de almacenamiento desde el cliente.

### Permisos, URLs firmadas y políticas de acceso (Storage RLS)
- Denegar por defecto todo acceso a `storage.objects` y definir políticas granulares por operación (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) vinculadas a `auth.uid()`:
  - **Subida (`INSERT`) y borrado (`DELETE`):** solo el propietario autenticado y mayor de 18 años puede subir o eliminar sus propias fotografías dentro de su prefijo (`{user_id}/...`), con límites estrictos de tamaño, cantidad máxima y tipo MIME (`image/jpeg`, `image/png`, `image/webp`).
  - **Lectura (`SELECT`):** las fotografías de perfil solo se entregan mediante **URLs firmadas (signed URLs) de corta duración** generadas previa validación en servidor (Edge Function o RPC autorizada) verificando que el solicitante tiene sesión activa, elegibilidad 18+, onboarding completo, no está bloqueado por el titular y tiene visibilidad legítima en Descubrir o Match.
  - **Selfies de verificación:** nunca accesibles para otros miembros ni mediante URLs firmadas al cliente general; restringidas al pipeline de verificación y personal autorizado de moderación con registro de auditoría.
- **Limpieza de metadatos:** eliminar metadatos EXIF (coordenadas GPS, modelo de dispositivo, fecha exacta de captura) al procesar/almacenar la imagen en el servidor antes de ponerla disponible.

### Moderación, reportes y retención
- **Estados de moderación:** cada fotografía de perfil debe mantener un estado (`pending_review`, `approved`, `rejected`, `removed`) antes o durante su exposición en Descubrir.
- **Revisión y detección:** combinar validación técnica (formato, dimensiones, ausencia de contenido ilícito/explícito o menores mediante proveedor/filtro automatizado) con cola de revisión humana para casos dudosos o reportados.
- **Bloqueo y reporte inmediato:** un reporte sobre una fotografía o perfil debe poder ocultar el contenido preventivamente mientras se revisa y bloquear de inmediato el acceso mutuo entre reportante y reportado.
- **Retención y eliminación:** al eliminar una fotografía o cerrar la cuenta, borrar el objeto binario de Storage y sus derivados (miniaturas/cachés) en un plazo acotado y definido; no conservar copias indefinidas sin base legal o necesidad de seguridad documentada.

## Seguridad comunitaria

Definir antes del lanzamiento:
- bloquear y desbloquear usuarios;
- reportar perfiles, mensajes y conductas;
- moderación y escalamiento;
- prevención de spam, acoso y suplantación;
- límites de frecuencia y detección de abuso;
- políticas de conservación de evidencia y apelaciones.

## Respuesta a incidentes

Antes del lanzamiento, documentar responsables, canales de reporte, evaluación de incidentes, contención, recuperación y comunicación a usuarios y autoridades cuando corresponda.

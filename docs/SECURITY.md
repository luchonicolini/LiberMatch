# Seguridad, privacidad y confianza

## Principio

La seguridad y la privacidad son requisitos de producto. LiberMatch puede tratar información personal y potencialmente sensible relacionada con opiniones o afinidades políticas. Debe aplicarse minimización de datos, transparencia, consentimiento válido y controles estrictos de acceso.

Este documento es una base de ingeniería, no asesoramiento legal. Antes de operar se deberá revisar el marco normativo aplicable en Argentina y los requisitos de las tiendas.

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

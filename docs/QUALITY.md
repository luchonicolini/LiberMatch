# Calidad y criterios de aceptación

## Principios

La calidad es parte de la implementación, no una etapa opcional al final. Cada cambio debe ser verificable y proporcional al riesgo.

## Criterios generales

- El comportamiento cumple los criterios de aceptación de la tarea.
- No se rompen flujos existentes.
- La interfaz mantiene consistencia visual y accesibilidad.
- Los estados de carga, vacío, error y éxito están contemplados cuando corresponda.
- La lógica de negocio no queda acoplada innecesariamente a la UI.
- No se exponen datos privados ni secretos.
- La documentación refleja contratos y decisiones modificadas.

## Pruebas

Elegir según el cambio:
- Unit tests para reglas de negocio y transformaciones.
- Widget tests para componentes y estados de UI.
- Integration tests para recorridos críticos.
- Pruebas de autorización y RLS para acceso a datos.
- Pruebas manuales en dispositivos o simuladores iOS y Android para cambios de experiencia.

No fijar porcentajes de cobertura sin conocer el riesgo y el estado real del proyecto. Priorizar cobertura de reglas críticas y flujos de usuario.

## Verificaciones automatizadas del cliente

El cliente Flutter se verifica con:

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Estas verificaciones se ejecutan en `.github/workflows/flutter-ci.yml` para Pull Requests y pushes a las ramas configuradas, usando Flutter 3.44.9 stable. El workflow resuelve dependencias con `flutter pub get`, verifica formato, ejecuta análisis estático y corre las pruebas.

Las pruebas automatizadas actuales cubren:
- **Arranque y configuración:** `APP_ENV`, `bootstrap`, `app_shell` y contraste de pares clave del tema (`app_theme_test.dart`).
- **Acceso, edad y navegación (`app_router_test.dart`, `login_page_test.dart`):** inicio por defecto en `/login`, bloqueo por redirección de rutas protegidas (`/discovery`, `/connections`, `/messaging`, `/profile`) sin sesión ni confirmación de mayoría de edad (+18), validación de fecha de nacimiento en `AgeGatePage` y navegación entre los cuatro destinos cuando el acceso está habilitado.
- **Descubrir (`discovery_page_test.dart`):**
  - **Interacciones:** tarjetas iniciales, navegación de fotos, swipe horizontal (Pasar / Conectar), retroceder (`Rewind`), diálogo de match y vista de detalle de perfil.
  - **Filtros y preferencias:** apertura de `DiscoveryPreferencesSheet`, filtrado por verificación, rango de edad, intenciones y restablecimiento de preferencias.
  - **Estados vacíos:** fin de la selección diaria, desactivación de descubrimiento y recuperación mediante `Volver a ver perfiles de prueba` o `Ajustar preferencias`.
  - **Accesibilidad:** etiquetas `Semantics` en controles e insignias, áreas táctiles mínimas (`>= 48x48`) y tolerancia a escalado de texto (`TextScaler` 200%) sin desbordamientos.
- **Conexiones y mensajería (`connections_and_messaging_test.dart`) y componentes compartidos (`editorial_pressable_test.dart`).**

Todavía no existen pruebas de integración contra Supabase ni pruebas de políticas RLS en entorno real, ya que el backend aún no está conectado.

## Revisión visual

Para cambios de interfaz, revisar:
- tamaños de pantalla y escalado de texto;
- safe areas y teclado;
- contraste y legibilidad;
- estados interactivos y accesibilidad;
- carga y recorte de fotografías;
- consistencia entre iOS y Android;
- ausencia de desbordamientos y elementos inaccesibles.

## Entrega

El PR debe indicar comandos ejecutados, resultado real, entorno y limitaciones. Si no se pudo ejecutar una prueba, declararlo expresamente.

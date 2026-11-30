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

## Verificaciones automatizadas de la foundation

La foundation Flutter se verifica con:

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Estas verificaciones se ejecutan en `.github/workflows/flutter-ci.yml` para Pull Requests y pushes a `feature/flutter-foundation`, usando Flutter 3.44.9 stable. El workflow resuelve dependencias con `flutter pub get`, verifica formato, ejecuta análisis estático y corre las pruebas.

Las pruebas actuales cubren configuración de arranque, bootstrap, navegación entre los cuatro destinos conceptuales, shell de la aplicación y contraste de los pares de texto principales del tema provisional. Todavía no existen pruebas de integración, backend, RLS ni verificación en dispositivos iOS/Android dentro de CI.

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

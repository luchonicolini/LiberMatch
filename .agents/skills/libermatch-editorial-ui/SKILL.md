---
name: libermatch-editorial-ui
description: >-
  Diseñar, implementar o revisar pantallas, componentes, formularios, navegación
  y estilos Flutter en LiberMatch respetando la dirección Editorial experimental,
  la fidelidad visual frente a prototipos aprobados y la accesibilidad móvil.
  Usar en cualquier tarea de UI, UX, widgets, temas o vistas del cliente móvil.
---

# LiberMatch · Editorial UI & Fidelidad Visual

## 1. Fuente de verdad antes de tocar UI

1. Leer `AGENTS.md`, `docs/DESIGN_SYSTEM.md`, `docs/QUALITY.md` y la especificación funcional o prototipo vigente de la pantalla (`docs/`).
2. Si falta una decisión funcional o visual (campos, rutas, reglas de visibilidad), detenerse y declararla como pendiente: **no inventar pantallas, acciones ni reglas de negocio**.
3. Consumir siempre los tokens centralizados (`AppColors`, `AppSpacing`, `AppTypography`, `Theme.of(context)`); no hardcodear paletas paralelas ni instalar paquetes visuales sin justificar necesidad y mantenimiento.

## 2. Reglas de identidad Editorial experimental

- **Personas primero:** retratos e historias son protagonistas; los recursos gráficos acompañan sin invadir ni reducir legibilidad.
- **Afinidad sin propaganda:** prohibido usar simbología partidaria, banderas, panfletos o puntajes/porcentajes de compatibilidad ideológica. Evitar también el corazón genérico como símbolo central o clonar composiciones de Tinder/apps generalistas.
- **Jerarquía de navegación:** *Descubrir* es el centro focal de la aplicación; *Conexiones*, *Mensajes* y *Mi espacio* mantienen acceso claro y consistente con jerarquía más discreta.
- **Editorial sin sacrificar claridad:** explorar composición tipográfica, numeración discreta y marcos limpios manteniendo acciones principales evidentes y mobile-first real.

## 3. Regla de fidelidad visual y estados completos

Cuando exista un prototipo (por ejemplo en `docs/prototype/`) o diseño aprobado:

1. Analizar estructura, proporciones, jerarquía tipográfica, espaciados, radios y densidad antes de codificar.
2. Construir los widgets necesarios respetando el sistema editorial; no sustituir un diseño propio por controles genéricos de plantilla por comodidad.
3. Contemplar explícitamente los estados aplicables de la vista: **carga, vacío, error, falta de conexión, permisos denegados y formulario inválido**.
4. Si un emulador o simulador está disponible, comparar visualmente la pantalla renderizada contra la referencia antes de darla por cerrada.

## 4. Accesibilidad y ergonomía móvil obligatoria

- **Contraste WCAG AA:** mínimo `4.5:1` en texto normal y `3:1` en texto grande (mantener cubiertos los pares clave en `test/app/theme/`). No depender solo del color para comunicar errores o estados.
- **Áreas táctiles y teclado:** mínimo `44x44 pt` (iOS) / `48x48 dp` (Android); envolver formularios en contenedores desplazables para evitar desbordes con teclado abierto y respetar `SafeArea`.
- **Escalado y semántica:** verificar que textos largos y `TextScaler` hasta `200%` no rompan el layout; declarar `Semantics` claro en tarjetas, insignias e interacciones personalizadas, y respetar preferencia de movimiento reducido.

## 5. Endurecimiento de interfaz (`/harden`)

Antes de dar por cerrada una pantalla o componente nuevo, revisar estos casos límite en Flutter:

- **Desbordamiento y textos extremos:** nombres muy largos, bios extensas, chips con muchas etiquetas y `TextScaler` al `200%` usando `Expanded`/`Flexible`, `maxLines`/`overflow` o contenedores desplazables (nunca truncar datos críticos como errores o acciones).
- **Medios y errores de carga:** fallback visual claro si una foto falla al cargar o no existe (`errorBuilder` / placeholder editorial), sin saltos de layout ni cuadros rotos.
- **Doble tap y estados asíncronos:** deshabilitar o ignorar pulsaciones repetidas mientras una acción está en curso y mostrar estado de carga/error recuperable sin dejar la UI bloqueada.
- **Zonas seguras y navegación:** verificar que ningún botón interactivo quede tapado por la barra inferior (`AppShell`), el teclado o los gestos del sistema en viewports chicos (ej. `360x640` / `800x600`).

## 6. Verificación antes de entregar

Ejecutar y reportar el resultado real de:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Si una verificación en dispositivo/simulador no pudo correrse en el entorno actual, declararlo expresamente en la entrega.

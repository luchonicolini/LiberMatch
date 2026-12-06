---
name: impeccable-harden
description: >-
  Audita y endurece interfaces Flutter contra datos extremos, desbordes de
  texto, errores de red, estados vacíos/carga y anti-patrones de diseño AI,
  basado en el comando `harden` de Impeccable (impeccable.style).
---

# Impeccable · Harden (Resiliencia y Calidad Visual)

Usar antes de dar por cerrada cualquier pantalla o flujo nuevo para asegurar que funcione con datos reales, textos largos, red lenta y sin estética genérica de IA.

## 1. Desbordamiento y textos extremos
- **Líneas simples:** usar `maxLines: 1` + `overflow: TextOverflow.ellipsis` donde un texto largo pueda romper el layout.
- **Flexbox / Row / Column:** envolver textos dinámicos en `Expanded` o `Flexible` para evitar `RenderFlex overflowed`.
- **Datos extremos:** probar nombres muy largos, bios extensas, listas vacías, `TextScaler` al `200%` y viewports chicos (`360x640`).

## 2. Resiliencia de red y errores
- **Estados completos:** toda acción asíncrona debe manejar carga (bloqueando doble tap), vacío, éxito y error recuperable con reintento.
- **Imágenes y medios:** siempre definir `errorBuilder` / placeholder editorial si falla la red o no hay URL.
- **Contención de errores:** un fallo en una sección o tarjeta no debe romper toda la pantalla.

## 3. Auditoría anti-patrones IA
- Evitar grillas de tarjetas redondeadas idénticas, exceso de badges/pills, sombras pesadas, gradientes decorativos sin función y emojis como decoración de interfaz.
- Priorizar tipografía clara, espaciado intencional, líneas divisoras sutiles (`hairlines`) y jerarquía real de acciones.

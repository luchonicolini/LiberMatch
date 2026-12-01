# Identidad visual y sistema de diseño

## Dirección creativa

**Dirección:** Editorial experimental.  
**Intensidad:** Equilibrada.

LiberMatch debe desarrollar un lenguaje visual propio, contemporáneo y humano. Las referencias sirven para estudiar principios, no para reproducir interfaces, marcas, composiciones o recursos reconocibles de terceros.

## Idea central

**Conectar desde lo que nos une.**

La marca debe sentirse como una publicación contemporánea sobre personas y conexiones: expresiva, cálida y segura. No debe parecer una aplicación oficial de un partido, una pieza de propaganda ni una plantilla genérica de dating.

## Principios visuales

1. **Personas primero:** fotografías e historias son protagonistas.
2. **Editorial, no complicado:** experimentar con composición sin perjudicar comprensión o accesibilidad.
3. **Afinidad sin propaganda:** el contexto ideológico no debe invadir la interfaz.
4. **Personalidad con moderación:** los recursos gráficos acompañan, no compiten con el contenido.
5. **Mobile-first real:** diseñar para móvil desde el inicio; no comprimir una interfaz de escritorio.

## Paleta exploratoria V1

| Token | Valor | Uso propuesto |
|---|---|---|
| Violeta profundo | #43205F | Identidad y acciones principales |
| Lavanda | #B99AD6 | Acentos y estados secundarios |
| Papel cálido | #F6F2EA | Fondo principal |
| Tinta | #201D24 | Texto principal |
| Terracota | #E6A17E | Acento cálido puntual |
| Blanco | #FFFFFF | Superficies |

Esta paleta es una propuesta inicial, no una especificación final. Debe validarse con pruebas de contraste, legibilidad, estados interactivos y temas de accesibilidad. El violeta no debe dominar todas las pantallas ni replicar literalmente la identidad de una organización política.

## Tipografía exploratoria

- **Figtree:** familia principal para titulares, nombres de perfil, interfaz, navegación, formularios y lectura (sans-serif geométrica/humanista limpia y cercana para uso móvil).
- **IBM Plex Mono:** etiquetas, numeración y metadatos puntuales.

Las familias (bajo licencia abierta SIL OFL 1.1) están empaquetadas localmente en `assets/fonts/` e integradas en `AppTypography` (incluyendo cifras tabulares en `IBMPlexMono`). Se reemplazó `Instrument Serif` en titulares para priorizar una sensación de app móvil de citas moderna sobre una estética editorial de revista web; su escala final seguirá validándose en dispositivos reales.

## Lenguaje gráfico

Explorar:
- marcos abiertos y contornos incompletos;
- líneas y recorridos que se acercan o se cruzan;
- jerarquías tipográficas marcadas;
- numeración y etiquetas editoriales discretas;
- recortes fotográficos y composiciones asimétricas;
- animaciones breves que expresen acercamiento y conexión.

Evitar:
- corazón como símbolo central por ser un recurso excesivamente genérico;
- estética partidaria, banderas o propaganda como decoración;
- exceso de tarjetas repetitivas, gradientes y efectos;
- ornamentos que reduzcan el espacio o la legibilidad de los perfiles.

## Aplicación por contexto

- **Onboarding:** presentación editorial cálida, mensajes concisos y orientación clara.
- **Descubrimiento:** retratos protagonistas, información esencial sobre la tarjeta (nombre, edad, tilde azul de verificación si aplica, banda de distancia y acceso a *Ver más*), gesto de swipe horizontal y barra circular de acciones (*Retroceder*, *Pasar* con X y *Conectar* con corazón, aprobada por el Project Lead para esta iteración).
- **Conexiones:** celebración discreta del match sin gamificación excesiva.
- **Chat:** interfaz más silenciosa; la legibilidad y la conversación prevalecen.
- **Perfil y ajustes:** estructura clara, control del usuario y lenguaje visual consistente.

## Estado

La dirección creativa está elegida. Paleta, tipografías, símbolo, logotipo, componentes, espaciado, radios, iconografía, motion y tokens de accesibilidad continúan en exploración. No tratar los valores de esta versión como definitivos hasta aprobar una lámina de identidad y prototipos móviles.

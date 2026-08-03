# Kit de marca ConcilIA

Assets vectorizados del logo + el código listo para integrarlo en `conciliia-app`.

> **Por qué está acá y no aplicado en la app:** el código fuente de
> `conciliia-app` no está en ningún repo al que esta sesión tenga acceso. Los
> deploys en Vercel salen del CLI desde tu Mac (`gitDirty: 1`, commit
> `c4f4d768` "Initial commit from Create Next App"), así que el proyecto vive
> solo en local. Este repo (`Joaco-Projects`) estaba vacío, sin ningún commit.
> Ver "Cómo aplicarlo" abajo.

---

## Assets

Vectorizados con `potrace` desde el PNG original (1024×1024), separando isotipo
y logotipo por columna y trazando cada uno por separado. Son curvas reales, no
un PNG embebido: escalan sin perder nitidez.

| Archivo | Qué es | Dónde va |
|---|---|---|
| `assets/logo.svg` | Lockup completo, 928×223 (ratio **4.161:1**) | `public/` |
| `assets/logo-inverse.svg` | Lockup con logotipo en blanco, para fondos oscuros | `public/` |
| `assets/logo-mark.svg` | Solo el isotipo (la "C"), cuadrado 223×223 | `public/` |
| `assets/logo.png` / `logo@2x.png` | Lockup rasterizado, fondo transparente | `public/` |
| `assets/logo-inverse.png` | Ídem, versión oscura | `public/` |
| `assets/icon.png` | 512×512, isotipo con 8% de padding | `app/icon.png` |
| `assets/apple-icon.png` | 180×180 | `app/apple-icon.png` |
| `assets/favicon-32.png` | 32×32 | opcional |

En Next.js App Router, `app/icon.png` y `app/apple-icon.png` generan solos las
etiquetas `<link rel="icon">` y `<link rel="apple-touch-icon">`. **No hace falta
tocar el `<head>` ni `metadata`.** Si hay un `app/favicon.ico` viejo, borralo:
`favicon.ico` gana sobre `icon.png`.

## Código

| Archivo | Qué es |
|---|---|
| `code/logo.tsx` | Componente `<Logo />` — SVG inline. Va en `components/logo.tsx` |
| `code/sidebar-header.example.tsx` | El reemplazo concreto del encabezado del sidebar |
| `code/topbar.example.tsx` | Navbar horizontal, por si la landing lo necesita |
| `code/brand-colors.css` | Tokens CSS para `app/globals.css` |

`<Logo />` es SVG inline, no `<img>`. Eso evita un request extra, permite que el
logotipo herede `currentColor` (clave para dark mode) y no sufre el flash de
carga que tendría `next/image` en el primer paint del sidebar.

```tsx
<Logo />                                  // lockup completo
<Logo variant="mark" />                   // solo el isotipo
<Logo className="h-10 w-auto" />          // 40px de alto, ancho automático
<Logo label="" />                         // decorativo (aria-hidden)
```

**Siempre `w-auto` junto al `h-*`.** El `viewBox` mantiene el ratio 4.161:1; si
fijás alto y ancho a la vez, se deforma.

### Accesibilidad

`<Logo />` trae `role="img"` y `aria-label="Logo ConcilIA"` por defecto. Cuando
va dentro de un `<Link>` que ya tiene su propio `aria-label` (como en los
ejemplos), pasale `label=""` para que el SVG quede `aria-hidden` y el lector de
pantalla no anuncie la marca dos veces.

## Colores

Muestreados pixel a pixel sobre el archivo original:

| Rol | Hex real | En el brief decía |
|---|---|---|
| Azul isotipo | **`#0034FF`** | `#0052FF` |
| Azul marino logotipo | **`#001A65`** | `#0A1931` |

El azul real es `rgb(0, 52, 255)`. `#0052FF` parece venir de escribir el **52
decimal** como si fuera hex — `0x34` *es* 52. Son colores parecidos pero no
iguales, y el navy sí difiere bastante (`#0A1931` es mucho más oscuro y apagado
que el `#001A65` del archivo). Los assets usan los valores reales; si preferís
los del brief como colores de sistema, se cambian en un solo lugar
(`BRAND_BLUE` / `BRAND_NAVY` en `logo.tsx` y `brand-colors.css`).

### Contraste — hay un problema real en dark mode

Pediste revisar que navbar y fondo contrasten con el logo. Medido (WCAG):

| Combinación | Ratio | |
|---|---|---|
| Azul `#0034FF` sobre blanco | 7.15:1 | ✅ |
| Navy `#001A65` sobre blanco | 15.72:1 | ✅ |
| Azul `#0034FF` sobre `slate-950` | 2.82:1 | ⚠️ pobre |
| Navy `#001A65` sobre `slate-950` | **1.28:1** | ❌ invisible |

El sidebar es `bg-white dark:bg-slate-950`. En claro el logo va perfecto. **En
dark mode el logotipo navy es prácticamente invisible.** Por eso `<Logo />` pinta
el logotipo con `currentColor`: alcanza con `text-[#001A65] dark:text-white` en
el contenedor y queda resuelto sin servir un segundo archivo.

El isotipo mantiene el azul de marca siempre (2.82:1 no es ideal, pero es una
forma reconocible, no texto). Para elementos de UI sobre fondo oscuro —focus
rings, links— usá `#4C7DFF` (5.46:1), que está en `brand-colors.css` como
`--brand-accent`.

## Cómo aplicarlo

Un comando, desde la raíz de `conciliia-app`:

```bash
bash /ruta/a/concilia-brand/apply.sh
```

`apply.sh` hace todo: copia los assets a `public/`, instala el favicon en
`app/`, borra el `favicon.ico` viejo, agrega `components/logo.tsx`, appendea los
tokens a `globals.css`, y edita el sidebar (reemplaza el cuadro del icono por el
isotipo, envuelve el header en un `<Link href="/">`, corrige el typo de marca y
limpia el import de `Sparkles` si quedó sin uso).

Es idempotente y **no commitea ni pushea**: deja todo en el working tree para que
lo revises con `git diff`. Ubica el sidebar buscando el texto "Administradores de
Consorcios", y para envolver el header en `<Link>` hace matching balanceado de
tags, así que agarra el `</div>` correcto y no el del bloque de texto interno.
Si algún paso no matchea, lo reporta con `!!` y sigue, en vez de romper el
archivo.

### A mano, si preferís

```bash
cp concilia-brand/assets/logo*.svg  public/
cp concilia-brand/assets/logo*.png  public/
cp concilia-brand/assets/icon.png        app/icon.png
cp concilia-brand/assets/apple-icon.png  app/apple-icon.png
cp concilia-brand/code/logo.tsx          components/logo.tsx
rm -f app/favicon.ico          # si existe: gana sobre icon.png
```

Después, en el `<aside>` del sidebar, reemplazar el bloque del encabezado por lo
que hay en `sidebar-header.example.tsx`. Hoy es esto:

```tsx
<div className="flex items-center gap-2 px-5 py-5">
  <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-blue-600 text-white">
    <Sparkles size={18} />
  </div>
  <div>
    <p className="...">ConciliIA</p>
    <p className="...">Administradores de Consorcios</p>
  </div>
</div>
```

Los cambios son tres: el cuadro `bg-blue-600` + `<Sparkles />` sale y entra
`<Logo variant="mark" className="h-9 w-9 shrink-0" />`; el `<div>` externo pasa a
`<Link href="/">` (hoy el bloque no es clickeable, que es lo que pediste); y el
`import { Sparkles }` de lucide se borra si no se usa en otro lado.

Por último, pegar los tokens de `brand-colors.css` en `app/globals.css`.

## Dos cosas que encontré de paso

1. **La app dice "ConciliIA", con doble i.** En el sidebar en producción figura
   `ConciliIA`; la marca es **ConcilIA**. Está corregido en los ejemplos.
2. **No hay navbar superior.** El brief pedía "logo a la izquierda de la barra
   de navegación principal", pero la app navega con un sidebar lateral de 256px.
   La integración va sobre el sidebar; `topbar.example.tsx` queda por si querés
   una topbar en la landing pública.

## Verificación

El proyecto real no está en este repo, así que se verificó contra un mock de
`conciliia-app` reconstruido a partir del HTML de producción: mismo `<aside>`,
mismo header con el cuadro `bg-blue-600` + `<Sparkles />`, mismo Next 15.5.4 /
React 19 / Tailwind v4.

- `next build` **verde** con el kit aplicado. Next generó solo las rutas
  `/icon.png` y `/apple-icon.png`, y emitió los `<link rel="icon">` y
  `<link rel="apple-touch-icon">` sin tocar `metadata`.
- `tsc --noEmit` limpio en `strict`, contra tipos reales de React 19 / Next 15.
- El HTML prerenderizado sale con `<a href="/" aria-label="ConcilIA — ir al
  inicio">` envolviendo el isotipo: el logo quedó clickeable.
- El SVG que emite `logo.tsx` se renderizó a PNG y es idéntico al archivo
  original de marca.
- `apply.sh` corrido dos veces seguidas deja los archivos byte a byte iguales.

Dependencias: `next/link` y React. Nada nuevo en `package.json`, así que no hay
riesgo de romper el build de Vercel por deps.

Lo único que no se pudo probar es el código real de `conciliia-app`: si tu
sidebar difiere del que está en producción, `apply.sh` lo reporta con `!!` en vez
de editar a ciegas.

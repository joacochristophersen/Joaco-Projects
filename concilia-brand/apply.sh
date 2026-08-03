#!/usr/bin/env bash
#
# Aplica el kit de marca ConcilIA sobre conciliia-app.
#
#   cd /ruta/a/conciliia-app
#   bash /ruta/a/concilia-brand/apply.sh
#
# Es idempotente: correrlo dos veces no duplica nada. No commitea ni pushea:
# deja todo en el working tree para que lo revises con `git diff`.
#
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="$(pwd)"

red()  { printf '\033[31m%s\033[0m\n' "$*"; }
grn()  { printf '\033[32m%s\033[0m\n' "$*"; }
ylw()  { printf '\033[33m%s\033[0m\n' "$*"; }

# --- 1. verificar que estamos parados en el proyecto correcto ----------------
if [[ ! -f package.json ]] || ! grep -q '"next"' package.json; then
  red "No encuentro un proyecto Next.js acá ($APP)."
  red "Pará el script y corré esto desde la raíz de conciliia-app."
  exit 1
fi

# app/ o src/app/, según cómo esté armado el proyecto
if   [[ -d src/app ]]; then APPDIR="src/app"; ROOT="src"
elif [[ -d app     ]]; then APPDIR="app";     ROOT="."
else red "No encuentro ni app/ ni src/app/."; exit 1; fi

[[ -d "$ROOT/components" ]] || mkdir -p "$ROOT/components"
mkdir -p public
grn "Proyecto: $APP  (app dir: $APPDIR)"

# --- 2. assets ---------------------------------------------------------------
cp "$KIT"/assets/logo.svg          public/
cp "$KIT"/assets/logo-inverse.svg  public/
cp "$KIT"/assets/logo-mark.svg     public/
cp "$KIT"/assets/logo.png          public/
cp "$KIT"/assets/logo@2x.png       public/
cp "$KIT"/assets/logo-inverse.png  public/
grn "✓ assets → public/"

cp "$KIT"/assets/icon.png        "$APPDIR/icon.png"
cp "$KIT"/assets/apple-icon.png  "$APPDIR/apple-icon.png"
grn "✓ favicon → $APPDIR/icon.png + apple-icon.png"

# favicon.ico tiene prioridad sobre icon.png en Next: si existe, el logo nuevo
# no se vería nunca.
if [[ -f "$APPDIR/favicon.ico" ]]; then
  rm "$APPDIR/favicon.ico"
  ylw "✓ borrado $APPDIR/favicon.ico (le ganaba a icon.png)"
fi

# --- 3. componente -----------------------------------------------------------
cp "$KIT"/code/logo.tsx "$ROOT/components/logo.tsx"
grn "✓ componente → $ROOT/components/logo.tsx"

# --- 4. tokens de color ------------------------------------------------------
GLOBALS="$APPDIR/globals.css"
if [[ -f "$GLOBALS" ]]; then
  if grep -q 'brand-blue' "$GLOBALS"; then
    ylw "· $GLOBALS ya tiene los tokens, lo dejo como está"
  else
    printf '\n' >> "$GLOBALS"
    cat "$KIT"/code/brand-colors.css >> "$GLOBALS"
    grn "✓ tokens → $GLOBALS"
  fi
else
  ylw "· no encontré $GLOBALS — pegá code/brand-colors.css a mano"
fi

# --- 5. el sidebar -----------------------------------------------------------
# Lo ubico por el subtítulo, que es único en todo el proyecto.
SIDEBAR="$(grep -rl 'Administradores de Consorcios' \
             --include='*.tsx' --include='*.jsx' . 2>/dev/null | head -1 || true)"

if [[ -z "$SIDEBAR" ]]; then
  ylw "· no encontré el sidebar (busqué 'Administradores de Consorcios')."
  ylw "  Aplicá code/sidebar-header.example.tsx a mano."
  exit 0
fi
grn "✓ sidebar: $SIDEBAR"

SIDEBAR="$SIDEBAR" node <<'NODE'
const fs = require("fs");
const f = process.env.SIDEBAR;
let s = fs.readFileSync(f, "utf8");
const before = s;
const note = [];

// 4a. el typo de marca: ConciliIA -> ConcilIA
if (/Concili+IA/.test(s)) {
  const fixed = s.replace(/ConciliIA/g, "ConcilIA");
  if (fixed !== s) { s = fixed; note.push('texto "ConciliIA" -> "ConcilIA"'); }
}

// 4b. el cuadro del icono -> el isotipo real.
// Matchea el <div class="... h-9 w-9 ... bg-blue-600 ...">…</div> que envuelve
// al icono de lucide, sea <Sparkles/> o un <svg> inline.
const iconBox =
  /<div\s+className="[^"]*\bh-9\s+w-9\b[^"]*bg-blue-600[^"]*"\s*>[\s\S]*?<\/div>/;
if (iconBox.test(s)) {
  s = s.replace(iconBox, '<Logo variant="mark" label="" className="h-9 w-9 shrink-0" />');
  note.push("cuadro bg-blue-600 + icono -> <Logo variant=\"mark\" />");
} else if (!/<Logo\b/.test(s)) {
  note.push("!! no encontré el cuadro del icono — revisá el header a mano");
}

// 4c. hacer el header clickeable: el <div> que envuelve al logo -> <Link href="/">
//
// Busca el <div> padre del <Logo>, haciendo matching balanceado de tags para
// encontrar su </div> real (y no el del bloque de texto que tiene adentro).
function matchingClose(str, openIdx) {
  const re = /<(\/?)div\b([^>]*)>/g;
  re.lastIndex = openIdx;
  let depth = 0;
  for (let m; (m = re.exec(str)); ) {
    if (m[1] === "/") {
      if (--depth === 0) return { start: m.index, end: re.lastIndex };
    } else if (!/\/$/.test(m[2].trim())) {
      depth++;
    }
  }
  return null;
}

const logoIdx = s.search(/<Logo\b/);
if (logoIdx !== -1 && !/<Link[^>]*>\s*<Logo\b/.test(s)) {
  // el <div ...> abierto más cercano hacia atrás cuyo cierre caiga después del Logo
  let best = null;
  for (const m of s.matchAll(/<div\b[^>]*>/g)) {
    if (m.index >= logoIdx) break;
    const close = matchingClose(s, m.index);
    if (close && close.start > logoIdx) best = { open: m, close };
  }
  if (best) {
    const cls = (best.open[0].match(/className="([^"]*)"/) || [, ""])[1];
    const extra =
      "rounded-lg outline-none transition-opacity hover:opacity-80 " +
      "focus-visible:ring-2 focus-visible:ring-[#0034FF] focus-visible:ring-offset-2 " +
      "dark:focus-visible:ring-offset-slate-950";
    const openTag =
      `<Link href="/" aria-label="ConcilIA — ir al inicio" ` +
      `className="${(cls + " " + extra).trim()}">`;
    s = s.slice(0, best.close.start) + "</Link>" + s.slice(best.close.end);
    s = s.slice(0, best.open.index) + openTag +
        s.slice(best.open.index + best.open[0].length);
    note.push('header envuelto en <Link href="/">');
  } else {
    note.push("!! no pude ubicar el <div> del header — envolvelo a mano en <Link>");
  }
}

// 4d. import de next/link
if (/<Link\b/.test(s) && !/from\s+["']next\/link["']/.test(s)) {
  s = 'import Link from "next/link";\n' + s;
  note.push("import de next/link");
}

// 4e. import del componente
if (/<Logo\b/.test(s) && !/from\s+["'][^"']*components\/logo["']/.test(s)) {
  const lastImport = [...s.matchAll(/^import .*?;$/gm)].pop();
  const line = 'import { Logo } from "@/components/logo";';
  s = lastImport
    ? s.slice(0, lastImport.index + lastImport[0].length) + "\n" + line +
      s.slice(lastImport.index + lastImport[0].length)
    : line + "\n" + s;
  note.push("import de Logo");
}

// 4f. import de Sparkles, si quedó sin uso
if (/<Logo\b/.test(s) && !/<Sparkles\b/.test(s)) {
  const m = s.match(/^import\s*\{([^}]*)\}\s*from\s*["']lucide-react["'];?$/m);
  if (m && /\bSparkles\b/.test(m[1])) {
    const kept = m[1].split(",").map(x => x.trim())
                     .filter(x => x && x !== "Sparkles");
    s = s.replace(m[0], kept.length
      ? `import { ${kept.join(", ")} } from "lucide-react";`
      : "");
    note.push("import de Sparkles (sin uso)");
  }
}

if (s !== before) {
  fs.writeFileSync(f, s);
  note.forEach(n => console.log("    - " + n));
} else {
  console.log("    · sin cambios (¿ya estaba aplicado?)");
}
NODE

echo
grn "Listo. Revisá con:  git diff"
grn "Y verificá el build: npm run build"
echo
ylw "Si alguna línea salió con '!!', ese paso no se pudo aplicar solo:"
ylw "está resuelto a mano en $KIT/code/sidebar-header.example.tsx"

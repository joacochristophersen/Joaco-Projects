import Link from "next/link";
import { Logo } from "@/components/logo";

/**
 * Reemplazo del encabezado del sidebar de conciliia-app.
 *
 * ANTES (lo que hay hoy en producción): un cuadro `bg-blue-600` con el icono
 * `Sparkles` de lucide, más el texto "ConciliIA" al lado. El bloque no era
 * clickeable.
 *
 * DESPUÉS: el isotipo real de marca, envuelto en un <Link> a "/".
 *
 * El resto del <aside> (w-64, border-r, bg-white dark:bg-slate-950) no cambia.
 */
export function SidebarHeader() {
  return (
    <Link
      href="/"
      aria-label="ConcilIA — ir al inicio"
      className="flex items-center gap-2 rounded-lg px-5 py-5 outline-none transition-opacity hover:opacity-80 focus-visible:ring-2 focus-visible:ring-[#0034FF] focus-visible:ring-offset-2 dark:focus-visible:ring-offset-slate-950"
    >
      {/* h-9 w-9 = el mismo tamaño que ocupaba el cuadro del icono anterior */}
      <Logo variant="mark" label="" className="h-9 w-9 shrink-0" />

      <div>
        <p className="text-sm font-bold leading-none text-slate-900 dark:text-slate-100">
          ConcilIA
        </p>
        <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400">
          Administradores de Consorcios
        </p>
      </div>
    </Link>
  );
}

/**
 * Variante alternativa: el lockup completo (isotipo + logotipo), sin el texto
 * suelto al lado. `h-8` deja el logotipo en ~32px de alto, dentro del rango
 * pedido (32–40px), y el ancho sale solo por el aspect-ratio del viewBox.
 *
 * `text-[#001A65]` pinta el logotipo en azul marino; en dark mode pasa a
 * blanco, porque el navy sobre slate-950 queda en 1.28:1 (ilegible).
 */
export function SidebarHeaderLockup() {
  return (
    <Link
      href="/"
      aria-label="ConcilIA — ir al inicio"
      className="flex items-center px-5 py-5 outline-none transition-opacity hover:opacity-80 focus-visible:ring-2 focus-visible:ring-[#0034FF] focus-visible:ring-offset-2 dark:focus-visible:ring-offset-slate-950"
    >
      <Logo className="h-8 w-auto text-[#001A65] dark:text-white" />
    </Link>
  );
}

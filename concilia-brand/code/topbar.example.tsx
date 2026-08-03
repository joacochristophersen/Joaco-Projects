import Link from "next/link";
import { Logo } from "@/components/logo";

/**
 * Navbar horizontal con el logo a la izquierda.
 *
 * Nota: conciliia-app hoy NO tiene un navbar superior — navega con un <aside>
 * lateral de 256px. Este componente queda acá por si querés una topbar en la
 * landing pública (donde el sidebar de la app no aplica).
 */
export function Topbar() {
  return (
    <header className="sticky top-0 z-40 w-full border-b border-slate-200 bg-white/90 backdrop-blur dark:border-slate-800 dark:bg-slate-950/90">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        {/* Logo a la izquierda, clickeable, apunta a "/" */}
        <Link
          href="/"
          aria-label="ConcilIA — ir al inicio"
          className="flex items-center rounded-md outline-none transition-opacity hover:opacity-80 focus-visible:ring-2 focus-visible:ring-[#0034FF] focus-visible:ring-offset-2 dark:focus-visible:ring-offset-slate-950"
        >
          {/*
            h-8 (32px) en mobile, h-10 (40px) desde sm. `w-auto` mantiene el
            aspect-ratio 4.16:1 del lockup, así que no se deforma nunca.
          */}
          <Logo className="h-8 w-auto text-[#001A65] sm:h-10 dark:text-white" />
        </Link>

        <nav className="flex items-center gap-6 text-sm font-medium">
          <Link
            href="/consorcios"
            className="text-slate-600 transition-colors hover:text-slate-900 dark:text-slate-400 dark:hover:text-slate-100"
          >
            Consorcios
          </Link>
        </nav>
      </div>
    </header>
  );
}

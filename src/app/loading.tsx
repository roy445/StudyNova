import { LogoLoading } from "@/components/LogoLoading";

// Route-level loading: designed SN LOGO animation (Wei 2026-12-16, robot removed).
// No grey skeleton-bar grids — the page content replaces this as soon as
// its data arrives.
export default function Loading() {
  return (
    <main className="mx-auto w-full max-w-7xl px-4 py-8 sm:px-6">
      <LogoLoading />
    </main>
  );
}

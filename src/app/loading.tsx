import { NoviLoading } from "@/components/NoviLoading";

// Route-level loading: one branded Novi moment in the teal style.
// No grey skeleton-bar grids — the page content replaces this as soon as
// its data arrives.
export default function Loading() {
  return (
    <main className="mx-auto w-full max-w-7xl px-4 py-8 sm:px-6">
      <NoviLoading />
    </main>
  );
}

/**
 * Pure carousel helpers for the homepage announcement carousel.
 * Kept free of React so they are unit-testable in the node test env.
 */

/** Milliseconds between automatic slides. */
export const CAROUSEL_ROTATE_MS = 5000;

/** Minimum horizontal swipe distance (px) that changes the slide. */
export const CAROUSEL_SWIPE_MIN_PX = 40;

export function nextCarouselIndex(current: number, total: number): number {
  if (total <= 0) return 0;
  return (current + 1) % total;
}

export function prevCarouselIndex(current: number, total: number): number {
  if (total <= 0) return 0;
  return (current - 1 + total) % total;
}

export function clampCarouselIndex(index: number, total: number): number {
  if (total <= 0) return 0;
  if (index < 0) return 0;
  if (index >= total) return total - 1;
  return index;
}

/**
 * Auto-rotation runs only when there is more than one slide, the user has
 * not paused it (hover / focus / touch), and the system does not ask for
 * reduced motion.
 */
export function shouldAutoRotateCarousel(args: {
  count: number;
  paused: boolean;
  prefersReducedMotion: boolean;
}): boolean {
  return args.count > 1 && !args.paused && !args.prefersReducedMotion;
}

/**
 * Work out a swipe direction from a touch drag. Vertical drags (scrolling)
 * and short drags do nothing so the page keeps scrolling normally.
 */
export function swipeCarouselDirection(
  deltaX: number,
  deltaY: number,
  minDistancePx: number = CAROUSEL_SWIPE_MIN_PX,
): "next" | "prev" | null {
  if (Math.abs(deltaX) < minDistancePx) return null;
  if (Math.abs(deltaY) > Math.abs(deltaX)) return null;
  return deltaX < 0 ? "next" : "prev";
}

"use client";

import { useEffect, useRef, useState } from "react";

/**
 * Single-line text that marquees only when it actually overflows.
 * Short text renders statically; long text scrolls slowly, pauses on
 * hover/focus/touch, and falls back to ellipsis under reduced motion.
 */
export function MarqueeText({ text, className = "" }: { text: string; className?: string }) {
  const boxRef = useRef<HTMLSpanElement>(null);
  const innerRef = useRef<HTMLSpanElement>(null);
  const [overflow, setOverflow] = useState(false);
  const [duration, setDuration] = useState(12);

  useEffect(() => {
    const box = boxRef.current;
    const inner = innerRef.current;
    if (!box || !inner) return;
    const measure = () => {
      const over = inner.scrollWidth > box.clientWidth + 1;
      setOverflow(over);
      if (over) setDuration(Math.max(8, inner.scrollWidth / 28));
    };
    measure();
    const ro = typeof ResizeObserver !== "undefined" ? new ResizeObserver(measure) : null;
    ro?.observe(box);
    return () => ro?.disconnect();
  }, [text]);

  return (
    <span
      ref={boxRef}
      title={text}
      aria-label={text}
      data-marquee={overflow ? "scrolling" : "static"}
      className={`marquee-text block overflow-hidden whitespace-nowrap ${className}`}
    >
      <span
        ref={innerRef}
        aria-hidden={overflow || undefined}
        className={overflow ? "marquee-text-track inline-block" : "inline-block max-w-full truncate align-bottom"}
        style={overflow ? { animationDuration: `${duration}s` } : undefined}
      >
        {text}
        {overflow && <span aria-hidden="true" className="px-6">•</span>}
        {overflow && text}
        {overflow && <span aria-hidden="true" className="px-6">•</span>}
      </span>
    </span>
  );
}

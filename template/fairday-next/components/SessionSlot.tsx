'use client';

import { useSyncExternalStore, type ReactNode } from 'react';

interface SessionSlotProps {
  /** Start of the day with its time zone. */
  start: string;
  /** Minutes from the start of the day. */
  from: number;
  minutes: number;
  children: ReactNode;
}

function subscribeToClock(onTick: () => void): () => void {
  const timer = setInterval(onTick, 30_000);
  return () => clearInterval(timer);
}

/** Marks the session that is running right now. */
export function SessionSlot({ start, from, minutes, children }: SessionSlotProps) {
  const isRunning = useSyncExternalStore(
    subscribeToClock,
    () => {
      const passed = (Date.now() - new Date(start).getTime()) / 60_000;
      return passed >= from && passed < from + minutes;
    },
    () => false,
  );

  return (
    <article className="slot" data-now={isRunning || undefined}>
      {children}
    </article>
  );
}

"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import GiftEventCard, { type UserGiftEvent } from "@/components/GiftEventCard";
import { Modal } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";
import type { GiftEventWindow } from "@/server/giftbox";

type MyClaim = { prizeId: string; prizeLabel: string; claimDate: string; grantedAt: string } | null;

type GiftboxStatus = {
  event: UserGiftEvent | null;
  upcoming: UserGiftEvent | null;
  window: GiftEventWindow | null;
  canOpen: boolean;
  popup: { show: boolean; eventId: string | null };
  myClaim: MyClaim;
};

/**
 * Gift event popup: after the owner publishes a gift event, it pops up
 * the next time a user logs in or comes online (and a notification is
 * sent at publish time). Shown once per event per user — closing it (or
 * drawing) dismisses it via POST /giftbox/popup-dismiss, which marks the
 * gift notification read. The status fetch re-runs when the tab comes
 * back online or becomes visible (useApi already listens for those
 * events), so a user who was offline when the event was published still
 * sees it. After drawing, the modal stays open to show the prize; the
 * status reload clears the popup flag because drawsLeft becomes 0.
 */
export default function GiftEventPopup() {
  const status = useApi<GiftboxStatus>("/giftbox/status");
  const [open, setOpen] = useState(false);
  const shownEventId = useRef<string | null>(null);

  const close = useCallback(() => {
    setOpen(false);
    const eventId = shownEventId.current;
    if (eventId) {
      shownEventId.current = null;
      void apiPost("/giftbox/popup-dismiss", { eventId }).catch(() => undefined);
    }
  }, []);

  useEffect(() => {
    if (!status.data?.popup.show || !status.data.popup.eventId) return;
    if (shownEventId.current === status.data.popup.eventId) return;
    shownEventId.current = status.data.popup.eventId;
    setOpen(true);
  }, [status.data]);

  if (!open || !status.data) return null;
  const data = status.data;
  return (
    <Modal open={open} onClose={close} title="🎁 禮物活動">
      <GiftEventCard
        event={data.event}
        upcoming={data.upcoming}
        canOpen={data.canOpen}
        myClaim={data.myClaim}
        onOpened={() => void status.reload()}
      />
    </Modal>
  );
}

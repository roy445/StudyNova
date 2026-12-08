"use client";

import { useCallback, useEffect, useState } from "react";
import { apiGet, apiPost, errorMessage } from "@/lib/api";

/**
 * Zone PK UI (IELTS / TOEIC) — standalone; the integration agent mounts
 * it into the zone pages.
 *
 * Friend-invite PK is the ONLY mode (Wei 2026-12-07): stranger
 * matchmaking and bot PK were both removed — there is no mode picker
 * and no bot UI in this component.
 *
 * HONEST LABELLING: this is an ASYNC challenge, never presented as
 * same-time play. The label below mirrors ZONE_PK_ASYNC_LABEL in
 * src/server/zone-pk.ts
 * (duplicated as a literal on purpose: the client bundle must never
 * import the server module). Both players complete the same listening
 * set on their own time; scores come from real listening_attempts rows
 * looked up server-side by attemptId — the client never sends a score.
 * While waiting for the other side, state is refreshed by polling
 * (5s); there is no persistent connection and scores arrive by
 * polling, not by a push feed.
 */
export const ZONE_PK_ASYNC_LABEL = "非同步挑戰（先做完、再比成績）";
const ZONE_PK_ASYNC_NOTE =
  "這不是即時對戰：雙方在各自的時間完成同一份聽力，成績來自真實作答紀錄，完成後才比成績。";

export type ZonePkProps = {
  /** Which zone this PK belongs to. */
  zone: "ielts" | "toeic";
  /** Listening set to play on. Required to create a challenge. */
  setId?: string;
  /** Human-readable set title, shown in the header when provided. */
  setTitle?: string;
  /**
   * The attemptId of the current user's just-finished listening
   * attempt (returned by POST /listening/sets/:id/submit). The parent
   * passes it in; ZonePk submits it server-side for scoring.
   */
  attemptId?: string | null;
  /** Called when the user taps "去做聽力" — parent starts the set. */
  onStartListening?: () => void;
  onClose?: () => void;
};

type ChallengeState = {
  id: string;
  zone: string;
  setId: string;
  mode: string;
  roomCode: string | null;
  status: string;
  hostUserId: string;
  hostDisplayName: string;
  opponentUserId: string | null;
  opponentDisplayName: string | null;
  hostEntry: { score: number; total: number } | null;
  opponentEntry: { score: number; total: number } | null;
  winnerUserId: string | null;
  isDraw: boolean;
  outcome: "pending" | "host" | "opponent" | "draw";
  finishedAt: string | null;
};

type ChallengeResponse = { challenge: ChallengeState; joined?: boolean };

function roomLink(zone: string, roomCode: string): string {
  return `${window.location.origin}/${zone}/pk?room=${roomCode}`;
}

export default function ZonePk({ zone, setId, setTitle, attemptId, onStartListening, onClose }: ZonePkProps) {
  const [friendCode, setFriendCode] = useState("");
  const [challenge, setChallenge] = useState<ChallengeState | null>(null);
  const [online, setOnline] = useState<number | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [copied, setCopied] = useState(false);

  const loadChallenge = useCallback(async (id: string) => {
    const res = await apiGet<ChallengeResponse>(`/zones/pk/${id}`, { fresh: true });
    setChallenge(res.challenge);
    return res.challenge;
  }, []);

  // Presence reuse: show how many people are online right now (from the
  // existing PK presence heartbeat — a count only, NOT an opponent feed).
  useEffect(() => {
    let cancelled = false;
    void apiGet<{ online: number }>("/pk/presence/summary", { fresh: true })
      .then((res) => {
        if (!cancelled) setOnline(res.online);
      })
      .catch(() => {
        if (!cancelled) setOnline(null);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  // Async polling: while the challenge is unfinished, refresh state
  // every 5s so the other side's submitted score appears. This is
  // polling, not a persistent connection.
  useEffect(() => {
    if (!challenge || challenge.status === "finished") return;
    const timer = window.setInterval(() => {
      void loadChallenge(challenge.id).catch(() => undefined);
    }, 5000);
    return () => window.clearInterval(timer);
  }, [challenge, loadChallenge]);

  async function create() {
    if (!setId) {
      setError("請先在專區選擇一份聽力練習，再開始 PK。");
      return;
    }
    setBusy(true);
    setError("");
    try {
      const res = await apiPost<ChallengeResponse>("/zones/pk/challenge", {
        zone,
        setId,
        mode: "friend",
        friendCode: friendCode.trim() ? friendCode.trim().toUpperCase() : undefined,
      });
      setChallenge(res.challenge);
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function submitMyScore() {
    if (!challenge || !attemptId) return;
    setBusy(true);
    setError("");
    try {
      const res = await apiPost<ChallengeResponse>(`/zones/pk/${challenge.id}/submit`, { attemptId });
      setChallenge(res.challenge);
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function copyRoomLink() {
    if (!challenge?.roomCode) return;
    const link = roomLink(zone, challenge.roomCode);
    try {
      await navigator.clipboard.writeText(link);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 2000);
    } catch {
      setError(`複製失敗，請手動分享連結：${link}`);
    }
  }

  const finished = challenge?.status === "finished";
  const opponentName = challenge?.opponentDisplayName ?? "等待朋友加入……";
  const opponentScore = challenge?.opponentEntry?.score ?? null;
  const opponentTotal = challenge?.opponentEntry?.total ?? null;
  const winnerName = finished
    ? challenge?.isDraw
      ? "平手"
      : challenge?.outcome === "host"
        ? challenge.hostDisplayName
        : opponentName
    : null;

  return (
    <section aria-label="專區 PK" style={{ border: "1px solid var(--border, #ddd)", borderRadius: 12, padding: 16 }}>
      <header style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 12 }}>
        <div>
          <h2 style={{ margin: 0 }}>⚔️ {zone.toUpperCase()} PK — 邀請朋友</h2>
          {setTitle ? <p style={{ margin: "4px 0 0" }}>{setTitle}</p> : null}
          <p style={{ margin: "8px 0 0", fontWeight: 600 }}>{ZONE_PK_ASYNC_LABEL}</p>
          <p style={{ margin: "4px 0 0", fontSize: 14 }}>{ZONE_PK_ASYNC_NOTE}</p>
          {online !== null ? <p style={{ margin: "4px 0 0", fontSize: 13 }}>目前線上 {online} 人</p> : null}
        </div>
        {onClose ? (
          <button type="button" onClick={onClose} aria-label="關閉 PK" style={{ minHeight: 44, minWidth: 44 }}>
            ✕
          </button>
        ) : null}
      </header>

      {error ? (
        <p role="alert" style={{ color: "#b3261e" }}>
          {error}
        </p>
      ) : null}

      {!challenge ? (
        <div style={{ marginTop: 16 }}>
          <label style={{ display: "block" }}>
            加入朋友的房號（留空＝建立新房間）
            <input
              value={friendCode}
              onChange={(e) => setFriendCode(e.target.value.toUpperCase().replace(/[^A-Z0-9]/g, "").slice(0, 6))}
              placeholder="例如 AB12CD"
              maxLength={6}
              style={{ display: "block", marginTop: 4, padding: 8, width: "100%", maxWidth: 220, textTransform: "uppercase" }}
            />
          </label>

          <p style={{ fontSize: 13, margin: "12px 0 0" }}>
            建立房間後把連結分享給朋友，對方加入同一場比賽，各自完成同一份聽力後比真實成績。
          </p>
          <button
            type="button"
            onClick={() => void create()}
            disabled={busy || !setId}
            className="zone-pk-create"
            style={{
              marginTop: 12,
              padding: "10px 16px",
              minHeight: 48,
              borderRadius: 8,
              background: zone === "ielts" ? "rgba(34,211,238,.18)" : "rgba(167,139,250,.18)",
              border: zone === "ielts" ? "1px solid rgba(34,211,238,.6)" : "1px solid rgba(167,139,250,.6)",
              color: zone === "ielts" ? "#a5f3fc" : "#ddd6fe",
              fontWeight: 700,
              cursor: busy || !setId ? "not-allowed" : "pointer",
            }}
          >
            {busy ? "建立中……" : friendCode.trim() ? "加入好友房" : "建立好友房"}
          </button>
          {!setId ? <p style={{ fontSize: 13 }}>請先選擇一份聽力練習。</p> : null}
        </div>
      ) : (
        <div style={{ marginTop: 16 }}>
          {challenge.roomCode && challenge.status !== "finished" ? (
            <div style={{ marginBottom: 12 }}>
              <p style={{ margin: "0 0 4px" }}>
                房號：<strong>{challenge.roomCode}</strong>
              </p>
              <button type="button" onClick={() => void copyRoomLink()}>
                {copied ? "已複製連結 ✓" : "複製邀請連結"}
              </button>
              <p style={{ fontSize: 13, margin: "4px 0 0" }}>
                連結：/{zone}/pk?room={challenge.roomCode}（一個房號只對應這一場比賽）
              </p>
            </div>
          ) : null}

          <div className="zone-pk-scores">
            <div style={{ border: "1px solid var(--border, #ddd)", borderRadius: 8, padding: 12 }}>
              <p style={{ margin: 0, fontWeight: 600 }}>{challenge.hostDisplayName}</p>
              <p style={{ margin: "8px 0 0", fontSize: 24 }}>
                {challenge.hostEntry ? `${challenge.hostEntry.score} / ${challenge.hostEntry.total}` : "尚未完成"}
              </p>
              <p style={{ margin: "4px 0 0", fontSize: 13 }}>成績來自真實作答紀錄</p>
            </div>
            <div style={{ border: "1px solid var(--border, #ddd)", borderRadius: 8, padding: 12 }}>
              <p style={{ margin: 0, fontWeight: 600 }}>{opponentName}</p>
              <p style={{ margin: "8px 0 0", fontSize: 24 }}>
                {opponentScore !== null && opponentTotal !== null ? `${opponentScore} / ${opponentTotal}` : "尚未完成"}
              </p>
              <p style={{ margin: "4px 0 0", fontSize: 13 }}>對方完成後，成績會在這裡出現（每 5 秒更新）</p>
            </div>
          </div>

          {finished && winnerName ? (
            <p role="status" style={{ marginTop: 12, fontSize: 18, fontWeight: 700 }}>
              {challenge.isDraw ? "🤝 平手！" : `🏆 ${winnerName} 獲勝！`}
            </p>
          ) : null}

          {!finished ? (
            <div style={{ marginTop: 12, display: "flex", gap: 8, flexWrap: "wrap" }}>
              {onStartListening ? (
                <button type="button" onClick={onStartListening}>
                  去做聽力
                </button>
              ) : null}
              <button type="button" onClick={() => void submitMyScore()} disabled={busy || !attemptId || Boolean(challenge.hostEntry)}>
                {challenge.hostEntry ? "成績已送出" : attemptId ? "送出我的成績" : "完成聽力後再送出成績"}
              </button>
              <button type="button" onClick={() => void loadChallenge(challenge.id)} disabled={busy}>
                重新整理
              </button>
            </div>
          ) : null}
          {!finished && challenge.status === "waiting" ? (
            <p style={{ fontSize: 13 }}>等待朋友加入……本頁每 5 秒自動更新一次。</p>
          ) : null}
        </div>
      )}
    </section>
  );
}

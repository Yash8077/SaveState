import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { X } from "lucide-react";
import { getBearerToken } from "@/lib/auth/client";
import { useMounted } from "@/hooks/use-mounted";
import {
  psnBannerDismissKey,
  psnBannerText,
  psnBannerVisible,
  readDismissed,
  readPsnAuth,
  writeDismissed,
} from "@/lib/psn-banner";

async function loadPsnAuth(signal?: AbortSignal) {
  const headers = new Headers({ Accept: "application/json" });
  const token = getBearerToken();
  if (token) headers.set("Authorization", `Bearer ${token}`);
  const res = await fetch("/api/sync/status", {
    signal,
    headers,
    credentials: "include",
  });
  if (!res.ok) return null;
  const body = (await res.json()) as { psnAuth?: unknown };
  return readPsnAuth(body.psnAuth);
}

export function PsnSessionBanner() {
  const mounted = useMounted();
  const query = useQuery({
    queryKey: ["psn-auth"],
    queryFn: ({ signal }) => loadPsnAuth(signal),
    staleTime: 60_000,
  });
  const status = query.data ?? null;
  const key = status ? psnBannerDismissKey(status, new Date()) : null;
  const [closed, setClosed] = useState<string | null>(null);
  const dismissed = mounted && (closed === key || readDismissed(key));
  if (!mounted || !psnBannerVisible(status, dismissed) || !status) return null;
  const text = psnBannerText(status);
  if (!text || !key) return null;
  const expired = status.state === "expired";

  return (
    <div
      className={
        expired
          ? "flex items-start gap-3 rounded-2xl bg-dropped/12 px-4 py-3 text-sm text-dropped"
          : "flex items-start gap-3 rounded-2xl bg-hold/15 px-4 py-3 text-sm text-fg"
      }
    >
      <p className="min-w-0 flex-1 leading-relaxed">{text}</p>
      <button
        type="button"
        aria-label="Dismiss"
        className="grid size-8 shrink-0 place-items-center rounded-full text-muted hover:bg-bg/40"
        onClick={() => {
          writeDismissed(key);
          setClosed(key);
        }}
      >
        <X className="size-4" />
      </button>
    </div>
  );
}

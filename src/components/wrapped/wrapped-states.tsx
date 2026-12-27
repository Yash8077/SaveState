import { Link } from "@tanstack/react-router";
import { AlertCircle, ArrowLeft, CalendarClock, RotateCcw, Sparkles } from "lucide-react";

export function WrappedNotReadyState({
  year,
  availableAt,
  availableYears = [],
  onSelectYear,
  onPreviewSample,
}: {
  year: number;
  availableAt: string;
  availableYears?: readonly number[];
  onSelectYear?: (year: number) => void;
  onPreviewSample?: () => void;
}) {
  const formattedDate = formatArrivalDate(availableAt);
  return (
    <div
      className="flex min-h-dvh w-full flex-col items-center justify-center px-6 text-center"
      style={{ backgroundColor: "var(--w-stage-bg)", color: "var(--w-text)" }}
    >
      <div
        className="w-full max-w-md rounded-3xl border p-7"
        style={{
          backgroundColor: "var(--w-panel-high)",
          borderColor: "var(--w-border)",
        }}
      >
        <div
          className="mx-auto mb-4 grid size-14 place-items-center rounded-full"
          style={{
            backgroundColor: "var(--w-panel)",
            color: "var(--w-accent-a)",
          }}
        >
          <CalendarClock className="size-6" />
        </div>
        <h1 className="text-xl font-black tracking-tight">
          Wrapped isn&apos;t ready yet
        </h1>
        <p className="mt-2 text-sm leading-relaxed" style={{ color: "var(--w-text-muted)" }}>
          {year} opens on{" "}
          <strong style={{ color: "var(--w-text)" }}>15 December</strong> as{" "}
          {year} so far, keeps updating through 7 Jan, and locks at 00:00 IST on 8 Jan.
          <span className="sr-only">{formattedDate}</span>
        </p>

        {availableYears.length > 0 && onSelectYear && (
          <div className="mt-5">
            <p
              className="mb-2 text-[11px] font-bold uppercase tracking-wider"
              style={{ color: "var(--w-text-muted)" }}
            >
              Past years
            </p>
            <div className="flex flex-wrap justify-center gap-2">
              {availableYears.map((yr) => (
                <button
                  key={yr}
                  type="button"
                  onClick={() => onSelectYear(yr)}
                  className="inline-flex h-10 items-center rounded-full border px-4 text-sm font-bold tabular-nums"
                  style={{
                    borderColor: "var(--w-border)",
                    color: "var(--w-text)",
                    backgroundColor: "var(--w-panel)",
                  }}
                >
                  {yr}
                </button>
              ))}
            </div>
          </div>
        )}

        <div className="mt-6 flex flex-wrap items-center justify-center gap-2.5">
          {import.meta.env.DEV && onPreviewSample && (
            <button
              type="button"
              onClick={onPreviewSample}
              className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full px-5 text-sm font-bold"
              style={{
                backgroundColor: "var(--w-accent-a)",
                color: "var(--w-on-accent-a)",
              }}
            >
              <span>DEV Preview</span>
            </button>
          )}
          <Link
            to="/stats"
            className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border px-5 text-sm font-bold"
            style={{
              borderColor: "var(--w-border)",
              color: "var(--w-text)",
            }}
          >
            <ArrowLeft className="size-4" />
            <span>Back to Stats</span>
          </Link>
        </div>
      </div>
    </div>
  );
}

function formatArrivalDate(iso: string): string {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso.trim());
  if (!m) return iso;
  const dt = new Date(Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3])));
  return new Intl.DateTimeFormat("en-IN", {
    day: "numeric",
    month: "short",
    year: "numeric",
    timeZone: "UTC",
  }).format(dt);
}

export function WrappedLoadingSkeleton() {
  return (
    <div
      className="flex min-h-dvh w-full flex-col items-center justify-center px-6"
      style={{ backgroundColor: "var(--w-stage-bg)", color: "var(--w-text)" }}
    >
      <div className="w-full max-w-md space-y-5 text-center">
        <div
          className="mx-auto h-8 w-56 rounded-lg opacity-45 motion-safe:animate-pulse"
          style={{ backgroundColor: "var(--w-panel-high)" }}
        />
        <div
          className="mx-auto size-32 rounded-full opacity-45 motion-safe:animate-pulse"
          style={{ backgroundColor: "var(--w-panel-high)" }}
        />
        <div
          className="mx-auto h-14 w-64 rounded-2xl opacity-35 motion-safe:animate-pulse"
          style={{ backgroundColor: "var(--w-panel)" }}
        />
      </div>
    </div>
  );
}

export function WrappedEmptyState({
  year,
  onPreviewSample,
}: {
  year: number;
  onPreviewSample: () => void;
}) {
  return (
    <div
      className="flex min-h-dvh w-full flex-col items-center justify-center px-6 text-center"
      style={{ backgroundColor: "var(--w-stage-bg)", color: "var(--w-text)" }}
    >
      <div
        className="w-full max-w-md rounded-3xl border p-7"
        style={{
          backgroundColor: "var(--w-panel-high)",
          borderColor: "var(--w-border)",
        }}
      >
        <div
          className="mx-auto mb-4 grid size-14 place-items-center rounded-full"
          style={{
            backgroundColor: "var(--w-panel)",
            color: "var(--w-accent-a)",
          }}
        >
          <Sparkles className="size-6" />
        </div>
        <h1 className="text-xl font-black tracking-tight">
          Not enough play data for {year} yet
        </h1>
        <p className="mt-2 text-sm" style={{ color: "var(--w-text-muted)" }}>
          Log a few sessions or sync your PlayStation history, and your {year}{" "}
          Wrap-Up will build automatically.
        </p>

        <div className="mt-6 flex flex-wrap items-center justify-center gap-2.5">
          {import.meta.env.DEV && (
            <button
              type="button"
              onClick={onPreviewSample}
              className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full px-5 text-sm font-bold"
              style={{
                backgroundColor: "var(--w-accent-a)",
                color: "var(--w-on-accent-a)",
              }}
            >
              <span>Preview 2026 Fixture</span>
            </button>
          )}
          <Link
            to="/stats"
            className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border px-5 text-sm font-bold"
            style={{
              borderColor: "var(--w-border)",
              color: "var(--w-text)",
            }}
          >
            <ArrowLeft className="size-4" />
            <span>Back to Stats</span>
          </Link>
        </div>
      </div>
    </div>
  );
}

export function WrappedErrorState({
  message,
  onRetry,
}: {
  message: string;
  onRetry: () => void;
}) {
  return (
    <div
      className="flex min-h-dvh w-full flex-col items-center justify-center px-6 text-center"
      style={{ backgroundColor: "var(--w-stage-bg)", color: "var(--w-text)" }}
    >
      <div
        className="w-full max-w-md rounded-3xl border p-7"
        style={{
          backgroundColor: "var(--w-panel-high)",
          borderColor: "var(--w-border)",
        }}
      >
        <div
          className="mx-auto mb-4 grid size-14 place-items-center rounded-full"
          style={{
            backgroundColor: "var(--w-panel)",
            color: "var(--w-accent-c)",
          }}
        >
          <AlertCircle className="size-6" />
        </div>
        <h1 className="text-xl font-black tracking-tight">
          Could not load your Wrap-Up
        </h1>
        <p className="mt-2 text-sm" style={{ color: "var(--w-text-muted)" }}>
          {message}
        </p>
        <div className="mt-6 flex flex-wrap items-center justify-center gap-2.5">
          <button
            type="button"
            onClick={onRetry}
            className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full px-5 text-sm font-bold"
            style={{
              backgroundColor: "var(--w-accent-a)",
              color: "var(--w-on-accent-a)",
            }}
          >
            <RotateCcw className="size-4" />
            <span>Retry</span>
          </button>
          <Link
            to="/stats"
            className="inline-flex h-11 min-w-11 items-center gap-2 rounded-full border px-5 text-sm font-bold"
            style={{
              borderColor: "var(--w-border)",
              color: "var(--w-text)",
            }}
          >
            <ArrowLeft className="size-4" />
            <span>Back to Stats</span>
          </Link>
        </div>
      </div>
    </div>
  );
}

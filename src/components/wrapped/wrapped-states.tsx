import { Link } from "@tanstack/react-router";
import { AlertCircle, ArrowLeft, RotateCcw, Sparkles } from "lucide-react";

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

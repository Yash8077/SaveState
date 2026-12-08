import { useEffect, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Check, Link2, Search, X } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { searchGames } from "@/lib/api";
import type { CatalogGame } from "@/lib/types";
import { cn, pickPortraitCover, ratingLabel } from "@/lib/utils";

function cleanInitialQuery(raw: string): string {
  return raw.replace(/[™®©]/g, " ").replace(/\s+/g, " ").trim();
}

export function GameLinkPicker({
  entryTitle,
  subtitle,
  currentCatalogId,
  currentLinkedTitle,
  saving,
  error,
  onSelect,
  onClose,
}: {
  entryTitle: string;
  subtitle?: string | null;
  currentCatalogId?: string | null;
  currentLinkedTitle?: string | null;
  saving?: boolean;
  error?: string | null;
  onSelect: (game: CatalogGame) => Promise<void> | void;
  onClose: () => void;
}) {
  const [query, setQuery] = useState(() => cleanInitialQuery(entryTitle));
  const [debounced, setDebounced] = useState(() => cleanInitialQuery(entryTitle));

  useEffect(() => {
    const timer = window.setTimeout(() => {
      setDebounced(query.trim());
    }, 250);
    return () => window.clearTimeout(timer);
  }, [query]);

  useEffect(() => {
    function onKeyDown(e: KeyboardEvent) {
      if (e.key === "Escape" && !saving) onClose();
    }
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [onClose, saving]);

  const search = useQuery({
    queryKey: ["catalog-link-search", debounced],
    queryFn: ({ signal }) => searchGames(debounced, signal),
    enabled: debounced.length >= 2,
    staleTime: 5 * 60_000,
  });

  const results = search.data ?? [];

  return (
    <div
      className="fixed inset-0 z-50 grid place-items-end bg-black/55 p-0 sm:place-items-center sm:p-4"
      onClick={() => {
        if (!saving) onClose();
      }}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-label={`Change linked game for ${entryTitle}`}
        className="flex max-h-[90dvh] w-full max-w-lg flex-col overflow-hidden rounded-t-2xl bg-elevated p-5 sm:rounded-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="mx-auto mb-4 h-1 w-10 shrink-0 rounded-full bg-border sm:hidden" />

        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0">
            <p className="text-xs font-medium uppercase tracking-wide text-faint">
              Change linked game
            </p>
            <h2 className="mt-1 truncate text-lg font-medium">{entryTitle}</h2>
            {subtitle || currentLinkedTitle ? (
              <p className="mt-0.5 truncate text-xs text-muted">
                {[
                  subtitle,
                  currentLinkedTitle
                    ? `Currently linked: ${currentLinkedTitle}`
                    : currentCatalogId
                      ? `Currently linked: ${currentCatalogId}`
                      : "Not linked yet",
                ]
                  .filter(Boolean)
                  .join(" · ")}
              </p>
            ) : null}
          </div>
          <button
            type="button"
            disabled={saving}
            onClick={onClose}
            aria-label="Close"
            className="grid size-10 shrink-0 place-items-center rounded-full text-muted transition hover:bg-subtle hover:text-fg"
          >
            <X className="size-4" />
          </button>
        </div>

        <div className="relative mt-4">
          <Search className="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-faint" />
          <Input
            autoFocus
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search catalog by game title…"
            className="h-11 rounded-2xl border-b-0 bg-subtle pr-4 pl-10 text-sm"
          />
        </div>

        {error ? (
          <p className="mt-3 rounded-xl bg-dropped/15 px-3 py-2 text-xs text-dropped">
            {error}
          </p>
        ) : null}

        <div className="mt-4 min-h-0 flex-1 space-y-2 overflow-y-auto pr-1">
          {debounced.length < 2 ? (
            <p className="py-8 text-center text-sm text-muted">
              Type at least 2 characters to search the game catalog.
            </p>
          ) : search.isLoading ? (
            <div className="space-y-2">
              {Array.from({ length: 4 }, (_, i) => (
                <div
                  key={i}
                  className="flex items-center gap-3 rounded-2xl bg-subtle p-2.5"
                >
                  <Skeleton className="h-14 w-10 shrink-0 rounded-lg" />
                  <div className="flex-1 space-y-2">
                    <Skeleton className="h-3.5 w-2/3" />
                    <Skeleton className="h-2.5 w-1/3" />
                  </div>
                </div>
              ))}
            </div>
          ) : search.isError ? (
            <p className="py-8 text-center text-sm text-muted">
              Catalog search failed. Try again in a moment.
            </p>
          ) : results.length === 0 ? (
            <p className="py-8 text-center text-sm text-muted">
              No catalog games matched “{debounced}”.
            </p>
          ) : (
            results.map((game) => {
              const cover = pickPortraitCover(
                game.coverUrl,
                game.capsuleUrl,
                game.headerUrl,
              );
              const isCurrent = game.id === currentCatalogId;
              return (
                <button
                  key={game.id}
                  type="button"
                  disabled={saving}
                  onClick={() => void onSelect(game)}
                  className={cn(
                    "flex w-full items-center gap-3 rounded-2xl p-2.5 text-left transition",
                    isCurrent
                      ? "bg-accent/15 ring-1 ring-accent/40"
                      : "bg-subtle hover:bg-border",
                  )}
                >
                  <div className="h-14 w-10 shrink-0 overflow-hidden rounded-lg bg-elevated">
                    {cover ? (
                      <img
                        src={cover}
                        alt=""
                        referrerPolicy="no-referrer"
                        className="size-full object-cover"
                      />
                    ) : null}
                  </div>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold">{game.title}</p>
                    <p className="mt-0.5 truncate text-xs text-muted">
                      {[
                        game.platforms.slice(0, 3).join(", "),
                        game.metacritic ? `★ ${ratingLabel(game.metacritic)}` : null,
                      ]
                        .filter(Boolean)
                        .join(" · ") || game.id}
                    </p>
                  </div>
                  <span
                    className={cn(
                      "inline-flex shrink-0 items-center gap-1 rounded-full px-2.5 py-1 text-xs font-medium",
                      isCurrent
                        ? "bg-accent text-accent-fg"
                        : "bg-elevated text-muted",
                    )}
                  >
                    {isCurrent ? (
                      <>
                        <Check className="size-3" />
                        Linked
                      </>
                    ) : (
                      <>
                        <Link2 className="size-3" />
                        Link
                      </>
                    )}
                  </span>
                </button>
              );
            })
          )}
        </div>

        <div className="mt-4 flex justify-end border-t border-border pt-3">
          <Button
            variant="ghost"
            size="sm"
            disabled={saving}
            onClick={onClose}
          >
            Cancel
          </Button>
        </div>
      </div>
    </div>
  );
}

import { GAME_TYPE } from "./game-type.ts";

/** Accept an IGDB hit only when the token sets are this close. */
export const TITLE_MATCH_MIN_SIMILARITY = 0.8;

const TRAILING_TOKENS = [
  "deluxe edition",
  "ultimate edition",
  "standard edition",
  "ps5",
  "ps4",
  "digital",
];

/**
 * Comparable game title. Numerals stay numerals: "8" is not rewritten as "viii".
 * "TEKKEN™8" becomes "tekken 8".
 */
export function normalizeTitle(raw: string): string {
  const folded = raw
    .replace(/[™®©]/g, " ")
    .normalize("NFKD")
    .replace(/\p{M}/gu, "")
    .replace(/['’]/g, "")
    .toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, " ")
    .replace(/\s+/g, " ")
    .trim();
  const stripped = stripTrailingTokens(folded);
  return stripped
    .replace(/(\p{L})(\p{N})/gu, "$1 $2")
    .replace(/(\p{N})(\p{L})/gu, "$1 $2")
    .replace(/\s+/g, " ")
    .trim();
}

/** Space-insensitive key so "tekken 8" and "tekken8" are the same title. */
export function compactTitle(raw: string): string {
  return normalizeTitle(raw).replace(/ /g, "");
}

export function titleSimilarity(left: string, right: string): number {
  const a = new Set(normalizeTitle(left).split(" ").filter(Boolean));
  const b = new Set(normalizeTitle(right).split(" ").filter(Boolean));
  if (!a.size || !b.size) return 0;
  let shared = 0;
  for (const token of a) if (b.has(token)) shared += 1;
  const union = a.size + b.size - shared;
  return union === 0 ? 0 : shared / union;
}

export type TitleCandidate = {
  title: string;
  gameType?: number | null;
};

/**
 * Best catalog hit at or above {@link TITLE_MATCH_MIN_SIMILARITY}.
 * A main game (or an unknown type) beats a remaster, port, or edition
 * when both clear the threshold. DLC and bundles should already have
 * been removed by the IGDB search filter.
 */
export function pickTitleMatch<T extends TitleCandidate>(
  query: string,
  hits: T[],
): { hit: T; score: number } | null {
  let best: { hit: T; score: number } | null = null;
  for (const hit of hits) {
    const score = titleSimilarity(query, hit.title);
    if (score < TITLE_MATCH_MIN_SIMILARITY) continue;
    if (!best || betterTitleHit(hit, score, best.hit, best.score)) {
      best = { hit, score };
    }
  }
  return best;
}

function betterTitleHit(
  next: TitleCandidate,
  nextScore: number,
  current: TitleCandidate,
  currentScore: number,
): boolean {
  const nextMain = isMainTitle(next.gameType);
  const currentMain = isMainTitle(current.gameType);
  if (nextMain !== currentMain) return nextMain;
  return nextScore > currentScore;
}

function isMainTitle(gameType: number | null | undefined): boolean {
  return gameType == null || gameType === GAME_TYPE.main_game;
}

function stripTrailingTokens(value: string): string {
  let current = value;
  let changed = true;
  while (changed && current) {
    changed = false;
    for (const token of TRAILING_TOKENS) {
      if (current === token) return "";
      const suffix = ` ${token}`;
      if (current.endsWith(suffix)) {
        current = current.slice(0, -suffix.length).trim();
        changed = true;
        break;
      }
    }
  }
  return current;
}

import { trophyTierSrc, trophyTiers } from "@/components/trophy-tier";
import { hasTrophySection, streakLabel, type WrappedData } from "@/lib/wrapped-derived";
import {
  SHARE_DIMENSIONS,
  type ShareCardFormat,
  type ShareCardVariant,
  drawCoverImage,
  drawPill,
  drawPosterBox,
  loadBitmap,
  roundRectPath,
} from "./wrapped-share-canvas";
import { renderSummaryCardPng } from "./wrapped-share-summary";

export type ShareCardLayout = "poster" | "summary";

export {
  SHARE_DIMENSIONS,
  type ShareCardFormat,
  type ShareCardVariant,
  buildShareVariants,
} from "./wrapped-share-canvas";

export async function renderShareCardPng(
  data: WrappedData,
  variant: ShareCardVariant,
  format: ShareCardFormat = "story",
): Promise<Blob> {
  const { width, height } = SHARE_DIMENSIONS[format];
  const isStory = format === "story";
  const canvas = document.createElement("canvas");
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext("2d");
  if (!ctx) throw new Error("Canvas context unavailable");

  const posters = data.topGames.slice(0, isStory ? 5 : 4);
  const showTrophies = hasTrophySection(data) && Boolean(data.trophies);
  const [posterBitmaps, trophyBitmaps] = await Promise.all([
    Promise.all(posters.map((g) => (g.coverUrl ? loadBitmap(g.coverUrl) : Promise.resolve(null)))),
    showTrophies
      ? Promise.all(trophyTiers.map((tier) => loadBitmap(trophyTierSrc(tier))))
      : Promise.resolve([null, null, null, null]),
  ]);

  // 1. Blurred full-bleed top-game cover backdrop (safe gradient fallback)
  ctx.fillStyle = variant.bg;
  ctx.fillRect(0, 0, width, height);

  const leadBitmap = posterBitmaps[0] ?? null;
  if (leadBitmap) {
    try {
      ctx.save();
      ctx.filter = "blur(36px) saturate(1.25)";
      drawCoverImage(ctx, leadBitmap, -60, -60, width + 120, height + 120);
      ctx.restore();
    } catch {
      // keep solid backdrop gradient
    }
  }

  const overlay = ctx.createLinearGradient(0, 0, 0, height);
  overlay.addColorStop(0, `${variant.cardBg}d8`);
  overlay.addColorStop(0.45, `${variant.bg}cf`);
  overlay.addColorStop(1, `${variant.cardBg}f2`);
  ctx.fillStyle = overlay;
  ctx.fillRect(0, 0, width, height);

  // Diagonal editorial accents
  ctx.fillStyle = `${variant.accent}22`;
  ctx.beginPath();
  ctx.arc(width * 0.85, height * 0.14, width * 0.42, 0, Math.PI * 2);
  ctx.fill();

  const pad = isStory ? 68 : 56;

  // 2. SAVESTATE 2026 badge (+ optional top-genre year pill when available)
  const badgeW = drawPill(
    ctx,
    `SAVESTATE ${data.year}`,
    pad,
    pad,
    variant.chipBg,
    variant.chipBg,
    variant.chipText,
    22,
    26,
    52,
  );
  if (data.genres[0]?.name) {
    drawPill(
      ctx,
      `${data.genres[0].name.toUpperCase()} YEAR`,
      pad + badgeW + 14,
      pad,
      `${variant.cardBg}cc`,
      variant.accentAlt,
      variant.accentAlt,
      20,
      22,
      52,
    );
  }

  ctx.fillStyle = variant.text;
  ctx.font = `900 ${isStory ? 54 : 44}px system-ui, -apple-system, sans-serif`;
  ctx.fillText(`${data.profile.name}'s ${data.year} Wrap-Up`, pad, pad + (isStory ? 132 : 114));

  // 3. Giant hours numeral as the hero
  const heroY = isStory ? 340 : 260;
  ctx.fillStyle = variant.muted;
  ctx.font = "800 22px system-ui, -apple-system, sans-serif";
  ctx.fillText("HOURS PLAYED", pad, heroY);

  ctx.fillStyle = variant.accent;
  ctx.font = `900 ${isStory ? 196 : 148}px system-ui, -apple-system, sans-serif`;
  ctx.fillText(data.totals.hours.toLocaleString(), pad, heroY + (isStory ? 182 : 138));

  // 4. Stat chips: days played, longest streak, games
  const chipsY = heroY + (isStory ? 236 : 178);
  const chipLabels = [
    `${data.rhythm.daysPlayed} days played`,
    streakLabel(data.rhythm.longestStreak),
    `${data.totals.gamesPlayed} games`,
  ];
  let cx = pad;
  let cy = chipsY;
  for (const label of chipLabels) {
    ctx.font = "800 22px system-ui, -apple-system, sans-serif";
    const estW = Math.ceil(ctx.measureText(label).width) + 44;
    if (cx + estW > width - pad) {
      cx = pad;
      cy += 62;
    }
    const w = drawPill(ctx, label, cx, cy, `${variant.cardBg}e0`, variant.border, variant.text, 22, 22, 50);
    cx += w + 12;
  }

  // 5. Row of top 3-5 posters
  const rowTop = isStory ? cy + 104 : cy + 88;
  const gap = 18;
  const count = Math.max(1, posters.length);
  const posterW = Math.floor((width - pad * 2 - gap * (count - 1)) / count);
  const posterH = Math.round(posterW * (isStory ? 1.42 : 1.32));
  posters.forEach((game, idx) => {
    const px = pad + idx * (posterW + gap);
    drawPosterBox(
      ctx,
      game.title,
      posterBitmaps[idx] ?? null,
      px,
      rowTop,
      posterW,
      posterH,
      20,
      idx === 0 ? variant.accent : variant.border,
    );
  });

  // 6. Genre strip
  const genreY = rowTop + posterH + (isStory ? 56 : 42);
  let gx = pad;
  let gy = genreY;
  for (const genre of data.genres.slice(0, 4)) {
    const text = `${genre.name} · ${genre.pct}%`;
    ctx.font = "800 20px system-ui, -apple-system, sans-serif";
    const estW = Math.ceil(ctx.measureText(text).width) + 38;
    if (gx + estW > width - pad) {
      gx = pad;
      gy += 54;
    }
    const w = drawPill(ctx, text, gx, gy, `${variant.cardBg}cc`, variant.accentAlt, variant.text, 20, 19, 44);
    gx += w + 10;
  }

  // 7. Tier counts ONLY if trophies?.available (with proportional unstretched trophy PNGs)
  if (showTrophies && data.trophies) {
    const tierY = isStory ? gy + 94 : height - 168;
    const boxW = Math.floor((width - pad * 2 - 36) / 4);
    const boxH = isStory ? 148 : 88;
    const tierVals = [
      data.trophies.tiers.platinum,
      data.trophies.tiers.gold,
      data.trophies.tiers.silver,
      data.trophies.tiers.bronze,
    ];
    trophyTiers.forEach((tier, idx) => {
      const bx = pad + idx * (boxW + 12);
      roundRectPath(ctx, bx, tierY, boxW, boxH, 22);
      ctx.fillStyle = `${variant.cardBg}d8`;
      ctx.fill();
      ctx.lineWidth = 2;
      ctx.strokeStyle = variant.border;
      ctx.stroke();

      const img = trophyBitmaps[idx];
      if (img && img.naturalHeight > 0) {
        const dh = isStory ? 56 : 36;
        const dw = Math.round(dh * (img.naturalWidth / img.naturalHeight));
        const ix = isStory ? bx + (boxW - dw) / 2 : bx + 18;
        const iy = isStory ? tierY + 18 : tierY + (boxH - dh) / 2;
        ctx.drawImage(img, ix, iy, dw, dh);
      }

      ctx.fillStyle = variant.text;
      ctx.font = `900 ${isStory ? 30 : 24}px system-ui, -apple-system, sans-serif`;
      if (isStory) {
        const valStr = tierVals[idx]!.toLocaleString();
        const tw = ctx.measureText(valStr).width;
        ctx.fillText(valStr, bx + (boxW - tw) / 2, tierY + boxH - 28);
      } else {
        ctx.fillText(tierVals[idx]!.toLocaleString(), bx + 68, tierY + boxH / 2 + 9);
      }
    });
  }

  // 8. Subtle footer
  ctx.fillStyle = variant.muted;
  ctx.font = "700 20px system-ui, -apple-system, sans-serif";
  const footer = "made with SaveState";
  const fw = ctx.measureText(footer).width;
  ctx.fillText(footer, (width - fw) / 2, height - (isStory ? 44 : 30));

  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => (blob ? resolve(blob) : reject(new Error("PNG export failed"))),
      "image/png",
    );
  });
}

export function canCopyShareImage(): boolean {
  return (
    typeof ClipboardItem !== "undefined" &&
    typeof navigator !== "undefined" &&
    typeof navigator.clipboard?.write === "function"
  );
}

export async function copyWrappedPng(
  data: WrappedData,
  variant: ShareCardVariant,
  format: ShareCardFormat,
  layout: ShareCardLayout = "poster",
): Promise<void> {
  if (!canCopyShareImage()) {
    throw new Error("Clipboard image copy not supported in this browser");
  }
  const blob =
    layout === "summary"
      ? await renderSummaryCardPng(data, variant, format)
      : await renderShareCardPng(data, variant, format);
  await navigator.clipboard.write([new ClipboardItem({ "image/png": blob })]);
}

export async function shareOrDownloadWrappedPng(
  data: WrappedData,
  variant: ShareCardVariant,
  format: ShareCardFormat = "story",
  layout: ShareCardLayout = "poster",
): Promise<"shared" | "downloaded"> {
  const blob =
    layout === "summary"
      ? await renderSummaryCardPng(data, variant, format)
      : await renderShareCardPng(data, variant, format);
  const { width, height } = SHARE_DIMENSIONS[format];
  const filename = `savestate-wrapped-${data.year}-${layout}-${width}x${height}.png`;
  const file = new File([blob], filename, { type: "image/png" });

  if (
    typeof navigator !== "undefined" &&
    typeof navigator.share === "function" &&
    typeof navigator.canShare === "function" &&
    navigator.canShare({ files: [file] })
  ) {
    try {
      await navigator.share({
        title: `${data.profile.name}'s ${data.year} SaveState Wrap-Up`,
        text: `${data.totals.hours.toLocaleString()} hours across ${data.totals.gamesPlayed} games.`,
        files: [file],
      });
      return "shared";
    } catch (err) {
      if ((err as Error).name === "AbortError") {
        return "shared";
      }
    }
  }

  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.append(a);
  a.click();
  a.remove();
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
  return "downloaded";
}

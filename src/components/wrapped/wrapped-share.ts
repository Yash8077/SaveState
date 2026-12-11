import { titlePosterSpec, type WrappedData } from "@/lib/wrapped-derived";
import { hslToHex, type WrappedPalette } from "@/lib/wrapped-palette";

export type ShareCardVariant = {
  id: number;
  label: string;
  bg: string;
  cardBg: string;
  border: string;
  accent: string;
  text: string;
  muted: string;
  chipBg: string;
  chipText: string;
};

export function buildShareVariants(palette: WrappedPalette): ShareCardVariant[] {
  return [
    {
      id: 0,
      label: "Primary",
      bg: palette.introBg,
      cardBg: palette.heroBg,
      border: palette.heroBorder,
      accent: palette.heroAccentA,
      text: palette.heroText,
      muted: palette.heroMuted,
      chipBg: palette.accentA,
      chipText: palette.onAccentA,
    },
    {
      id: 1,
      label: "Editorial",
      bg: palette.panelHigh,
      cardBg: palette.panel,
      border: palette.border,
      accent: palette.accentB,
      text: palette.text,
      muted: palette.textMuted,
      chipBg: palette.accentB,
      chipText: palette.onAccentB,
    },
    {
      id: 2,
      label: "Signal",
      bg: palette.heroBg,
      cardBg: palette.introBg,
      border: palette.heroAccentC,
      accent: palette.heroAccentC,
      text: palette.heroText,
      muted: palette.heroMuted,
      chipBg: palette.accentC,
      chipText: palette.onAccentC,
    },
  ];
}

function drawRoundedRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number,
) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}

function loadBitmap(url: string): Promise<HTMLImageElement | null> {
  return new Promise((resolve) => {
    const img = new Image();
    img.crossOrigin = "anonymous";
    img.referrerPolicy = "no-referrer";
    img.onload = () => resolve(img);
    img.onerror = () => resolve(null);
    img.src = url;
  });
}

export async function renderShareCardPng(
  data: WrappedData,
  variant: ShareCardVariant,
): Promise<Blob> {
  const width = 1200;
  const height = 680;
  const canvas = document.createElement("canvas");
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext("2d");
  if (!ctx) throw new Error("Canvas context unavailable");

  // Stage backdrop + subtle radial glow
  ctx.fillStyle = variant.bg;
  ctx.fillRect(0, 0, width, height);

  const glow = ctx.createRadialGradient(260, 120, 40, 260, 120, 720);
  glow.addColorStop(0, `${variant.accent}44`);
  glow.addColorStop(1, "transparent");
  ctx.fillStyle = glow;
  ctx.fillRect(0, 0, width, height);

  // Inner card panel
  drawRoundedRect(ctx, 48, 48, width - 96, height - 96, 36);
  ctx.fillStyle = variant.cardBg;
  ctx.fill();
  ctx.lineWidth = 3;
  ctx.strokeStyle = variant.border;
  ctx.stroke();

  // Top badge + user identity
  drawRoundedRect(ctx, 92, 92, 232, 46, 23);
  ctx.fillStyle = variant.chipBg;
  ctx.fill();
  ctx.fillStyle = variant.chipText;
  ctx.font = "900 20px system-ui, -apple-system, sans-serif";
  ctx.fillText(`SAVESTATE ${data.year}`, 118, 122);

  ctx.fillStyle = variant.text;
  ctx.font = "900 54px system-ui, -apple-system, sans-serif";
  ctx.fillText(`${data.profile.name}'s ${data.year} Wrap-Up`, 92, 206);

  // 4 core stats strictly from contract
  const stats = [
    { label: "HOURS PLAYED", value: data.totals.hours.toLocaleString() },
    { label: "GAMES PLAYED", value: data.totals.gamesPlayed.toLocaleString() },
    { label: "DAYS PLAYED", value: data.rhythm.daysPlayed.toLocaleString() },
    { label: "LONGEST STREAK", value: `${data.rhythm.longestStreak}d` },
  ];

  stats.forEach((stat, idx) => {
    const col = idx % 2;
    const row = Math.floor(idx / 2);
    const sx = 92 + col * 310;
    const sy = 266 + row * 144;

    drawRoundedRect(ctx, sx, sy, 286, 118, 22);
    ctx.fillStyle = variant.bg;
    ctx.fill();
    ctx.lineWidth = 2;
    ctx.strokeStyle = variant.border;
    ctx.stroke();

    ctx.fillStyle = variant.accent;
    ctx.font = "900 46px system-ui, -apple-system, sans-serif";
    ctx.fillText(stat.value, sx + 24, sy + 64);

    ctx.fillStyle = variant.muted;
    ctx.font = "700 16px system-ui, -apple-system, sans-serif";
    ctx.fillText(stat.label, sx + 24, sy + 96);
  });

  // Right column: #1 Game poster (network bitmap if CORS clean, else deterministic poster)
  const lead = data.topGames[0];
  const posterX = 768;
  const posterY = 104;
  const posterW = 340;
  const posterH = 448;

  ctx.save();
  drawRoundedRect(ctx, posterX, posterY, posterW, posterH, 28);
  ctx.clip();

  const bitmap = lead?.coverUrl ? await loadBitmap(lead.coverUrl) : null;
  if (bitmap) {
    ctx.drawImage(bitmap, posterX, posterY, posterW, posterH);
  } else {
    const spec = titlePosterSpec(lead?.title ?? "SaveState");
    const c1 = hslToHex(spec.hue, 0.62, 0.24);
    const c2 = hslToHex((spec.hue + 38) % 360, 0.56, 0.12);
    const grad = ctx.createLinearGradient(posterX, posterY, posterX + posterW, posterY + posterH);
    grad.addColorStop(0, c1);
    grad.addColorStop(1, c2);
    ctx.fillStyle = grad;
    ctx.fillRect(posterX, posterY, posterW, posterH);

    ctx.strokeStyle = hslToHex(spec.hue, 0.8, 0.72);
    ctx.globalAlpha = 0.24;
    ctx.lineWidth = 18;
    if (spec.motif === "circle") {
      ctx.beginPath();
      ctx.arc(posterX + posterW - 44, posterY + 90, 108, 0, Math.PI * 2);
      ctx.stroke();
    } else {
      ctx.beginPath();
      ctx.moveTo(posterX - 40, posterY + posterH);
      ctx.lineTo(posterX + posterW + 40, posterY + 60);
      ctx.stroke();
    }
    ctx.globalAlpha = 1;
  }

  // Scrim + #1 label inside poster
  const scrim = ctx.createLinearGradient(0, posterY + 180, 0, posterY + posterH);
  scrim.addColorStop(0, "transparent");
  scrim.addColorStop(1, "rgba(0,0,0,0.88)");
  ctx.fillStyle = scrim;
  ctx.fillRect(posterX, posterY, posterW, posterH);

  ctx.fillStyle = variant.accent;
  ctx.font = "900 18px system-ui, -apple-system, sans-serif";
  ctx.fillText("#1 GAME OF THE YEAR", posterX + 26, posterY + posterH - 76);

  ctx.fillStyle = "rgb(255 255 255)";
  ctx.font = "900 28px system-ui, -apple-system, sans-serif";
  const leadTitle = (lead?.title ?? "Top Game").slice(0, 24);
  ctx.fillText(leadTitle, posterX + 26, posterY + posterH - 36);
  ctx.restore();

  ctx.strokeStyle = variant.accent;
  ctx.lineWidth = 3;
  drawRoundedRect(ctx, posterX, posterY, posterW, posterH, 28);
  ctx.stroke();

  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => (blob ? resolve(blob) : reject(new Error("PNG export failed"))),
      "image/png",
    );
  });
}

export async function shareOrDownloadWrappedPng(
  data: WrappedData,
  variant: ShareCardVariant,
): Promise<"shared" | "downloaded"> {
  const blob = await renderShareCardPng(data, variant);
  const filename = `savestate-wrapped-${data.year}.png`;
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

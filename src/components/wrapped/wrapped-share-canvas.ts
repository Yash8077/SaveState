import { titlePosterSpec } from "@/lib/wrapped-derived";
import { hslToHex, type WrappedPalette } from "@/lib/wrapped-palette";

export type ShareCardFormat = "story" | "square";

export const SHARE_DIMENSIONS: Record<ShareCardFormat, { width: number; height: number; label: string }> = {
  story: { width: 1080, height: 1920, label: "Story 9:16" },
  square: { width: 1080, height: 1080, label: "Square 1:1" },
};

export type ShareCardVariant = {
  id: number;
  label: string;
  bg: string;
  cardBg: string;
  border: string;
  accent: string;
  accentAlt: string;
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
      accentAlt: palette.heroAccentB,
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
      accentAlt: palette.accentC,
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
      accentAlt: palette.heroAccentA,
      text: palette.heroText,
      muted: palette.heroMuted,
      chipBg: palette.accentC,
      chipText: palette.onAccentC,
    },
  ];
}

export function roundRectPath(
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

export function loadBitmap(url: string, timeoutMs = 2000): Promise<HTMLImageElement | null> {
  return new Promise((resolve) => {
    let settled = false;
    const done = (img: HTMLImageElement | null) => {
      if (settled) return;
      settled = true;
      window.clearTimeout(timer);
      resolve(img);
    };
    const img = new Image();
    img.crossOrigin = "anonymous";
    img.referrerPolicy = "no-referrer";
    img.onload = () => done(img);
    img.onerror = () => done(null);
    const timer = window.setTimeout(() => done(null), timeoutMs);
    img.src = url;
  });
}

export function drawCoverImage(
  ctx: CanvasRenderingContext2D,
  img: HTMLImageElement,
  dx: number,
  dy: number,
  dw: number,
  dh: number,
) {
  const sw = img.naturalWidth || img.width || dw;
  const sh = img.naturalHeight || img.height || dh;
  const scale = Math.max(dw / sw, dh / sh);
  const rw = sw * scale;
  const rh = sh * scale;
  ctx.drawImage(img, dx + (dw - rw) / 2, dy + (dh - rh) / 2, rw, rh);
}

export function drawPosterBox(
  ctx: CanvasRenderingContext2D,
  title: string,
  bitmap: HTMLImageElement | null,
  x: number,
  y: number,
  w: number,
  h: number,
  radius: number,
  borderColor: string,
) {
  ctx.save();
  roundRectPath(ctx, x, y, w, h, radius);
  ctx.clip();
  let drewBitmap = false;
  if (bitmap) {
    try {
      drawCoverImage(ctx, bitmap, x, y, w, h);
      drewBitmap = true;
    } catch {
      drewBitmap = false;
    }
  }
  if (!drewBitmap) {
    const spec = titlePosterSpec(title || "SaveState");
    const c1 = hslToHex(spec.hue, 0.62, 0.24);
    const c2 = hslToHex((spec.hue + 38) % 360, 0.56, 0.12);
    const grad = ctx.createLinearGradient(x, y, x + w, y + h);
    grad.addColorStop(0, c1);
    grad.addColorStop(1, c2);
    ctx.fillStyle = grad;
    ctx.fillRect(x, y, w, h);

    ctx.strokeStyle = hslToHex(spec.hue, 0.8, 0.72);
    ctx.globalAlpha = 0.26;
    ctx.lineWidth = Math.max(8, Math.round(w * 0.08));
    if (spec.motif === "circle") {
      ctx.beginPath();
      ctx.arc(x + w * 0.78, y + h * 0.24, w * 0.34, 0, Math.PI * 2);
      ctx.stroke();
    } else {
      ctx.beginPath();
      ctx.moveTo(x - 16, y + h);
      ctx.lineTo(x + w + 16, y + 12);
      ctx.stroke();
    }
    ctx.globalAlpha = 1;
    ctx.fillStyle = "rgb(245 248 255)";
    ctx.font = `900 ${Math.max(18, Math.round(w * 0.15))}px system-ui, -apple-system, sans-serif`;
    ctx.fillText(spec.monogram, x + 14, y + h - 18);
  }
  ctx.restore();

  roundRectPath(ctx, x, y, w, h, radius);
  ctx.lineWidth = 2.5;
  ctx.strokeStyle = borderColor;
  ctx.stroke();
}

export function drawPill(
  ctx: CanvasRenderingContext2D,
  text: string,
  x: number,
  y: number,
  fill: string,
  stroke: string,
  textColor: string,
  fontSize: number,
  padX = 24,
  height = 46,
): number {
  ctx.font = `800 ${fontSize}px system-ui, -apple-system, sans-serif`;
  const w = Math.ceil(ctx.measureText(text).width) + padX * 2;
  roundRectPath(ctx, x, y, w, height, height / 2);
  ctx.fillStyle = fill;
  ctx.fill();
  ctx.lineWidth = 2;
  ctx.strokeStyle = stroke;
  ctx.stroke();
  ctx.fillStyle = textColor;
  ctx.fillText(text, x + padX, y + height / 2 + fontSize * 0.34);
  return w;
}

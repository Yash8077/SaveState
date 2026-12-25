import { trophyTierSrc, trophyTiers } from "@/components/trophy-tier";
import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
import {
  SHARE_DIMENSIONS,
  type ShareCardFormat,
  type ShareCardVariant,
  drawCoverImage,
  loadBitmap,
  roundRectPath,
} from "./wrapped-share-canvas";

function drawCircularAvatar(
  ctx: CanvasRenderingContext2D,
  img: HTMLImageElement | null,
  cx: number,
  cy: number,
  radius: number,
  fallbackText: string,
  fill: string,
  borderColor: string,
  textColor: string,
  borderWidth = 4,
) {
  ctx.save();
  ctx.beginPath();
  ctx.arc(cx, cy, radius, 0, Math.PI * 2);
  ctx.closePath();
  ctx.clip();
  let drew = false;
  if (img) {
    try {
      drawCoverImage(ctx, img, cx - radius, cy - radius, radius * 2, radius * 2);
      drew = true;
    } catch {
      drew = false;
    }
  }
  if (!drew) {
    ctx.fillStyle = fill;
    ctx.fillRect(cx - radius, cy - radius, radius * 2, radius * 2);
    ctx.fillStyle = textColor;
    ctx.font = `900 ${Math.round(radius * 0.85)}px system-ui, -apple-system, sans-serif`;
    const letter = (fallbackText.trim()[0] ?? "S").toUpperCase();
    const tw = ctx.measureText(letter).width;
    ctx.fillText(letter, cx - tw / 2, cy + radius * 0.3);
  }
  ctx.restore();

  ctx.beginPath();
  ctx.arc(cx, cy, radius, 0, Math.PI * 2);
  ctx.lineWidth = borderWidth;
  ctx.strokeStyle = borderColor;
  ctx.stroke();
}

function drawStatGlyph(
  ctx: CanvasRenderingContext2D,
  kind: "gamepad" | "trophy" | "clock" | "flame",
  cx: number,
  cy: number,
  size: number,
  color: string,
) {
  ctx.save();
  ctx.strokeStyle = color;
  ctx.fillStyle = color;
  ctx.lineWidth = Math.max(2.6, size * 0.095);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  const r = size * 0.42;

  if (kind === "clock") {
    ctx.beginPath();
    ctx.arc(cx, cy, r, 0, Math.PI * 2);
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(cx, cy - r * 0.5);
    ctx.lineTo(cx, cy);
    ctx.lineTo(cx + r * 0.4, cy + r * 0.25);
    ctx.stroke();
  } else if (kind === "gamepad") {
    roundRectPath(ctx, cx - r * 1.15, cy - r * 0.6, r * 2.3, r * 1.2, r * 0.55);
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(cx - r * 0.68, cy);
    ctx.lineTo(cx - r * 0.32, cy);
    ctx.moveTo(cx - r * 0.5, cy - r * 0.18);
    ctx.lineTo(cx - r * 0.5, cy + r * 0.18);
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx + r * 0.45, cy - r * 0.1, r * 0.11, 0, Math.PI * 2);
    ctx.arc(cx + r * 0.68, cy + r * 0.12, r * 0.11, 0, Math.PI * 2);
    ctx.fill();
  } else if (kind === "trophy") {
    ctx.beginPath();
    ctx.moveTo(cx - r * 0.62, cy - r * 0.68);
    ctx.lineTo(cx + r * 0.62, cy - r * 0.68);
    ctx.lineTo(cx + r * 0.42, cy + r * 0.05);
    ctx.quadraticCurveTo(cx, cy + r * 0.42, cx - r * 0.42, cy + r * 0.05);
    ctx.closePath();
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(cx, cy + r * 0.28);
    ctx.lineTo(cx, cy + r * 0.68);
    ctx.moveTo(cx - r * 0.42, cy + r * 0.68);
    ctx.lineTo(cx + r * 0.42, cy + r * 0.68);
    ctx.stroke();
  } else {
    ctx.beginPath();
    ctx.moveTo(cx, cy - r * 0.92);
    ctx.bezierCurveTo(
      cx + r * 0.85,
      cy - r * 0.2,
      cx + r * 0.72,
      cy + r * 0.75,
      cx,
      cy + r * 0.88,
    );
    ctx.bezierCurveTo(
      cx - r * 0.72,
      cy + r * 0.75,
      cx - r * 0.85,
      cy - r * 0.2,
      cx,
      cy - r * 0.92,
    );
    ctx.stroke();
  }
  ctx.restore();
}

function wrapTwoLines(
  ctx: CanvasRenderingContext2D,
  text: string,
  maxWidth: number,
): string[] {
  const words = text.trim().split(/\s+/).filter(Boolean);
  if (words.length === 0) return [];
  const lines: string[] = [];
  let idx = 0;

  let line1 = "";
  while (idx < words.length) {
    const word = words[idx]!;
    const candidate = line1 ? `${line1} ${word}` : word;
    if (ctx.measureText(candidate).width <= maxWidth) {
      line1 = candidate;
      idx += 1;
    } else if (!line1) {
      let clipped = word;
      while (clipped.length > 2 && ctx.measureText(`${clipped}…`).width > maxWidth) {
        clipped = clipped.slice(0, -1);
      }
      line1 = `${clipped}${clipped.length < word.length ? "…" : ""}`;
      idx += 1;
      break;
    } else {
      break;
    }
  }
  lines.push(line1);

  if (idx < words.length) {
    const rest = words.slice(idx).join(" ");
    if (ctx.measureText(rest).width <= maxWidth) {
      lines.push(rest);
    } else {
      let clipped = rest;
      while (clipped.length > 2 && ctx.measureText(`${clipped}…`).width > maxWidth) {
        clipped = clipped.slice(0, -1);
      }
      lines.push(`${clipped}…`);
    }
  }
  return lines;
}

export async function renderSummaryCardPng(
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

  const lead = data.topGames[0] ?? null;
  const showTrophies = hasTrophySection(data) && Boolean(data.trophies);

  const [leadBitmap, avatarBitmap, trophyBitmaps] = await Promise.all([
    lead?.coverUrl ? loadBitmap(lead.coverUrl) : Promise.resolve(null),
    data.profile.avatarAsset ? loadBitmap(data.profile.avatarAsset) : Promise.resolve(null),
    showTrophies
      ? Promise.all(trophyTiers.map((tier) => loadBitmap(trophyTierSrc(tier))))
      : Promise.resolve([null, null, null, null]),
  ]);

  // 1. Single unified seamless canvas (matches variant palette with zero clashing slab)
  ctx.fillStyle = variant.cardBg;
  ctx.fillRect(0, 0, width, height);

  if (leadBitmap) {
    try {
      ctx.save();
      ctx.globalAlpha = 0.24;
      ctx.filter = "blur(48px) saturate(1.15)";
      drawCoverImage(ctx, leadBitmap, -80, -80, width + 160, height + 160);
      ctx.restore();
    } catch {
      // keep solid base
    }
  }

  // Smooth vertical gradient wash using ONLY the single accent + base tones
  const bgWash = ctx.createLinearGradient(0, 0, 0, height);
  bgWash.addColorStop(0, `${variant.bg}d8`);
  bgWash.addColorStop(0.38, `${variant.cardBg}e8`);
  bgWash.addColorStop(1, `${variant.cardBg}f8`);
  ctx.fillStyle = bgWash;
  ctx.fillRect(0, 0, width, height);

  // One soft accent glow from top-right — never muddy two-color clash
  ctx.save();
  const topGlow = ctx.createRadialGradient(
    width * 0.88,
    height * 0.04,
    0,
    width * 0.88,
    height * 0.04,
    width * 0.72,
  );
  topGlow.addColorStop(0, `${variant.accent}36`);
  topGlow.addColorStop(1, `${variant.accent}00`);
  ctx.fillStyle = topGlow;
  ctx.fillRect(0, 0, width, height);
  ctx.restore();

  const pad = isStory ? 76 : 64;
  const contentW = width - pad * 2;

  // 2. Floating minimal top row (NO opaque navbar, NO taped border!)
  const headerY = isStory ? 92 : 76;
  ctx.fillStyle = variant.accent;
  ctx.font = `900 ${isStory ? 26 : 22}px system-ui, -apple-system, sans-serif`;
  ctx.fillText("SAVESTATE", pad, headerY);

  const yearTag = `${data.year} WRAP-UP`;
  ctx.fillStyle = variant.muted;
  ctx.font = `800 ${isStory ? 26 : 22}px system-ui, -apple-system, sans-serif`;
  const ytw = ctx.measureText(yearTag).width;
  ctx.fillText(yearTag, width - pad - ytw, headerY);

  // 3. Profile row directly on the canvas (single avatar — never duplicated)
  const profR = isStory ? 52 : 40;
  const profCx = pad + profR;
  const profCy = headerY + (isStory ? 116 : 84);
  drawCircularAvatar(
    ctx,
    avatarBitmap,
    profCx,
    profCy,
    profR,
    data.profile.name,
    variant.chipBg,
    variant.accent,
    variant.chipText,
    4,
  );

  const subParts: string[] = [];
  if (data.profile.joinedYear !== null) subParts.push(`Joined ${data.profile.joinedYear}`);
  if (showTrophies && data.trophies?.level !== null && data.trophies?.level !== undefined) {
    subParts.push(`Level ${data.trophies.level}`);
  }
  const nameX = profCx + profR + 28;
  ctx.fillStyle = variant.text;
  ctx.font = `900 ${isStory ? 44 : 36}px system-ui, -apple-system, sans-serif`;
  ctx.fillText(data.profile.name, nameX, profCy + (subParts.length ? -4 : 14));
  if (subParts.length) {
    ctx.fillStyle = variant.muted;
    ctx.font = `700 ${isStory ? 26 : 21}px system-ui, -apple-system, sans-serif`;
    ctx.fillText(subParts.join("  ·  "), nameX, profCy + (isStory ? 34 : 28));
  }

  // Subtle eyebrow
  const eyebrowY = profCy + profR + (isStory ? 74 : 50);
  ctx.fillStyle = variant.muted;
  ctx.font = `800 ${isStory ? 22 : 18}px system-ui, -apple-system, sans-serif`;
  ctx.fillText("A SUMMARY OF YOUR YEAR", pad, eyebrowY);

  // 4. Clean Top Game showcase (full-width inside padding, NO duplicate mini-thumb, 2-line title!)
  const bannerX = pad;
  const bannerY = eyebrowY + (isStory ? 24 : 18);
  const bannerW = contentW;
  const bannerH = isStory ? 620 : 340;

  ctx.save();
  roundRectPath(ctx, bannerX, bannerY, bannerW, bannerH, 30);
  ctx.clip();
  if (leadBitmap) {
    try {
      drawCoverImage(ctx, leadBitmap, bannerX, bannerY, bannerW, bannerH);
    } catch {
      ctx.fillStyle = variant.bg;
      ctx.fillRect(bannerX, bannerY, bannerW, bannerH);
    }
  } else {
    ctx.fillStyle = variant.bg;
    ctx.fillRect(bannerX, bannerY, bannerW, bannerH);
  }
  const scrim = ctx.createLinearGradient(0, bannerY, 0, bannerY + bannerH);
  scrim.addColorStop(0, "rgba(0,0,0,0.06)");
  scrim.addColorStop(0.5, "rgba(0,0,0,0.04)");
  scrim.addColorStop(0.75, "rgba(0,0,0,0.68)");
  scrim.addColorStop(1, "rgba(0,0,0,0.94)");
  ctx.fillStyle = scrim;
  ctx.fillRect(bannerX, bannerY, bannerW, bannerH);
  ctx.restore();

  // Subtle hairline frame only (no loud cyan border clash)
  roundRectPath(ctx, bannerX, bannerY, bannerW, bannerH, 30);
  ctx.lineWidth = 2;
  ctx.strokeStyle = "rgba(255,255,255,0.14)";
  ctx.stroke();

  if (lead) {
    const hoursNum = `${lead.hours}h`;
    ctx.font = `900 ${isStory ? 56 : 42}px system-ui, -apple-system, sans-serif`;
    const hnw = ctx.measureText(hoursNum).width;
    const titleMaxW = bannerW - 64 - hnw - 36;

    ctx.fillStyle = "#ffffff";
    ctx.font = `900 ${isStory ? 38 : 28}px system-ui, -apple-system, sans-serif`;
    const titleLines = wrapTwoLines(ctx, lead.title, titleMaxW);
    const baseLineY = bannerY + bannerH - (titleLines.length > 1 ? (isStory ? 78 : 60) : (isStory ? 44 : 34));
    const eyebrowLineY = baseLineY - (isStory ? 46 : 36);

    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = `800 ${isStory ? 20 : 17}px system-ui, -apple-system, sans-serif`;
    ctx.fillText("YOUR TOP GAME", bannerX + 32, eyebrowLineY);

    ctx.fillStyle = "#ffffff";
    ctx.font = `900 ${isStory ? 38 : 28}px system-ui, -apple-system, sans-serif`;
    titleLines.forEach((line, idx) => {
      ctx.fillText(line, bannerX + 32, baseLineY + idx * (isStory ? 44 : 32));
    });

    ctx.fillStyle = variant.accent;
    ctx.font = `900 ${isStory ? 56 : 42}px system-ui, -apple-system, sans-serif`;
    ctx.fillText(hoursNum, bannerX + bannerW - hnw - 32, bannerY + bannerH - (isStory ? 40 : 30));
  }

  // 5. Airy stat rows directly on the unified surface
  const rows: Array<{
    glyph: "gamepad" | "trophy" | "clock" | "flame";
    label: string;
    value: string;
  }> = [
    { glyph: "gamepad", label: "Games Played", value: data.totals.gamesPlayed.toLocaleString() },
  ];
  if (showTrophies && data.trophies) {
    rows.push({
      glyph: "trophy",
      label: "Total Trophies",
      value: data.trophies.total.toLocaleString(),
    });
  }
  rows.push({ glyph: "clock", label: "Hours Played", value: data.totals.hours.toLocaleString() });
  if (isStory) {
    rows.push({
      glyph: "flame",
      label: "Active Days",
      value: data.rhythm.daysPlayed.toLocaleString(),
    });
  }

  const footerH = isStory ? 84 : 62;
  const tierBlockH = isStory && showTrophies && data.trophies ? 124 : 0;
  const rowsTop = bannerY + bannerH + (isStory ? 44 : 28);
  const availH = height - pad - footerH - tierBlockH - rowsTop;
  const rowH = Math.max(isStory ? 112 : 78, Math.floor(availH / Math.max(1, rows.length)));

  const dividerColor = `${variant.text}1f`;
  rows.forEach((row, idx) => {
    const ry = rowsTop + idx * rowH;
    const cy = ry + rowH / 2;
    drawStatGlyph(ctx, row.glyph, pad + 22, cy, isStory ? 44 : 34, variant.accent);

    ctx.fillStyle = variant.muted;
    ctx.font = `700 ${isStory ? 34 : 28}px system-ui, -apple-system, sans-serif`;
    ctx.fillText(row.label, pad + 72, cy + (isStory ? 12 : 10));

    ctx.fillStyle = variant.text;
    ctx.font = `900 ${isStory ? 50 : 38}px system-ui, -apple-system, sans-serif`;
    const vw = ctx.measureText(row.value).width;
    ctx.fillText(row.value, pad + contentW - vw, cy + (isStory ? 17 : 13));

    if (idx < rows.length - 1) {
      ctx.fillStyle = dividerColor;
      ctx.fillRect(pad, ry + rowH - 1, contentW, 2);
    }
  });

  // Inline trophy tier row on Story when trophies are gated in
  if (isStory && showTrophies && data.trophies) {
    const ty = height - pad - footerH - tierBlockH + 18;
    ctx.fillStyle = dividerColor;
    ctx.fillRect(pad, ty - 18, contentW, 2);
    const tierVals = [
      data.trophies.tiers.platinum,
      data.trophies.tiers.gold,
      data.trophies.tiers.silver,
      data.trophies.tiers.bronze,
    ];
    const slotW = contentW / 4;
    trophyTiers.forEach((_, idx) => {
      const sx = pad + idx * slotW;
      const img = trophyBitmaps[idx];
      const valStr = tierVals[idx]!.toLocaleString();
      ctx.font = "900 32px system-ui, -apple-system, sans-serif";
      const tw = ctx.measureText(valStr).width;
      const dh = 52;
      const dw = img && img.naturalHeight > 0 ? Math.round(dh * (img.naturalWidth / img.naturalHeight)) : 38;
      const totalW = dw + 12 + tw;
      const startX = sx + (slotW - totalW) / 2;
      if (img && img.naturalHeight > 0) {
        ctx.drawImage(img, startX, ty + 20, dw, dh);
      }
      ctx.fillStyle = variant.text;
      ctx.fillText(valStr, startX + dw + 12, ty + 58);
    });
  }

  // 6. Quiet centered footer
  ctx.fillStyle = variant.muted;
  ctx.font = `700 ${isStory ? 22 : 18}px system-ui, -apple-system, sans-serif`;
  const footer = "made with SaveState";
  const fw = ctx.measureText(footer).width;
  ctx.fillText(footer, (width - fw) / 2, height - (isStory ? 44 : 28));

  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => (blob ? resolve(blob) : reject(new Error("PNG export failed"))),
      "image/png",
    );
  });
}

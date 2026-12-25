import { trophyTierSrc, trophyTiers } from "@/components/trophy-tier";
import { hasTrophySection, type WrappedData } from "@/lib/wrapped-derived";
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
  ctx.lineWidth = Math.max(2.5, size * 0.095);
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

  // 1. Background stage tinted to SaveState variant
  ctx.fillStyle = variant.bg;
  ctx.fillRect(0, 0, width, height);

  const stageGrad = ctx.createLinearGradient(0, 0, width, height);
  stageGrad.addColorStop(0, `${variant.accent}24`);
  stageGrad.addColorStop(0.5, `${variant.bg}00`);
  stageGrad.addColorStop(1, `${variant.accentAlt}1e`);
  ctx.fillStyle = stageGrad;
  ctx.fillRect(0, 0, width, height);

  // Soft decorative geometric light bloom matching the Summary aesthetic
  ctx.save();
  ctx.fillStyle = `${variant.accent}18`;
  ctx.beginPath();
  ctx.arc(width * 0.86, height * 0.14, width * 0.36, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = `${variant.accentAlt}12`;
  ctx.beginPath();
  ctx.arc(width * 0.12, height * 0.88, width * 0.34, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();

  const pad = isStory ? 64 : 52;

  // 2. Top bar strip: SaveState mark + YEAR WRAP-UP + circular avatar
  const headerH = isStory ? 116 : 92;
  const headerGrad = ctx.createLinearGradient(0, 0, width, 0);
  headerGrad.addColorStop(0, `${variant.cardBg}ee`);
  headerGrad.addColorStop(0.75, `${variant.cardBg}ee`);
  headerGrad.addColorStop(1, `${variant.accent}44`);
  ctx.fillStyle = headerGrad;
  ctx.fillRect(0, 0, width, headerH);
  ctx.fillStyle = variant.border;
  ctx.fillRect(0, headerH - 2, width, 2);

  // Small brand badge left
  drawPill(
    ctx,
    "SAVESTATE",
    pad,
    Math.round((headerH - 44) / 2),
    variant.chipBg,
    variant.chipBg,
    variant.chipText,
    20,
    22,
    44,
  );

  // Centered YEAR WRAP-UP
  const headerTitle = `${data.year} WRAP-UP`;
  ctx.fillStyle = variant.text;
  ctx.font = `900 ${isStory ? 40 : 34}px system-ui, -apple-system, sans-serif`;
  const htw = ctx.measureText(headerTitle).width;
  ctx.fillText(headerTitle, (width - htw) / 2, Math.round(headerH * 0.64));

  // Right avatar
  const topAvatarR = isStory ? 34 : 28;
  drawCircularAvatar(
    ctx,
    avatarBitmap,
    width - pad - topAvatarR,
    Math.round(headerH / 2),
    topAvatarR,
    data.profile.name,
    variant.chipBg,
    variant.accent,
    variant.chipText,
    3,
  );

  // 3. Headline
  const headlineY = headerH + (isStory ? 96 : 64);
  ctx.fillStyle = variant.text;
  ctx.font = `900 ${isStory ? 54 : 42}px system-ui, -apple-system, sans-serif`;
  ctx.fillText("A SUMMARY OF YOUR YEAR", pad, headlineY);

  // 4. Inner rounded Summary card
  const cardX = pad;
  const cardY = headlineY + (isStory ? 42 : 28);
  const cardW = width - pad * 2;
  const cardH = height - cardY - pad;
  const innerPad = isStory ? 44 : 36;

  ctx.save();
  roundRectPath(ctx, cardX, cardY, cardW, cardH, 36);
  ctx.fillStyle = variant.cardBg;
  ctx.fill();
  ctx.clip();

  // Subtle top accent wash on the card
  const wash = ctx.createLinearGradient(cardX, cardY, cardX + cardW, cardY + 260);
  wash.addColorStop(0, `${variant.accent}10`);
  wash.addColorStop(0.55, `${variant.accent}24`);
  wash.addColorStop(1, `${variant.accentAlt}30`);
  ctx.fillStyle = wash;
  ctx.fillRect(cardX, cardY, cardW, isStory ? 320 : 210);
  ctx.restore();

  roundRectPath(ctx, cardX, cardY, cardW, cardH, 36);
  ctx.lineWidth = 2.5;
  ctx.strokeStyle = variant.border;
  ctx.stroke();

  // 4a. Profile header row
  const profAvatarR = isStory ? 50 : 38;
  const profCx = cardX + innerPad + profAvatarR;
  const profCy = cardY + innerPad + profAvatarR;
  drawCircularAvatar(
    ctx,
    avatarBitmap,
    profCx,
    profCy,
    profAvatarR,
    data.profile.name,
    variant.chipBg,
    variant.accentAlt,
    variant.chipText,
    4,
  );

  const nameX = profCx + profAvatarR + 24;
  ctx.fillStyle = variant.text;
  ctx.font = `900 ${isStory ? 40 : 32}px system-ui, -apple-system, sans-serif`;
  ctx.fillText(data.profile.name, nameX, profCy + (data.profile.joinedYear !== null || (showTrophies && data.trophies?.level !== null) ? -4 : 12));

  const subParts: string[] = [];
  if (data.profile.joinedYear !== null) subParts.push(`Joined ${data.profile.joinedYear}`);
  if (showTrophies && data.trophies?.level !== null && data.trophies?.level !== undefined) {
    subParts.push(`Level ${data.trophies.level}`);
  }
  if (subParts.length > 0) {
    ctx.fillStyle = variant.muted;
    ctx.font = `700 ${isStory ? 26 : 21}px system-ui, -apple-system, sans-serif`;
    ctx.fillText(subParts.join("  ·  "), nameX, profCy + (isStory ? 32 : 26));
  }

  // 4b. Featured Top Game banner
  const bannerX = cardX + innerPad;
  const bannerY = profCy + profAvatarR + (isStory ? 40 : 28);
  const bannerW = cardW - innerPad * 2;
  const bannerH = isStory ? 520 : 300;

  ctx.save();
  roundRectPath(ctx, bannerX, bannerY, bannerW, bannerH, 28);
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
  scrim.addColorStop(0, "rgba(0,0,0,0.22)");
  scrim.addColorStop(0.52, "rgba(0,0,0,0.08)");
  scrim.addColorStop(1, "rgba(0,0,0,0.92)");
  ctx.fillStyle = scrim;
  ctx.fillRect(bannerX, bannerY, bannerW, bannerH);
  ctx.restore();

  roundRectPath(ctx, bannerX, bannerY, bannerW, bannerH, 28);
  ctx.lineWidth = 2;
  ctx.strokeStyle = `${variant.accent}88`;
  ctx.stroke();

  // "Your Top Game" top-right pill
  const tagText = "Your Top Game";
  ctx.font = `800 ${isStory ? 24 : 20}px system-ui, -apple-system, sans-serif`;
  const tagW = Math.ceil(ctx.measureText(tagText).width) + 42;
  drawPill(
    ctx,
    tagText,
    bannerX + bannerW - tagW - 22,
    bannerY + 22,
    "rgba(5,10,20,0.82)",
    variant.accent,
    "#ffffff",
    isStory ? 24 : 20,
    21,
    isStory ? 50 : 42,
  );

  // Bottom row inside banner: small thumb + title + hours on right
  if (lead) {
    const thumbW = isStory ? 112 : 76;
    const thumbH = Math.round(thumbW * 1.28);
    const thumbX = bannerX + 26;
    const thumbY = bannerY + bannerH - thumbH - 24;
    drawPosterBox(
      ctx,
      lead.title,
      leadBitmap,
      thumbX,
      thumbY,
      thumbW,
      thumbH,
      14,
      "rgba(255,255,255,0.45)",
    );

    const hoursStr = `${lead.hours}`;
    const hoursLabel = "Hours";
    ctx.fillStyle = "#ffffff";
    ctx.font = `900 ${isStory ? 44 : 34}px system-ui, -apple-system, sans-serif`;
    const hw = ctx.measureText(hoursStr).width;
    ctx.font = `700 ${isStory ? 22 : 18}px system-ui, -apple-system, sans-serif`;
    const hlw = ctx.measureText(hoursLabel).width;
    const rightColW = Math.max(hw, hlw) + 42;

    const titleX = thumbX + thumbW + 24;
    const titleMaxW = bannerW - (titleX - bannerX) - rightColW - 36;
    ctx.fillStyle = "#ffffff";
    ctx.font = `800 ${isStory ? 34 : 26}px system-ui, -apple-system, sans-serif`;
    let shownTitle = lead.title;
    while (shownTitle.length > 4 && ctx.measureText(shownTitle).width > titleMaxW) {
      shownTitle = `${shownTitle.slice(0, -2)}…`;
    }
    ctx.fillText(shownTitle, titleX, bannerY + bannerH - 52);

    ctx.font = `900 ${isStory ? 44 : 34}px system-ui, -apple-system, sans-serif`;
    ctx.fillStyle = "#ffffff";
    ctx.fillText(hoursStr, bannerX + bannerW - hw - 26, bannerY + bannerH - 76);
    drawStatGlyph(
      ctx,
      "clock",
      bannerX + bannerW - hw - 52,
      bannerY + bannerH - 92,
      isStory ? 34 : 26,
      variant.accent,
    );
    ctx.font = `700 ${isStory ? 22 : 18}px system-ui, -apple-system, sans-serif`;
    ctx.fillStyle = "rgba(255,255,255,0.85)";
    ctx.fillText(hoursLabel, bannerX + bannerW - hlw - 26, bannerY + bannerH - 42);
  }

  // 4c. Stat rows with hairline dividers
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

  const footerH = isStory ? 84 : 68;
  const tierBlockH = isStory && showTrophies && data.trophies ? 108 : 0;
  const rowsTop = bannerY + bannerH + (isStory ? 36 : 24);
  const availH = cardY + cardH - footerH - tierBlockH - rowsTop;
  const rowH = Math.max(isStory ? 102 : 76, Math.floor(availH / Math.max(1, rows.length)));

  rows.forEach((row, idx) => {
    const ry = rowsTop + idx * rowH;
    const cy = ry + rowH / 2;
    drawStatGlyph(ctx, row.glyph, bannerX + 20, cy, isStory ? 44 : 34, variant.accent);

    ctx.fillStyle = variant.text;
    ctx.font = `700 ${isStory ? 34 : 28}px system-ui, -apple-system, sans-serif`;
    ctx.fillText(row.label, bannerX + 68, cy + (isStory ? 12 : 10));

    ctx.font = `900 ${isStory ? 46 : 36}px system-ui, -apple-system, sans-serif`;
    const vw = ctx.measureText(row.value).width;
    ctx.fillText(row.value, bannerX + bannerW - vw, cy + (isStory ? 16 : 12));

    if (idx < rows.length - 1) {
      ctx.fillStyle = variant.border;
      ctx.fillRect(bannerX, ry + rowH - 1, bannerW, 2);
    }
  });

  // Optional compact inline trophy tier row on Story when trophies are gated in
  if (isStory && showTrophies && data.trophies) {
    const ty = cardY + cardH - footerH - tierBlockH + 14;
    ctx.fillStyle = variant.border;
    ctx.fillRect(bannerX, ty - 14, bannerW, 2);
    const tierVals = [
      data.trophies.tiers.platinum,
      data.trophies.tiers.gold,
      data.trophies.tiers.silver,
      data.trophies.tiers.bronze,
    ];
    const slotW = bannerW / 4;
    trophyTiers.forEach((_, idx) => {
      const sx = bannerX + idx * slotW;
      const img = trophyBitmaps[idx];
      const valStr = tierVals[idx]!.toLocaleString();
      ctx.font = "900 30px system-ui, -apple-system, sans-serif";
      const tw = ctx.measureText(valStr).width;
      const dh = 48;
      const dw = img && img.naturalHeight > 0 ? Math.round(dh * (img.naturalWidth / img.naturalHeight)) : 36;
      const totalW = dw + 10 + tw;
      const startX = sx + (slotW - totalW) / 2;
      if (img && img.naturalHeight > 0) {
        ctx.drawImage(img, startX, ty + 18, dw, dh);
      }
      ctx.fillStyle = variant.text;
      ctx.fillText(valStr, startX + dw + 10, ty + 54);
    });
  }

  // 4d. Footer strip
  const fy = cardY + cardH - Math.round(footerH / 2) + 10;
  ctx.fillStyle = variant.text;
  ctx.font = `900 ${isStory ? 30 : 24}px system-ui, -apple-system, sans-serif`;
  ctx.fillText(`${data.year} WRAP-UP`, bannerX, fy);

  const brandFooter = "SaveState";
  ctx.font = `800 ${isStory ? 30 : 24}px system-ui, -apple-system, sans-serif`;
  const bfw = ctx.measureText(brandFooter).width;
  ctx.fillStyle = variant.muted;
  ctx.fillText(brandFooter, bannerX + bannerW - bfw, fy);

  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => (blob ? resolve(blob) : reject(new Error("PNG export failed"))),
      "image/png",
    );
  });
}

import { createHmac } from "node:crypto";
import {
  exchangeAccessCodeForAuthTokens,
  exchangeNpssoForAccessCode,
  exchangeRefreshTokenForAuthTokens,
  getTitleTrophies,
} from "psn-api";

const baseUrl = (process.env.SAVESTATE_URL ?? "").replace(/\/$/, "");
const cronSecret = process.env.CRON_SECRET ?? "";
const npsso = process.env.PSN_NPSSO ?? "";
const refreshToken = process.env.PSN_REFRESH_TOKEN ?? "";

if (!baseUrl || !cronSecret) {
  throw new Error("SAVESTATE_URL and CRON_SECRET are required");
}

if (!npsso && !refreshToken) {
  throw new Error("PSN_NPSSO or PSN_REFRESH_TOKEN is required");
}

async function getAuthorization() {
  if (refreshToken) {
    try {
      return await exchangeRefreshTokenForAuthTokens(refreshToken);
    } catch (error) {
      if (!npsso) throw error;
      console.warn("Refresh token failed; falling back to NPSSO exchange");
    }
  }

  const accessCode = await exchangeNpssoForAccessCode(npsso);
  return exchangeAccessCodeForAuthTokens(accessCode);
}

function credentialFingerprint() {
  return createHmac("sha256", cronSecret)
    .update(`${npsso}|${refreshToken}`)
    .digest("hex")
    .slice(0, 12);
}

function publicError(error) {
  const raw =
    error instanceof Error ? error.message : "PSN authorization failed";
  return raw
    .replace(/[A-Za-z0-9_+/=-]{20,}/g, "[redacted]")
    .replace(/\s+/g, " ")
    .trim()
    .slice(0, 300);
}

async function reportPsnAuth(status, error) {
  const body = { status, fingerprint: credentialFingerprint() };
  if (error) body.error = error;
  try {
    const response = await fetch(`${baseUrl}/api/trophies/psn-auth`, {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "x-cron-secret": cronSecret,
      },
      body: JSON.stringify(body),
    });
    if (!response.ok) {
      console.error(`PSN session report was not saved (${response.status})`);
    }
  } catch {
    console.error("PSN session report was not saved");
  }
}

function logRefresh(authorization) {
  const returned =
    typeof authorization?.refreshToken === "string"
      ? authorization.refreshToken
      : "";
  let refresh = "missing";
  if (returned && refreshToken && returned !== refreshToken) refresh = "rotated";
  else if (returned && refreshToken) refresh = "unchanged";
  else if (returned) refresh = "issued";
  const expiresIn = authorization?.refreshTokenExpiresIn;
  console.log(
    `PSN refresh token ${refresh}; refreshTokenExpiresIn=${expiresIn ?? "unknown"}`,
  );
}

async function postCatalog(
  platform,
  trophyTitleId,
  trophySetVersion,
  trophies,
) {
  const response = await fetch(`${baseUrl}/api/trophies/catalog`, {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-cron-secret": cronSecret,
    },
    body: JSON.stringify({
      platform,
      trophyTitleId,
      trophySetVersion,
      trophies,
    }),
  });

  if (!response.ok) {
    const text = await response.text();
    throw new Error(
      `SaveState catalog POST failed (${response.status}): ${text}`,
    );
  }

  return response.json();
}

const targetsResponse = await fetch(`${baseUrl}/api/trophies/catalog`, {
  headers: { "x-cron-secret": cronSecret },
});

if (!targetsResponse.ok) {
  throw new Error(`SaveState catalog GET failed: ${targetsResponse.status}`);
}

const { npCommunicationIds = [] } = await targetsResponse.json();

let authorization;
try {
  authorization = await getAuthorization();
} catch (error) {
  await reportPsnAuth("failed", publicError(error));
  console.error("PSN authorization failed");
  process.exit(1);
}

logRefresh(authorization);
await reportPsnAuth("ok");

if (!npCommunicationIds.length) {
  console.log("No uncached trophy catalogs to sync.");
  process.exit(0);
}

console.log(
  `Found ${npCommunicationIds.length} uncached trophy catalog target(s).`,
);

for (const target of npCommunicationIds) {
  const service = target.platform === "ps5" ? "trophy2" : "trophy";

  console.log(
    `Fetching ${target.npCommunicationId} (${target.platform})`,
  );

  try {
    const response = await getTitleTrophies(
      { accessToken: authorization.accessToken },
      target.npCommunicationId,
      "all",
      {
        npServiceName: service,
        limit: 2000,
      },
    );

    const trophies = (response.trophies ?? []).map((trophy) => ({
      trophyId: trophy.trophyId,
      trophyGroupId: trophy.trophyGroupId ?? null,
      trophyType: trophy.trophyType ?? null,
      trophyName: trophy.trophyName ?? null,
      trophyDetail: trophy.trophyDetail ?? null,
      trophyIconUrl: trophy.trophyIconUrl ?? null,
      trophyHidden: trophy.trophyHidden ?? null,
      trophyProgressTargetValue:
        trophy.trophyProgressTargetValue ?? null,
    }));

    if (!trophies.length) {
      throw new Error(
        `No trophies returned for ${target.npCommunicationId}`,
      );
    }

    const result = await postCatalog(
      target.platform,
      target.npCommunicationId,
      response.trophySetVersion ?? null,
      trophies,
    );

    console.log(
      `Updated ${result.updated} trophy records for ${target.npCommunicationId}`,
    );
  } catch (error) {
    console.error(`Failed ${target.npCommunicationId}:`, error);
    process.exitCode = 1;
  }
}

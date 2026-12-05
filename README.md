# SaveState

Your game log. Track what you play, beat, and trophy — on the web and on Android — with real PlayStation session history from the console.

Live app: [save-state-jade.vercel.app](https://save-state-jade.vercel.app)

---

## What it is

SaveState is a personal game library:

- **Library** — playing, beaten, backlog, hold, dropped, wishlist, scores, notes, dates
- **Discover / search** — IGDB catalog (Steam IDs resolve to IGDB when they exist)
- **Stats** — calendar and most-played from actual PS5 sessions
- **Trophies** — earned cups from the console, catalog names/icons from PSN
- **Sync & Health** — last seen device, activity vs trophy sync status, and an on-demand PSN catalog sync

There are **two different PlayStation credentials**. Do not mix them.

| Credential | Who issues it | Where it lives | What it is for |
|---|---|---|---|
| **PS5 device token** (`ssps5_…`) | SaveState, in the Android app | File on the console | The payload uploading *your* sessions and trophy finds |
| **PSN NPSSO / refresh token** | Sony | GitHub Actions secrets | Catalog job that fills *trophy names and icons* from PSN, nightly or on demand |

The device token does **not** expire on a 60-day Sony clock. The NPSSO does.

---

## How the PS5 side works

No PC, Raspberry Pi, FTP bridge, or always-on PS5 service.

1. You create a device in the Android app. SaveState stores only a **hash** of the token.
2. You put `ENDPOINT`, `DEVICE_ID`, and `TOKEN` in `/data/savestate-sync/config` on the PS5.
3. You run `savestate-activity.elf` (homebrew payload). It:
   - reads completed `ApplicationSessionEndBi` rows from `sl2_log.db`
   - POSTs new sessions to `/api/activity/ingest`
   - scans trophy screenshot `.ext` files and POSTs finds to `/api/trophies/sync` (same config; the ELF derives that URL from `ENDPOINT`)
   - advances a local cursor and exits
4. Re-running is safe. The server dedupes `(device_id, source_rowid)`. Trophies upsert.

Logs on the console:

- `/data/savestate-sync/activity.log`
- `/data/savestate-sync/trophy-sync.log`

Payload Guest / etaHEN does not show the ELF’s stdout, so those files are the diagnostics.

---

## 1. Generate a PS5 device token

On Android, signed in:

1. **Settings → PS5 Activity** (or **Settings → Sync & Health**, then the PS5 connection).
2. Tap **Create PS5 connection**.
3. Copy the three lines **immediately**. The raw token is shown **once**. After that the server only has a hash; it cannot be displayed again.

You will get something like:

```
ENDPOINT=https://save-state-jade.vercel.app/api/activity/ingest
DEVICE_ID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
TOKEN=ssps5_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Lost the token? Tap **Reissue it**. That deletes the old device row and mints a new one — update the config file on the PS5 to match.

---

## 2. Put it on the PS5

You need a console that can run homebrew payloads (Payload Guest / etaHEN or similar). This repo is not a jailbreak guide.

1. Create the folder `/data/savestate-sync/` if it does not exist.
2. Create `/data/savestate-sync/config` with **exactly** those three lines. No quotes, no spaces around `=`.
3. Get `savestate-activity.elf`:
   - GitHub → Actions → **build-ps5-payload** → Run workflow → download the `savestate-activity-elf` artifact  
   - or build from `ps5/activity_logger/` with [ps5-payload-dev SDK](https://github.com/ps5-payload-dev/sdk)
4. Send the ELF to the console and run it **after you have played** (it harvests *completed* sessions).
5. In the app, **Stats** and **Sync & Health** should show a last-seen time. If not, read `activity.log`.

Optional: add the ELF to whatever autoload you already use so it runs after boot. It still exits when caught up; it is not a daemon.

---

## 3. Generate a PSN token (trophy catalog)

This is **only** for the GitHub Action that downloads official trophy names, descriptions, and icons into SaveState. It is not copied onto the PS5.

NPSSO lasts about **60 days**. After that the Action fails until you mint a new one. After you update the secrets, the expiry countdown restarts on the next run. Press **Sync trophy catalog** on Sync & Health, or run the workflow by hand, to see it immediately.

1. In a browser, sign in at [playstation.com](https://www.playstation.com/).
2. In the **same** browser, open  
   [https://ca.account.sony.com/api/v1/ssocookie](https://ca.account.sony.com/api/v1/ssocookie)
3. You should see:

   ```json
   { "npsso": "<64 character token>" }
   ```

4. Copy the 64-character value only. Treat it like a password. If the page errors, try another browser (or sign out and back in first).

The Action uses [psn-api](https://github.com/achievements-app/psn-api): NPSSO → access code → access token + refresh token. You can store either the NPSSO or a refresh token; both work. Refresh tokens also die after ~two months — get a fresh NPSSO when they do.

---

## 4. Where to put the PSN token

GitHub repo **Yash8077/SaveState** → **Settings → Secrets and variables → Actions**:

| Secret | Value |
|---|---|
| `PSN_NPSSO` | The 64-character npsso string |
| `PSN_REFRESH_TOKEN` | Optional. If set, the script tries this first and falls back to NPSSO |
| `SAVESTATE_URL` | `https://save-state-jade.vercel.app` (no trailing slash) |
| `CRON_SECRET` | Same value as `CRON_SECRET` on the Vercel project |

The workflow [`.github/workflows/sync-playstation-trophies.yml`](.github/workflows/sync-playstation-trophies.yml) runs daily at 04:30 UTC. You can also start that same job yourself. See [On-demand trophy catalog sync](#on-demand-trophy-catalog-sync).

It calls `node scripts/sync-playstation-trophies.mjs`, which:

1. `GET /api/trophies/catalog` with `x-cron-secret` for NPWR ids SaveState does not have yet
2. Fetches those sets from PSN
3. `POST /api/trophies/catalog` so the app can show names and cup art

If the secret is stale, that job fails. Renew NPSSO, update `PSN_NPSSO` (and `PSN_REFRESH_TOKEN` if you use it), then run the workflow once by hand.

---

## On-demand trophy catalog sync

This fetches official trophy names, descriptions, and icons for games SaveState has not cached yet. It does **not** upload your earned trophies. The PS5 payload still does that.

Two ways to start the same workflow:

| Where | How |
|---|---|
| Website or Android | Settings → **Sync & Health** → **Sync trophy catalog** |
| GitHub | **Actions → Sync PlayStation Trophy Catalog → Run workflow** on `main` |

The in-app button calls `POST /api/trophies/catalog-run`. The server asks GitHub to run the workflow. The app never sees a GitHub token. While a run is queued or in progress, the button stays disabled and the card shows Queued or Running. **View on GitHub** opens that run.

A green run can still do nothing. If every known game already has a catalog, the log says `No uncached trophy catalogs to sync.` and exits before it talks to Sony. That is expected. A new game has to show up from the console first.

The GitHub page works with no extra secret. The in-app button needs one Vercel variable:

| Where | Name | Value |
|---|---|---|
| Vercel project → Settings → Environment Variables | `GITHUB_DISPATCH_TOKEN` | Fine-grained PAT for `Yash8077/SaveState` |

Create it at GitHub → Settings → Developer settings → Fine-grained tokens.

- Resource owner `Yash8077`, only the SaveState repo
- **Actions:** Read and write
- **Contents:** Read-only
- Expiration: **No expiration**, or the longest date if that option is missing

Paste it into Vercel for Production (and Preview if you use it), then redeploy. A new variable does not apply to a deploy that is already running. This is not the NPSSO and it is not an Actions secret. GitHub revokes it only if it sits unused for a year. Pressing the button counts as use.

---

## Android APK

Pushes to `main` that touch `flutter_client/` build via [`.github/workflows/flutter_apk.yml`](.github/workflows/flutter_apk.yml). Manual dispatch is also available. The website is the same backend the APK talks to.

The Android app checks [GitHub Releases](https://github.com/Yash8077/SaveState/releases/latest) about a second after launch. If a newer `apk-N` exists, a sheet (portrait) or centered card (landscape) offers **Download & Install**. Settings → **App update** runs the same check by hand.

---

## Repo map

| Path | What |
|---|---|
| `src/` | Website + API (TanStack Start) |
| `flutter_client/` | Android app |
| `ps5/activity_logger/` | Console payload (`savestate-activity.elf`) |
| `migrations/` | Neon/Postgres schema |
| `docs/db-backup-restore.md` | Nightly encrypted backups, verify, and restore |
| `scripts/sync-playstation-trophies.mjs` | PSN catalog job |

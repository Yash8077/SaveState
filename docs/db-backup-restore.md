# Database backup and restore

SaveState's database is a Neon Postgres 18 project on the Free plan. Neon can rewind **production** about **6 hours**. That is the fast fix for a mistake you notice the same day. It does not help if Neon itself is broken, the project is deleted, or the bad write is older than the history window.

Two GitHub Actions cover that gap. Both live on `main`. GitHub only runs scheduled workflows from the default branch.

| Workflow | File | When it runs | What it touches |
|---|---|---|---|
| Nightly DB backup | [`.github/workflows/db-backup.yml`](../.github/workflows/db-backup.yml) | Every day at 20:30 UTC (02:00 IST), or **Run workflow** | Reads production. Writes an encrypted artifact. |
| DB restore / verify | [`.github/workflows/db-restore.yml`](../.github/workflows/db-restore.yml) | Verify on the 1st of each month at 21:00 UTC (02:30 IST), or **Run workflow** | Verify writes nowhere of yours. Restore writes only to the database in the secret you selected. |

The backup is a full schema plus data. The restore recreates tables, indexes, sequences, and constraints, then loads the rows.

## What is in the dump

`pg_dump` runs as custom format (`-Fc`) through a **direct** Neon connection. These four tables are stored as **schema only**. Their rows are large, rebuild on their own, and are not part of your library:

- `playstation_titles`
- `catalog_cache`
- `wikidata_relations_cache`
- `igdb_token_cache`

Everything else, including `user`, `game_entries`, `ps5_activity_events`, `game_trophies`, `ps5_trophy_sync_state`, and `_migrations`, is dumped with its rows.

The file is encrypted with GPG (AES-256, symmetric) and uploaded as a GitHub Actions artifact named `db-backup-<run id>`. Artifacts are kept **90 days**. After the first manual run, check the `ls -lh backup.dump` line in the log. That size is **before** encryption. If a dump grows past about 5 MB, lower `retention-days` in `db-backup.yml` so 90 copies stay under GitHub's artifact storage.

## Secrets

Nothing secret is in the workflow files. Add these in the repo, not in chat and not in a commit.

**Repository secrets** (Settings → Secrets and variables → Actions):

| Name | Value |
|---|---|
| `NEON_DIRECT_URL` | Direct connection string for the **production** branch. Pooling off. The hostname must **not** contain `-pooler`. |
| `BACKUP_PASSPHRASE` | A passphrase you generate yourself. Neon and GitHub do not issue one. |

Generate the passphrase once:

```bash
openssl rand -base64 32
```

Save it in a password manager **before** pasting it into GitHub. GitHub never shows a secret again. If this passphrase is lost, every encrypted dump is unreadable and there is no recovery.

**Environments** (Settings → Environments). Each environment has its own copy of a secret named `NEON_RESTORE_URL`. The workflow does not take a connection string as an input, because inputs are visible on a public repo.

| Environment | Required reviewer | `NEON_RESTORE_URL` points at |
|---|---|---|
| `db-restore-scratch` | no | Direct, non-pooled string for the `verify-db-backup` branch |
| `db-restore-production` | you | Direct, non-pooled string for `production` |

Use the pooled string for the app. Use the direct string for `pg_dump` and `pg_restore`. The pooler (PgBouncer, transaction mode) does not keep the session state a dump needs, so a pooled dump can fail or come out incomplete.

## Why there are two checks

**Verify** proves the file. It downloads the latest successful backup (or the run id you typed), decrypts it, and restores it into an empty Postgres 18 that exists only on the GitHub runner. It then checks that at least 17 public tables exist and that `"user"` is not empty, and it prints row counts. The runner is destroyed afterwards. Neon is not contacted. A wrong passphrase or a broken file fails the job, which emails you.

**Restore** writes that same file into a real database. It is never the monthly job. You have to start it, choose a target, and type `RESTORE` in the confirm field. Anything else fails on purpose. The write is one transaction (`--single-transaction --exit-on-error`). If it fails, the target is left as it was.

`verify-db-backup` is a Neon branch kept only as that scratch target. It is not the test. Looking at it before a restore proves nothing, because a new branch can be a copy of production. The proof is a restore into a database you emptied first, then the row counts.

## Run a backup

Actions → **Nightly DB backup** → **Run workflow**. Leave the inputs empty. There are none.

When it is green, open the log and confirm `ls -lh backup.dump` looks reasonable, then open the run's artifacts and confirm one `savestate-YYYY-MM-DD.dump.gpg` file is attached.

## Run verify

Actions → **DB restore / verify** → **Run workflow**:

- mode: `verify`
- target: leave `scratch` (ignored in this mode)
- run id: blank for the latest successful backup, or paste a backup run id
- confirm: leave blank

A good run decrypts with no passphrase error, prints `Last pg_restore messages` with nothing serious under it, and prints counts. The first proven run (5 Dec 2026, backup restored into the empty runner database) was:

| Table | Rows |
|---|---|
| public tables | 18 |
| `"user"` | 1 |
| `game_entries` | 27 |
| `ps5_activity_events` | 544 |
| `game_trophies` | 494 |
| `ps5_trophy_sync_state` | 10 |
| `_migrations` | 23 |

Those numbers only grow. A later verify should be at least this large, not a copy of this table forever.

## Restore onto the scratch branch

Do this when you want to see the dump land in Neon, not just on the runner. Production is not involved.

1. In the Neon console, confirm the connection you are about to use is the `verify-db-backup` branch. If the branch does not exist, create it from `production` with **Branch data and schema** (not schema-only). Parent: `production`.
2. Put that branch's **direct** connection string in the `db-restore-scratch` environment secret `NEON_RESTORE_URL`.
3. Empty the branch so a success is obvious. Run this **only** while connected to `verify-db-backup`:

```sql
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO neon_superuser;
GRANT ALL ON SCHEMA public TO PUBLIC;
```

4. Actions → **DB restore / verify** → **Run workflow**:

   - mode: `restore`
   - target: `scratch`
   - run id: blank, unless you want a specific backup
   - confirm: `RESTORE`

5. When it is green, list the objects and the counts on that same connection:

```sql
SELECT n.nspname AS schema, c.relname AS object, c.relkind
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND c.relkind IN ('r', 'p', 'v', 'm', 'S')
ORDER BY 1, 2;
```

```sql
SELECT 'user' AS t, count(*) FROM "user"
UNION ALL SELECT 'game_entries', count(*) FROM game_entries
UNION ALL SELECT 'ps5_activity_events', count(*) FROM ps5_activity_events
UNION ALL SELECT 'game_trophies', count(*) FROM game_trophies
UNION ALL SELECT 'ps5_trophy_sync_state', count(*) FROM ps5_trophy_sync_state
UNION ALL SELECT '_migrations', count(*) FROM _migrations
UNION ALL SELECT 'playstation_titles', count(*) FROM playstation_titles
UNION ALL SELECT 'catalog_cache', count(*) FROM catalog_cache
UNION ALL SELECT 'wikidata_relations_cache', count(*) FROM wikidata_relations_cache
UNION ALL SELECT 'igdb_token_cache', count(*) FROM igdb_token_cache;
```

`relkind` `r` is a table and `S` is a sequence. You want 18 tables, the same library counts as the backup's verify log, and **0** rows in the four cache tables.

6. Wipe the branch again with the `DROP SCHEMA` statement above. Leave the empty branch in place so the next scratch restore has somewhere to go. Do not point the app at it.

## Restore production

Use Neon's own instant restore if the bad write was in the last 6 hours. It is faster and more precise.

Use this workflow only for an older backup, or when Neon history is not available. Take a Neon snapshot of production first. The Free plan keeps a single snapshot, so a new one replaces the old one.

1. Confirm `NEON_RESTORE_URL` inside the **`db-restore-production`** environment is the direct production string. That environment must have you as a required reviewer.
2. Run the workflow with mode `restore`, target `production`, confirm `RESTORE`.
3. GitHub pauses the job until you approve it on the run page. Approving it is what writes production.
4. After it finishes, point `NEON_RESTORE_URL` in `db-restore-production` back only if you had temporarily changed it. Leave the scratch secret on `verify-db-backup`.
5. The four cache tables come back empty and refill as the app and the catalog job run. Signed-in pages may be cold for a minute.

If Neon is down, put a direct string for a new Postgres (another Neon project, or any Postgres 18) into `NEON_RESTORE_URL` on the environment you are about to run, then run restore mode at that target.

## Decrypt a dump on your machine

Only if you need the file outside Actions. Download the artifact from the backup run, unzip it, and decrypt with the passphrase from the password manager, not from memory of the GitHub form:

```bash
gpg --output backup.dump --decrypt savestate-YYYY-MM-DD.dump.gpg
pg_restore --list backup.dump | head -30
```

`pg_restore --list` does not write to a database. It prints the dump's table of contents. Your local `pg_restore` must be version 18 or newer. A list of tables means the file and the passphrase are good.

## What not to do

- Do not paste `NEON_DIRECT_URL`, `NEON_RESTORE_URL`, or `BACKUP_PASSPHRASE` into chat, issues, or commits.
- Do not run `DROP SCHEMA` against production. Read the host in the Neon connection panel and confirm the branch name first.
- Do not choose target `production` to "see if it works". That is what the scratch branch is for.
- Do not use a `-pooler` hostname for either workflow.

# delta-kit — Almuarif17 (patch engine + fleet home)

Reusable GitHub workflow that makes tiny patch updates for your Android apps.
**Cost: $0 on public repos.** GitHub does all the work; your phone only taps.

## What's here
- `.github/workflows/delta-publish.yml` — compute + verify patches, publish Release, `update.json` last
- `fleet.yml` — master list of all your apps (DeltaDeck reads this)
- `scripts/` — patch + signer-check helpers
- `schema/` — the frozen `update.json` format (v2)

## After uploading (IMPORTANT, phone taps)
1. **Releases** (right side of repo page) → **Create a new release**
2. **Choose a tag** → type `v1` → **Create new tag**
3. Title: `v1` → **Publish release**
   - This tag is what every app template points to (`@v1`). Without it, builds fail.

## Rules (never break)
- Repos stay **Public** (free builds + no-login downloads for users)
- Never reuse a version tag · `update.json` always uploaded last
- Every patch is verified in CI before publishing — fail closed

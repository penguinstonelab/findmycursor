# FindMyCursor — current state (2026-11-29)

**Done:**
- v0.1.0 app (`Sources/main.swift`): menu bar scope icon; Ctrl+Ctrl trigger; sonar rings that
  **collapse inward** onto the cursor; 6 persisted ring-size presets, from Standard (160pt, 3 rings) to
  Ultra Mega Stupid Extra Large (7200pt, 12 rings), for ultrawide and AR-headset use.
- **Verified live on the M2** (2026-11-29, commit `72a030a`): `make test` passes 14/14; `make install`
  builds the universal app and DMG; the Input Monitoring grant, Test Ping, the double-tap trigger and the ring
  visuals all work on screen.
- Also built on the Air (`ssh air`). Its CLT default SDK 27.0 is too new for its compiler, so
  `scripts/sdk.sh` falls back to 26.5. The M2 needed no fallback.
- `make install` with ad-hoc signing runs `tccutil reset ListenEvent com.penguinstone.findmycursor`, because
  each ad-hoc build has a new cdhash and macOS would otherwise keep the stale permission entry. Expect
  to re-grant Input Monitoring after every local reinstall.
- Release workflow: `.github/workflows/release.yml` (a `v*` tag → DMG on a GitHub Release).
- **Published 2026-11-29:** public repo https://github.com/penguinstonelab/findmycursor, owned by the
  lab's free GitHub org `penguinstonelab` (created by the operator 2026-11-29; members `pannexternal`
  and `panndabear00`). Tag `v0.1.0` pushed. Commits are authored as `Penguinstone <hello@penguinstone.com>`
  (history rewritten before the first push; this repo's local git config is set to match).

**Not verified yet:**
- Launch at Login (SMAppService with an ad-hoc signature) — not in the M2 report.
- Opening the DMG and doing the drag-to-Applications install by hand, the way a downloader would, including
  the Gatekeeper "Open Anyway" step on a quarantined download.

**Board:** Linear project [FindMyCursor](https://linear.app/penguinstone/project/findmycursor-0cd87b5e8f9b) (team LAB, initiative Penguinstone). Open cards: LAB-54 nicer DMG install window; LAB-55 Developer ID signing + notarization (needs-pann).

**Next (operator gates):**
1. Download the DMG from the v0.1.0 release on a Mac and run the two unverified checks above.
   The M2 clone predates the history rewrite: `git remote set-url origin https://github.com/penguinstonelab/findmycursor.git && git fetch && git reset --hard origin/main`.
2. Later: Apple Developer ID ($99/yr) → sign with `SIGN_IDENTITY` + notarize in CI. That removes the
   Gatekeeper warning and stops updates from resetting Input Monitoring.
3. Optional: landing section on penguinstone.com.

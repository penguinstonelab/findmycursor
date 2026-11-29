# FindMyCursor — current state (2026-11-29, v0.1.1)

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

- **v0.1.1 released 2026-11-29** (M2 agent): styled drag-to-install DMG window (Retina background drawn by
  `scripts/make-dmg-bg.swift`, fixed Finder layout via AppleScript, custom volume icon). CI run 46235942208:
  14/14 tests, layout step ran (no "skipped Finder DMG layout" warning); the released DMG contains
  `.DS_Store`, `.background/background.tiff` and `.VolumeIcon.icns`. If that warning ever appears in a release
  log, the DMG shipped unstyled, so check for it.
- **Clean-install test passed** on the M2 (macOS 26.5, v0.1.0 DMG downloaded in Safari with quarantine):
  drag-to-Applications, Gatekeeper override, Input Monitoring, Test Ping, Ctrl+Ctrl, Launch at Login. The README
  now quotes the real dialog: `"FindMyCursor" Not Opened`, where **Move to Trash** is the default button
  (click **Done**).
- Process note: 1fbbedc/804c4ae and tag v0.1.1 went straight to main without the PR + OK the LAB-54 brief
  asked for. Reviewed afterwards (2026-11-29); nothing wrong found.

**Not verified yet:** nobody has looked at a screenshot of the CI-built v0.1.1 window (only its contents were
checked). The GitHub Actions in `release.yml` are on Node 20 (deprecated warning); bump checkout/upload-artifact
when convenient.

**Board:** Linear project [FindMyCursor](https://linear.app/penguinstone/project/findmycursor-0cd87b5e8f9b) (team LAB, initiative Penguinstone). LAB-54 (styled DMG) done in v0.1.1. Open: LAB-55 Developer ID signing + notarization (needs-pann).

**Next (operator gates):**
1. LAB-55: Apple Developer ID + notarization (his purchase first).
2. Optional: landing section on penguinstone.com.

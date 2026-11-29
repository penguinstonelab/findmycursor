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

**Not verified yet:**
- Launch at Login (SMAppService with an ad-hoc signature) — not in the M2 report.
- Opening the DMG and doing the drag-to-Applications install by hand, the way a downloader would, including
  the Gatekeeper "Open Anyway" step on a quarantined download.
- The GitHub Actions run (no remote yet).

**Next (operator gates):**
1. **Waiting on operator go:** create the public GitHub repo, push `main`, tag `v0.1.0` to publish
   the first release. Then check the CI run and download the released DMG to run the two checks above.
2. Later: Apple Developer ID ($99/yr) → sign with `SIGN_IDENTITY` + notarize in CI. That removes the
   Gatekeeper warning and stops updates from resetting Input Monitoring.
3. Optional: landing section on penguinstone.com.

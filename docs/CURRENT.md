# FindMyCursor — current state (2026-11-28)

**Done:** v0.1.0 app (`Sources/main.swift`), ad-hoc signed universal DMG built on the Air
(`ssh air`, Swift 6.3 CLT; its default SDK 27.0 is too new for that compiler, so `scripts/sdk.sh` falls
back to 26.5). Detector timing tests pass (`make test`). Release workflow in `.github/workflows/release.yml`.

**Not verified yet:** the rings and Input Monitoring prompt on a real screen (built over ssh only);
Launch at Login with an ad-hoc signature; the GitHub Actions run (no remote yet).

**Next (operator gates):**
1. Try the DMG on your Mac; tune ring size/speed in `Config` if needed.
2. Create the public GitHub repo and push; tag `v0.1.0` to publish the first release.
3. Later: Apple Developer ID ($99/yr) → sign with `SIGN_IDENTITY` + notarize in CI, which removes the
   Gatekeeper warning. Ad-hoc builds also lose Input Monitoring permission on every update, because the
   signature changes each build. A Developer ID fixes that too.
4. Optional: landing section on penguinstone.com.

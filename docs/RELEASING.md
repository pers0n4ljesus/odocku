# Releasing Odocku

Free release: a DMG on GitHub Releases signed with a self-signed certificate, updates through Sparkle with the
appcast on GitHub Pages (user decisions 2026-12-11, 2026-12-12). No Apple Developer account involved.
0.1.0 and 0.2.0 were ad-hoc signed; from 0.3.0 every release is signed with the same certificate.

## Once
- **Code signing certificate.** "Odocku Release Signing" (self-signed, code signing only, valid until 2046) is in
  the maintainer's login Keychain; `scripts/release.sh` refuses to run without it. macOS ties Accessibility and
  Screen Recording grants to *identifier + this certificate*, so **every release must use the same one**: a new
  certificate makes all users grant permissions again. Back it up once: Keychain Access › login › My Certificates ›
  "Odocku Release Signing" › File › Export Items… › .p12 with a strong password → password manager, never the repo.
  On a new Mac, double-click the .p12 to import it. Only if it is lost for good, create a new one (same name, as in
  the 2026-12-12 commit "release: sign with a stable certificate") and say so in that release's notes.
- **Signing key.** Sparkle's EdDSA private key is in the maintainer's login Keychain, account `odocku`. The public
  half is `SUPublicEDKey` in `project.yml`. Back the private key up somewhere safe (a password manager), never in
  the repo. Without it no update can ever be shipped to existing users:
  `build/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys --account odocku -x odocku-sparkle-key.txt`
  (tools appear there after `xcodebuild -resolvePackageDependencies -project Odocku.xcodeproj -scheme Odocku -clonedSourcePackagesDirPath build/SourcePackages`).
- **Pages.** Done for 0.1.0: the public repo's `gh-pages` branch holds `appcast.xml` (+ `.nojekyll`) and Pages
  deploys from branch `gh-pages`, folder `/`. The feed URL is
  `https://pers0n4ljesus.github.io/odocku/appcast.xml` (`SUFeedURL`).

## Each release
1. Bump `CFBundleShortVersionString` (e.g. 0.2.0) **and** `CFBundleVersion` (always increase: Sparkle compares it)
   in `project.yml`. Write `docs/release-notes/<version>.md` (GitHub Release) and `<version>.html` (an HTML
   fragment, no `<body>`: Sparkle embeds it in the appcast and shows it in the update window). Commit.
2. `scripts/test.sh` then `scripts/release.sh` → `build/release/Odocku-<version>.dmg` and `build/release/appcast.xml`
   (the published appcast plus this version, signed).
3. Smoke test the DMG: install, open (Privacy & Security › Open Anyway), grant permissions, hide the Dock,
   force-quit Odocku (`kill -9`) and check the Dock comes back.
4. Tag and publish: `gh release create v<version> build/release/Odocku-<version>.dmg --title "Odocku <version>" --notes-file docs/release-notes/<version>.md`.
   The DMG must be live at `…/releases/download/v<version>/Odocku-<version>.dmg` before the appcast goes out.
5. Publish the appcast: copy `build/release/appcast.xml` onto the `gh-pages` branch, commit, push.
6. Check: an older install finds the update from Settings › About › Check for Updates….
   Debug builds never check for updates (Sparkle would replace a dev build with the release in place).

## What users see (README covers it)
- First open: Gatekeeper blocks the app (not notarized) → System Settings › Privacy & Security › Open Anyway.
- Updates keep Accessibility and Screen Recording from 0.3.0 on (same certificate). Once, updating from an ad-hoc
  build (0.1.0/0.2.0) to 0.3.0, the old entry still shows as on but no longer counts, and switching it off and on
  doesn't help: remove it with – and grant again (Settings › General › Permissions shows the real status). DockGuard re-registers itself; hiding the Dock resumes within ~20 s.

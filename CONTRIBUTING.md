# Contributing

Issues and pull requests are welcome.

1. Put decision logic in `Sources/CloseQuitsCore` and cover it with tests.
2. Run `swift test` and `./scripts/build-app.sh` before opening a pull request.
3. Test window behaviour by hand: a single window, two windows, an unsaved document, and an excluded app.

## Releasing

1. Update `VERSION` and `CHANGELOG.md`.
2. Tag and push: `git tag v1.2.3 && git push origin v1.2.3`.

The release workflow builds and publishes the zip, then updates the cask in [homebrew-tap](https://github.com/swpknl/homebrew-tap). That last step needs a `HOMEBREW_TAP_TOKEN` secret: a fine-grained token with **Contents: Read and write** on the tap repository only.

 To sign and notarize it, add these repository secrets (requires a paid Apple Developer account):

| Secret | Value |
|---|---|
| `CERTIFICATE_P12` | Base64 of your exported Developer ID Application certificate |
| `CERTIFICATE_PASSWORD` | Password for that file |
| `SIGN_IDENTITY` | `Developer ID Application: Name (TEAMID)` |
| `APPLE_ID` | Your Apple ID email |
| `APPLE_TEAM_ID` | Your team ID |
| `APPLE_APP_PASSWORD` | An app-specific password |

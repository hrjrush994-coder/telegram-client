# Yousef configuration

`yousef-configuration.json` is the build configuration for Yousef's
Telegram iOS client (fork of Swiftgram). It is used by
`.github/workflows/build.yml` instead of the repo's bundled
`appstore-configuration.json` (which holds the official app's credentials
and must never be used for our build).

## API keys

`api_id` and `api_hash` are Yousef's existing keys from his
my.telegram.org app (JoeTranscribeBot) — used as-is per his decision, no
rename. The keys are app-level credentials (same kind Telegram's own
public clients embed); if Telegram ever revokes them, only this app
stops working — the account itself is unaffected.

## Identity

- Bundle ID: `com.yousef.telegram` (own App ID, no collision with the
  official Telegram app)
- Display name: `Yousef TG` (set in `Telegram/BUILD`, ASCII only)
- Team ID: `C67CF9S4VU` — the fake team in the regenerated provisioning profiles under `build-system/fake-codesigning/profiles/` (same self-signed cert as the originals, only the bundle changed to `com.yousef.telegram` with a fresh expiry). This only has to match the profiles; AltStore re-signs with the real team at install time.
- Not an App Store build, no IAP product, Siri/iCloud off — same as the
  minimal development template, so it stays installable via AltStore on a
  free Apple ID.

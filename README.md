# Morning Guard

Open-source morning routine app for **Android** and **iOS**. Finish a simple goal first (Bible reading, a walk, or a quiet timer). Non-essential notifications wait, then show up in one digest.

**Site:** [morning-guard.codingagents.cc](https://morning-guard.codingagents.cc/)  
**Privacy:** [morning-guard.codingagents.cc/privacy](https://morning-guard.codingagents.cc/privacy/)  
**Current version:** 1.0.24

[![CI](https://github.com/kennethteh90/morning-guard/actions/workflows/ci.yml/badge.svg)](https://github.com/kennethteh90/morning-guard/actions/workflows/ci.yml)

<p>
  <img src="https://morning-guard.codingagents.cc/assets/screenshots/raw/home.png" alt="Morning Guard home" width="180" />
  <img src="https://morning-guard.codingagents.cc/assets/screenshots/raw/goal.png" alt="Morning goal" width="180" />
  <img src="https://morning-guard.codingagents.cc/assets/screenshots/raw/digest.png" alt="Notification digest" width="180" />
</p>

## What it does

- **Morning gate.** During the morning window, non-essential notifications stay out of the shade. Alarms, calls, and apps on the bypass list can still break through.
- **Digest.** Held alerts stay on the phone and are listed after the goal. Android does not let apps put them back in the status bar.
- **Verifiable goals.** Bible chapter, timed focus, or Health Connect steps.
- **Emergency bypass.** A hashed passphrase unlocks the phone without finishing the goal.
- **Optional alarm.** Exact morning alarm, rescheduled on boot.
- **Local first.** Notification text stays on device. Sign-in is optional and only syncs streaks and Bible highlights.

Android holds notifications through a notification listener. iOS cannot read other apps' notifications, so it uses Screen Time shields for apps you choose. Domain rules live in Android `:core:domain` (pure Kotlin) and the iOS `MorningGuardCore` Swift package. See [docs/PLAN-IOS.md](docs/PLAN-IOS.md).

## Architecture

| Layer | Role |
| --- | --- |
| `core/domain` | Gate state machine, goals, bypass rules. No Android APIs. |
| `core/data` | Room, DataStore, repositories, platform adapters |
| `app` | Compose UI, notification listener, alarm, Health Connect |
| `ios/` | SwiftUI app plus Screen Time monitor, shield config, and shield action extensions |
| `workers/bible-cache` | Cloudflare Worker in front of API.Bible. The app never embeds `API_BIBLE_KEY`. |
| `supabase/` | Optional auth and streak/highlight sync |

Store privacy notes: [docs/app-store-privacy-labels.md](docs/app-store-privacy-labels.md). Android notification listener: [docs/play-notification-listener-compliance.md](docs/play-notification-listener-compliance.md).

## Android quick start

1. Install Android SDK 35 and JDK 17.
2. Copy `local.properties.example` to `local.properties` and set `sdk.dir`.
3. Optional: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SENTRY_DSN`, `GOOGLE_WEB_CLIENT_ID`.
4. Build and test:

```bash
./gradlew test lint detekt assembleFullDebug
```

Grant **Notification access** in system settings for the listener service.

**Demo presenter app** (package `com.morningguard.app.demo`):

```bash
./gradlew :app:assembleDemoDebug
./scripts/serve-phone-apk.sh --demo
```

Bible chapters: deploy [workers/bible-cache](workers/bible-cache/README.md) and set `BIBLE_PROXY_BASE_URL`. Open translations (WEB/KJV) work without client secrets. NIV/NKJV/NLT require Play Integrity on Android or App Attest on iOS. Without the proxy, the phone uses [bible-api.com](https://bible-api.com).

Some licensed translations omit verses that are not in their base text (John 5:4 is a common example). The app skips empty verses, so chapter view may jump. That matches the translation.

## iOS

SwiftUI app and Screen Time extensions live under [`ios/`](ios/). See [`ios/README.md`](ios/README.md) for XcodeGen, signing, and device testing. An HTML mockup is available for review without a device: [`site/ios-demo`](site/ios-demo/README.md).

## Auth, signing, and stores

- Magic link setup: [docs/supabase/SETUP.md](docs/supabase/SETUP.md)
- Release signing and Play upload: [docs/cloud-release.md](docs/cloud-release.md)
- Play Console fill-in: [docs/play-console-fill-in.md](docs/play-console-fill-in.md)
- Public site deploy: [site/auth-landing](site/auth-landing/README.md)

CI builds work without secrets. Supabase shows as unconfigured in those APKs.

## CI / CD

- **CI** (`.github/workflows/ci.yml`): `test`, `detekt`, `lint` on PRs and pushes to `main`.
- **Release** (`.github/workflows/release.yml`): signed `bundleFullRelease` when `version.properties` changes on `main`, or by manual dispatch.
- **iOS** (`.github/workflows/ios.yml`, `.github/workflows/ios-release.yml`): compile on PRs; TestFlight upload on version tags.

Versioning is `version.properties` → `versionName` / `versionCode`. History is in [CHANGELOG.md](CHANGELOG.md).

## License

[Apache-2.0](LICENSE). See [NOTICE](NOTICE).

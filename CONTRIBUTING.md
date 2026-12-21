# Contributing

Thanks for helping improve Morning Guard.

## Android

Requires JDK 17 and Android SDK 35.

```bash
cp local.properties.example local.properties   # set sdk.dir
./gradlew test lint detekt assembleFullDebug
```

Keep domain rules in `:core:domain` free of Android framework types so they stay unit-testable. UI and platform adapters belong in `:core:data` and `:app`.

## iOS

See [ios/README.md](ios/README.md). Domain rules that should match Android belong in `MorningGuardCore`.

## Pull requests

1. Branch from `main`.
2. Keep the change focused and add or update tests.
3. Run the Android CI commands above. For iOS, confirm the Xcode project still generates.
4. Describe the behavior change, risk, and how you validated it.

Never commit `local.properties`, keystores, API keys, notification contents, or personal data. Use synthetic fixtures.

Security issues: follow [SECURITY.md](SECURITY.md) instead of opening a public issue.

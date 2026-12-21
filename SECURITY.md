# Security policy

## Supported versions

The latest `main` branch and the current store builds receive security fixes.

## Reporting a vulnerability

Please report vulnerabilities privately through GitHub **Security → Report a vulnerability** on this repository. Do not open a public issue. Include a description, reproduction steps, and the impact you observed. Expect an initial response within a week.

## Scope notes

- Notification title and text for held alerts stay on the device. They are not uploaded.
- Emergency bypass passphrases are hashed locally.
- The Bible cache Worker holds `API_BIBLE_KEY`. The mobile apps never embed that key.
- Licensed translations require Play Integrity (Android) or App Attest (iOS).
- Optional Supabase sync covers streaks and Bible highlights, not notification contents.
- CI builds without production secrets. Do not commit dotenv files, keystores, or tokens.

See also [docs/pii-and-encryption.md](docs/pii-and-encryption.md) and [docs/play-notification-listener-compliance.md](docs/play-notification-listener-compliance.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/icon-dark.png">
  <img src="assets/icon.png" width="64" height="64" alt="">
</picture>

# Metrix iOS

Created in [T3 Code](https://t3.codes).

An iPhone and iPad app for a [Metrix](https://github.com/snowskeleton/Metrix) analytics server. It uses only the server's public `/api/v1` REST API and has no third-party dependencies. Needs iOS 26.

- **Read:** dashboard with filters, live view, sessions, errors and event properties.
- **Edit:** create, rename and delete apps, replace an app's key, manage its feature flags and members. The app only offers what your role on the server allows.
- **Widgets:** Activity shows one metric with its chart, on the Home Screen and Lock Screen. Overview shows the dashboard's four numbers. Each widget has its own app and period.

User accounts, API tokens, the audit log and exports are on the server's website.

## Signing in

You sign in once, with the server's address and your email and password. The password isn't kept. The app stores the login session's token in the Keychain, on that device only, and swaps it for a new one about once a day (`POST /api/v1/auth/refresh`). The session lasts as long as you open the app at least every 90 days.

A new token is saved before it's first used, and the server accepts the old one until then, so a dropped connection can't sign you out. If you lose the device, change your password on the website; that ends all your sessions.

The widgets read the same token from the Keychain but never renew it, so they don't extend the session.

Servers without rotating sessions work too, but there you have to sign in again every 30 days.

## Working on it

`CLAUDE.md` has the rules for changing and releasing the app. `project.yml` is the source of truth for `Metrix.xcodeproj`; run `xcodegen generate` after changing it. New files under `App/`, `Core/`, `Widgets/`, `AppTests/` and `UITests/` show up in Xcode by themselves.

```sh
xcodebuild test -project Metrix.xcodeproj -scheme Metrix -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath .build/xcode
```

The UI test and `LiveServerTests` sign in to a real server and are skipped unless you name one. They create and delete an app, so use a local server (`npm run dev` in the Metrix repo). Set `TEST_RUNNER_METRIX_TEST_SERVER`, `TEST_RUNNER_METRIX_TEST_EMAIL`, `TEST_RUNNER_METRIX_TEST_PASSWORD`, and `TEST_RUNNER_METRIX_TEST_APP` to the name of an app that has events and errors. Plain `http` works for local addresses only.

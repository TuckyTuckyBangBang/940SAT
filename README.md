# 940 Saturdays

A presence app for parents. Local-only, no accounts, no servers.

## Structure

- [`940Saturdays/`](940Saturdays/) — iOS app (SwiftUI, SwiftData, StoreKit 2)
- [`docs/`](docs/) — public-facing site + legal pages (GitHub Pages)
- [`project.yml`](project.yml) — xcodegen config; regenerate `.xcodeproj` with `xcodegen generate`
- [`AppStoreMetadata.md`](AppStoreMetadata.md) — App Store Connect metadata draft

## Build

```bash
brew install xcodegen   # one-time
xcodegen generate
open 940Saturdays.xcodeproj
```

Run from Xcode (⌘R) — running via Xcode is required for the local StoreKit configuration file to activate during development.

## Deploy the docs site

GitHub Pages serves from `/docs` on `main`. See the "Git setup" section below.

## Privacy

All data is stored on-device via SwiftData. No servers, no accounts, no analytics. See [`docs/privacy.html`](docs/privacy.html).

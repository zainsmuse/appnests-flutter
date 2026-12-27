# AppNest Flutter

Flutter version of **AppNest** (https://appnests.pages.dev) — same design and
details as the web store. Free Android APK apps by **Zain Ullah (Prince Zain)**,
CEO and Founder. Direct download, no account, no ads, verified by owner.

- Official site: https://princezain.pages.dev
- Store: https://appnests.pages.dev
- Contact: uzain7285@gmail.com · 03085801356

## Features

- **Store** — navy hero with AppNest logo, white pill search, stats, Latest
  release, small CEO strip, category chips + Favorites, sort, app cards
  (icon, stars, version/size/downloads, Download, heart favourite).
- **App detail** — big icon, Download APK (size), Save favourite, stats,
  preview pictures with tap-to-zoom, About / What's new, App info
  (package, developer, version, permissions, SHA-256), How to install,
  ratings & reviews with write-review form, More apps.
- **CEO** — cover banner with OFFICIAL PROFILE chip, centered photo with
  gradient ring and small blue tick on the picture only, name/role/intro,
  tags, Email/Call, stats, Professional details, Apps by Zain Ullah.
- **Dashboard** — owner login (email **not** prefilled, manual entry),
  KPIs (published apps, downloads, 7-day downloads, avg rating, reviews,
  database status), Store Detail edit, login change, publish/unpublish,
  recent reviews with delete. Add/Edit App with icon/APK/preview upload is
  on the web dashboard (button opens it).
- Dark/light theme toggle (saved), pull-to-refresh, live data refresh.

## API (same backend as web, Cloudflare KV database)

Base: `https://appnests.pages.dev`

| Action | Endpoint |
|---|---|
| Store data | `GET /api/apps` |
| Download (counts, then APK) | `GET /api/download/<id>` |
| Favourite | `POST /api/favourite/<id>` `{on}` |
| Reviews | `GET/POST /api/reviews` |
| Login | `POST /api/login` |
| Dashboard | `GET /api/admin` (Bearer token) |
| Change login | `POST /api/change-login` |
| Store Detail | `POST /api/settings` |
| Publish toggle | `POST /api/apps/<id>/toggle` |
| Delete review | `DELETE /api/reviews/<id>` |

## Build (GitHub Actions, arm64)

Push to GitHub — `.github/workflows/build.yml` runs `flutter pub get`,
`flutter analyze`, `flutter test`, then
`flutter build apk --release --target-platform android-arm64 --split-per-abi`
and uploads `appnest-arm64-apk` artifact
(`app-arm64-v8a-release.apk`, small 64-bit build for Vivo Y21 and most
modern phones).

Local: `flutter pub get && flutter run`

Package: `com.princezain.appnest` · Version: 1.0.0+1 · Icon: AppNest logo
(not Flutter default).

<div align="center">

<img src="assets/images/logo/gallery_logo.svg" alt="Gallery logo" width="160" />

## Gallery

A visual media gallery and metadata explorer app built for Android with Flutter.

</div>

## Features

- **Pictures & Albums**: Clean 2-tab bottom navigation (`Pictures` as default, `Albums` in a 2-column grid with unified album listing).
- **Album Transfer Sidebar**: Swipe right to open the album rail (grid automatically switches to 3 columns) and drag-and-drop selected photos/videos directly into albums to copy or move.
- **Wide Format Support**: Handles JPEG, PNG, MP4, multi-page TIFF, SVG, motion photos, panoramas (photo spheres), 360° videos, and GeoTIFF.
- **Metadata & Search**: Inspect and edit EXIF/XMP/IPTC metadata, tags, dates, descriptions, ratings, and stats.
- **In-App Update Checker**: Automatically checks for updates on startup and manually via the 3-dot app bar menu.
- **Multi-Language**: JSON-based localization (`en.json`, `id.json`).

## Folder Structure

```text
.
├── assets/
│   ├── images/              # App images (logo, flags, map samples)
│   └── markdown/            # Markdown assets (terms.md)
├── lib/
│   ├── app/
│   │   ├── api/             # External API clients (*_api.dart)
│   │   ├── helpers/         # Helper utilities (*_helper.dart)
│   │   ├── models/          # Data models (*_model.dart)
│   │   ├── providers/       # State & image providers
│   │   ├── services/        # Business logic (*_service.dart)
│   │   ├── utils/           # General utilities
│   │   └── validations/     # Input validations
│   ├── config/              # App config (database, theme, flavor, mode, ref)
│   ├── locale/              # JSON translations (en.json, id.json)
│   ├── shared/              # Shared files
│   └── views/
│       ├── components/      # Reusable UI components & dialogs
│       ├── layouts/         # App layouts (main_layout.dart)
│       └── pages/           # App screens (*_page.dart)
└── plugins/                 # Local workspace & vendored plugins
```

## Permissions

| Purpose | Permission |
| --- | --- |
| Media collection read access | `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_VISUAL_USER_SELECTED`, `ACCESS_MEDIA_LOCATION` |
| Media collection write access | `MANAGE_MEDIA` |
| Media scan service feedback | `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PROCESSING`, `POST_NOTIFICATIONS`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `RECEIVE_BOOT_COMPLETED` |
| Update check & network | `INTERNET` |
| Wallpaper setting | `SET_WALLPAPER` |
| Vault lock | `USE_BIOMETRIC`, `USE_FINGERPRINT` |
| Keeping screen on | `WAKE_LOCK` |

## Project Setup

### Prerequisites
- Flutter SDK `3.50.1` (Dart `>=3.14.0 <4.0.0`)
- Android SDK

### Install Dependencies
```bash
flutter pub get
```

### Run App
```bash
flutter run
```

### Build Release APK
Universal APK:
```bash
flutter build apk --release
```

Split per ABI (smaller APK size):
```bash
flutter build apk --release --split-per-abi
```

### Release Signing (Optional)
Set the following environment variables (or configure `android/key.properties`) for release signing:
- `GALLERY_STORE_FILE`
- `GALLERY_STORE_PASSWORD`
- `GALLERY_KEY_ALIAS`
- `GALLERY_KEY_PASSWORD`
- `GALLERY_GOOGLE_API_KEY`

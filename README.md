# Al-Qari Mobile (Flutter)

Mobile application for **Al-Qari** — Quran reader, synced ayah audio player, and collaborative playlists backed by [Al-Qari-Server](https://github.com/LionRapes/Al-Qari-Server).

## Tech Stack
- **Flutter** 3.50+ / **Dart** 3.14+ (`strict-casts`, `strict-inference`, `strict-raw-types`)
- **Architecture:** Feature-first Clean Architecture (`domain`, `data`, `presentation`)
- **State Management:** Riverpod 3 (`flutter_riverpod` + `riverpod_annotation`)
- **Routing:** `go_router` (`StatefulShellRoute.indexedStack` + `app_links` deep links)
- **Networking & Serialization:** `dio`, `freezed`, `json_serializable`
- **Audio & Offline:** `just_audio`, `audio_session`, local MP3 download cache & TTL JSON cache
- **Localization:** Russian (`ru`) & English (`en`) via `flutter gen-l10n`

## Getting Started

1. **Install dependencies & generate code:**
   ```bash
   flutter pub get
   flutter gen-l10n
   dart run build_runner build
   ```

2. **Configure environment secrets & run:**
   ```bash
   cp .env.example .env
   # Edit .env and set API_BASE_URL and APP_LINK_HOST
   flutter run --dart-define-from-file=.env
   ```
   *(`.env` is listed in `.gitignore` and injected at compile time via `--dart-define-from-file=.env` without bundling plain-text secrets into app assets. Defaults to `http://10.0.2.2:8080` if omitted.)*

3. **Verify formatting, analysis, and tests:**
   ```bash
   dart format --output=none --set-exit-if-changed lib test
   dart analyze --fatal-infos
   flutter test
   ```

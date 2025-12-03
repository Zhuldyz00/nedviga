# Nedviga · Real Estate Experience

Flutter web/mobile experience focused on browsing, comparing and financing residential properties.  
The UI now highlights premium developments, mortgage programs and AR-powered navigation instead of tourism content.

## Key modules

- **Home** – curated properties, promo campaigns and quick access to platform tools.
- **Catalog** – searchable list with filters, map integration and detail pages.
- **Search Hub** – residences, financing programs, comparison dialog and custom filters.
- **Mortgage Center** – ready-made offers + calculator for payment simulations.
- **Navigation** – map view, viewing route planner and AR preview of surroundings.
- **Communication & Marketing** – chat with agents, help desk, marketing utilities for developers.

## Firebase configuration

Credentials from the previous project were removed.  
Before running the app, generate a new configuration that matches your Firebase project:

```bash
flutterfire configure \
  --project=<your-project-id> \
  --platforms=android,ios,web
```

This command will:
1. Regenerate `lib/firebase_options.dart` with live keys (currently placeholders).
2. Create platform files (`google-services.json`, `GoogleService-Info.plist`, etc.).  
   - Keep those files out of version control or add them to `.gitignore`.

If you prefer manual setup, replace every `REPLACE_WITH_*` placeholder in `lib/firebase_options.dart`
and add your platform config files under `android/app/` and `ios/Runner/`.

## Development

```bash
flutter pub get
flutter run
```

Recommended tools:

- `flutter test` – run widget/unit tests
- `flutter analyze` – static analysis
- `dart fix --apply` – apply safe fixes when upgrading SDK/dependencies

Feel free to adapt the copy, data fixtures and AR demos to your specific market focus. !*** End Patch

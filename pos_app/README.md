# Flutter POS App

A simple, local state-only Point-of-Sale app built with Flutter and Provider, suitable for demos and small shops.

## Features
- Product catalog with mock data
- Add to cart with quantity adjustments
- Cart summary and checkout (Cash/Card)
- Orders history with basic receipt info

## Project Structure
```
lib/
  models/
  providers/
  screens/
  widgets/
  utils/
```

## Getting Started
This repository does not include platform scaffolding (Android/iOS/web) because the Flutter SDK is not available in this environment.

1. Install Flutter: see `https://docs.flutter.dev/get-started/install`.
2. Clone this repository and open the `pos_app` directory.
3. Generate platform scaffolding:
   ```bash
   flutter create .
   ```
4. Fetch packages:
   ```bash
   flutter pub get
   ```
5. Run the app:
   ```bash
   flutter run
   ```

## Notes
- The app uses mock data; replace with your backend/POS integration as needed.
- State management via `provider`. Consider migrating to a backend + persistence for production.

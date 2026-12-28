# Product Explorer

A Flutter application for browsing products from the [DummyJSON Products API](https://dummyjson.com/docs/products), built with Material 3, `flutter_bloc` (Cubit), `dio`, `get_it`, `equatable`, and `hive_ce` for offline caching.

## Features

- **Product List**: Paginated list (20 items per page) with pull-to-refresh, near-bottom infinite scroll, and Material 3 product cards.
- **Product Details**: Image gallery with page indicator, pricing & discount badge, rating, stock status, conditional brand, warranty, shipping, return policy, and customer reviews.
- **Offline Support**: Caches fetched products locally with `hive_ce` and displays an offline banner when serving cached data on `NetworkFailure`.
- **State Handling**: Dedicated loading (skeleton placeholders), empty, and error states with retry actions.

## Architecture

Feature-first layout under `lib/`:

- `core/`: Material 3 `AppTheme`, `DioClient` with timeouts, `Failure` types, and `get_it` dependency injection.
- `features/products/data/`: `ProductModel`, `ReviewModel`, `ProductRemoteDataSource`, `ProductLocalDataSource`, and `ProductRepositoryImpl`.
- `features/products/domain/`: `Product` and `Review` entities, and `ProductRepository` interface.
- `features/products/presentation/`: `ProductListCubit`, `ProductDetailCubit`, pages, and reusable widgets.

## Getting Started

```bash
flutter pub get
flutter run
```

## Verification

```bash
flutter analyze
flutter test
flutter build apk --release
```

## Screenshots

> Add device screenshots in `screenshots/` (e.g., `screenshots/product_list.png`, `screenshots/product_detail.png`, `screenshots/offline_mode.png`) after running on a device or emulator.

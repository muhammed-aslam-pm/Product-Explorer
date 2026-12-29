# Product Explorer

Flutter app for browsing and searching products from the [DummyJSON Products API](https://dummyjson.com/docs/products), with local offline caching via Hive.

## Screenshots

| Product List | Product Details | Offline Mode |
| --- | --- | --- |
| <img src="screenshots/product_list.jpg" width="240" alt="Product List" /> | <img src="screenshots/product_detail.jpg" width="240" alt="Product Details" /> | <img src="screenshots/offline_mode.jpg" width="240" alt="Offline Mode" /> |

## Setup

Prerequisites: Flutter SDK (`>=3.12.2` Dart SDK) and an Android/iOS emulator, connected device, or desktop target.

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run the app:
   ```bash
   flutter run
   ```
3. Build an Android APK:
   ```bash
   flutter build apk --release
   ```

## Tests & Static Analysis

All tests use `mocktail` and `bloc_test` and run without network access.

```bash
flutter analyze
flutter test
```

## CI

GitHub Actions runs `.github/workflows/ci.yml` on every push and pull request to install dependencies (`flutter pub get`), check static analysis (`flutter analyze`), and run the test suite (`flutter test`) on `ubuntu-latest` using the stable Flutter channel.

## Architecture

The project uses a feature-first layout under `lib/`:

- `core/`
  - `di/injection.dart`: `get_it` registrations (`Dio`, data sources, repository, cubits).
  - `network/dio_client.dart`: `Dio` instance configured for `https://dummyjson.com` with 10s timeouts.
  - `error/failure.dart`: `Failure` types (`NetworkFailure`, `ServerFailure`, `UnexpectedFailure`).
  - `theme/app_theme.dart`: Material 3 light and dark themes.
- `features/products/`
  - `domain/`: `Product` and `Review` entities (`equatable`) and the `ProductRepository` interface.
  - `data/`: `ProductModel`/`ReviewModel` JSON serialization, `ProductRemoteDataSource` (`/products`, `/products/search`, `/products/{id}`), `ProductLocalDataSource` (`hive_ce` JSON cache keyed by product ID), and `ProductRepositoryImpl`. On `NetworkFailure`, the repository falls back to cached data for the first page and product detail views while keeping pagination errors intact.
  - `presentation/`: `ProductListCubit` (initial load, debounced search, pagination, refresh) and `ProductDetailCubit`, along with pages and reusable widgets (`ProductCard`, `LoadingView`, `EmptyView`, `ErrorView`, `ShimmerBox`).

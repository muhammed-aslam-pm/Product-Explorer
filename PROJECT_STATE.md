# Product Explorer — Project State

## 1. Full Code

### `pubspec.yaml`

```yaml
name: product_explorer
description: "A new Flutter project."
# The following line prevents the package from being accidentally published to
# pub.dev using `flutter pub publish`. This is preferred for private packages.
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

# The following defines the version and build number for your application.
# A version number is three numbers separated by dots, like 1.2.43
# followed by an optional build number separated by a +.
# Both the version and the builder number may be overridden in flutter
# build by specifying --build-name and --build-number, respectively.
# In Android, build-name is used as versionName while build-number used as versionCode.
# Read more about Android versioning at https://developer.android.com/studio/publish/versioning
# In iOS, build-name is used as CFBundleShortVersionString while build-number is used as CFBundleVersion.
# Read more about iOS versioning at
# https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html
# In Windows, build-name is used as the major, minor, and patch parts
# of the product and file versions while build-number is used as the build suffix.
version: 1.0.0+1

environment:
  sdk: ^3.12.2

# Dependencies specify other packages that your package needs in order to work.
# To automatically upgrade your package dependencies to the latest versions
# consider running `flutter pub upgrade --major-versions`. Alternatively,
# dependencies can be manually updated by changing the version numbers below to
# the latest version available on pub.dev. To see which dependencies have newer
# versions available, run `flutter pub outdated`.
dependencies:
  flutter:
    sdk: flutter

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  flutter_bloc: ^9.1.2
  dio: ^5.12.0
  get_it: ^9.3.0
  equatable: ^3.0.0
  hive_ce: ^2.27.0
  hive_ce_flutter: ^2.7.0
  cached_network_image: ^4.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter

  # The "flutter_lints" package below contains a set of recommended lints to
  # encourage good coding practices. The lint set provided by the package is
  # activated in the `analysis_options.yaml` file located at the root of your
  # package. See that file for information about deactivating specific lint
  # rules and activating additional ones.
  flutter_lints: ^6.0.0
  mocktail: ^1.0.5
  bloc_test: ^10.0.1

# For information on the generic Dart part of this file, see the
# following page: https://dart.dev/tools/pub/pubspec

# The following section is specific to Flutter packages.
flutter:

  # The following line ensures that the Material Icons font is
  # included with your application, so that you can use the icons in
  # the material Icons class.
  uses-material-design: true
```

---

### `lib/main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/core/theme/app_theme.dart';
import 'package:product_explorer/features/products/presentation/pages/product_list_page.dart';

void main() {
  setupDependencies();
  runApp(const ProductExplorerApp());
}

class ProductExplorerApp extends StatelessWidget {
  const ProductExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const ProductListPage(),
    );
  }
}
```

### `lib/core/di/injection.dart`

```dart
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:product_explorer/core/network/dio_client.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  getIt.registerLazySingleton<Dio>(DioClient.create);

  getIt.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSource(dio: getIt<Dio>()),
  );

  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt<ProductRemoteDataSource>()),
  );

  getIt.registerFactory<ProductListCubit>(
    () => ProductListCubit(getIt<ProductRepository>()),
  );

  getIt.registerFactory<ProductDetailCubit>(
    () => ProductDetailCubit(getIt<ProductRepository>()),
  );
}
```

### `lib/core/error/failure.dart`

```dart
import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable implements Exception {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Network error. Please check your connection.',
  ]);
}

class ServerFailure extends Failure {
  const ServerFailure(
    super.message, {
    this.statusCode,
  });

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'An unexpected error occurred.',
  ]);
}
```

### `lib/core/network/dio_client.dart`

```dart
import 'package:dio/dio.dart';

class DioClient {
  DioClient._();

  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: 'https://dummyjson.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }
}
```

### `lib/core/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color _seedColor = Colors.teal;

  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );

    final isLight = brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isLight ? colorScheme.surfaceContainerLowest : colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor:
            isLight ? colorScheme.surfaceContainerLowest : colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isLight ? colorScheme.surface : colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}
```

### `lib/features/products/data/datasources/product_remote_data_source.dart`

```dart
import 'package:dio/dio.dart';
import 'package:product_explorer/core/network/dio_client.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.create();

  final Dio _dio;

  Future<({List<ProductModel> products, int total})> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products',
      queryParameters: {
        'limit': limit,
        'skip': skip,
      },
    );

    final data = response.data!;
    final products = (data['products'] as List<dynamic>)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final total = (data['total'] as num).toInt();

    return (products: products, total: total);
  }

  Future<ProductModel> getProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/products/$id');
    return ProductModel.fromJson(response.data!);
  }
}
```

### `lib/features/products/data/models/product_model.dart`

```dart
import 'package:product_explorer/features/products/data/models/review_model.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    super.brand,
    required super.availabilityStatus,
    required super.warrantyInformation,
    required super.shippingInformation,
    required super.returnPolicy,
    required List<ReviewModel> super.reviews,
    required super.thumbnail,
    required super.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      stock: (json['stock'] as num).toInt(),
      brand: json['brand'] as String?,
      availabilityStatus: json['availabilityStatus'] as String,
      warrantyInformation: json['warrantyInformation'] as String,
      shippingInformation: json['shippingInformation'] as String,
      returnPolicy: json['returnPolicy'] as String,
      reviews: (json['reviews'] as List<dynamic>? ?? const [])
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      thumbnail: json['thumbnail'] as String,
      images: (json['images'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'availabilityStatus': availabilityStatus,
      'warrantyInformation': warrantyInformation,
      'shippingInformation': shippingInformation,
      'returnPolicy': returnPolicy,
      'reviews': reviews
          .map(
            (e) => (e is ReviewModel
                    ? e
                    : ReviewModel(
                        rating: e.rating,
                        comment: e.comment,
                        date: e.date,
                        reviewerName: e.reviewerName,
                      ))
                .toJson(),
          )
          .toList(),
      'thumbnail': thumbnail,
      'images': images,
    };
  }
}
```

### `lib/features/products/data/models/review_model.dart`

```dart
import 'package:product_explorer/features/products/domain/entities/review.dart';

class ReviewModel extends Review {
  const ReviewModel({
    required super.rating,
    required super.comment,
    required super.date,
    required super.reviewerName,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String,
      date: DateTime.parse(json['date'] as String),
      reviewerName: json['reviewerName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
      'reviewerName': reviewerName,
    };
  }
}
```

### `lib/features/products/data/repositories/product_repository_impl.dart`

```dart
import 'package:dio/dio.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<({List<ProductModel> products, int total})> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      return await _remoteDataSource.getProducts(limit: limit, skip: skip);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  @override
  Future<ProductModel> getProduct(int id) async {
    try {
      return await _remoteDataSource.getProduct(id);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure('Request timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        return ServerFailure(
          'Server error (${statusCode ?? 'unknown'}).',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const UnexpectedFailure('Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnexpectedFailure();
    }
  }
}
```

### `lib/features/products/domain/entities/product.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:product_explorer/features/products/domain/entities/review.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    this.brand,
    required this.availabilityStatus,
    required this.warrantyInformation,
    required this.shippingInformation,
    required this.returnPolicy,
    required this.reviews,
    required this.thumbnail,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand;
  final String availabilityStatus;
  final String warrantyInformation;
  final String shippingInformation;
  final String returnPolicy;
  final List<Review> reviews;
  final String thumbnail;
  final List<String> images;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        price,
        discountPercentage,
        rating,
        stock,
        brand,
        availabilityStatus,
        warrantyInformation,
        shippingInformation,
        returnPolicy,
        reviews,
        thumbnail,
        images,
      ];
}
```

### `lib/features/products/domain/entities/review.dart`

```dart
import 'package:equatable/equatable.dart';

class Review extends Equatable {
  const Review({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
  });

  final int rating;
  final String comment;
  final DateTime date;
  final String reviewerName;

  @override
  List<Object?> get props => [rating, comment, date, reviewerName];
}
```

### `lib/features/products/domain/repositories/product_repository.dart`

```dart
import 'package:product_explorer/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<({List<Product> products, int total})> getProducts({
    int limit = 20,
    int skip = 0,
  });

  Future<Product> getProduct(int id);
}
```

### `lib/features/products/presentation/cubit/product_detail_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_state.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(this._repository) : super(const ProductDetailLoading());

  final ProductRepository _repository;
  int? _lastProductId;

  Future<void> loadProduct(int id) async {
    _lastProductId = id;
    emit(const ProductDetailLoading());

    try {
      final product = await _repository.getProduct(id);
      emit(ProductDetailLoaded(product));
    } on Failure catch (e) {
      emit(ProductDetailError(e.message));
    } catch (_) {
      emit(const ProductDetailError('An unexpected error occurred.'));
    }
  }

  Future<void> retry() async {
    final id = _lastProductId;
    if (id != null) {
      await loadProduct(id);
    }
  }
}
```

### `lib/features/products/presentation/cubit/product_detail_state.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

sealed class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

class ProductDetailLoading extends ProductDetailState {
  const ProductDetailLoading();
}

class ProductDetailLoaded extends ProductDetailState {
  const ProductDetailLoaded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

class ProductDetailError extends ProductDetailState {
  const ProductDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
```

### `lib/features/products/presentation/cubit/product_list_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  ProductListCubit(this._repository) : super(const ProductListInitial());

  static const int _pageSize = 20;

  final ProductRepository _repository;
  bool _isFetching = false;

  Future<void> loadProducts() => _fetchInitial();

  Future<void> refresh() => _fetchInitial();

  Future<void> _fetchInitial() async {
    if (_isFetching) return;
    _isFetching = true;
    emit(const ProductListLoading());

    try {
      final result = await _repository.getProducts(limit: _pageSize, skip: 0);
      if (result.products.isEmpty) {
        emit(const ProductListEmpty());
      } else {
        emit(ProductListLoaded(
          products: result.products,
          total: result.total,
        ));
      }
    } on Failure catch (e) {
      emit(ProductListError(e.message));
    } catch (_) {
      emit(const ProductListError('An unexpected error occurred.'));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductListLoaded) return;
    if (_isFetching || current.isLoadingMore || !current.hasMore) return;

    _isFetching = true;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    try {
      final result = await _repository.getProducts(
        limit: _pageSize,
        skip: current.products.length,
      );
      emit(ProductListLoaded(
        products: [...current.products, ...result.products],
        total: result.total,
      ));
    } on Failure catch (e) {
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: e.message,
      ));
    } catch (_) {
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: 'Failed to load more products.',
      ));
    } finally {
      _isFetching = false;
    }
  }
}
```

### `lib/features/products/presentation/cubit/product_list_state.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

sealed class ProductListState extends Equatable {
  const ProductListState();

  @override
  List<Object?> get props => [];
}

class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

class ProductListLoading extends ProductListState {
  const ProductListLoading();
}

class ProductListLoaded extends ProductListState {
  const ProductListLoaded({
    required this.products,
    required this.total,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Product> products;
  final int total;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => products.length < total;

  ProductListLoaded copyWith({
    List<Product>? products,
    int? total,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return ProductListLoaded(
      products: products ?? this.products,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }

  @override
  List<Object?> get props => [products, total, isLoadingMore, loadMoreError];
}

class ProductListEmpty extends ProductListState {
  const ProductListEmpty();
}

class ProductListError extends ProductListState {
  const ProductListError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
```

### `lib/features/products/presentation/pages/product_detail_page.dart`

```dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/entities/review.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_state.dart';
import 'package:product_explorer/features/products/presentation/widgets/error_view.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductDetailCubit>()..loadProduct(productId),
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (context, state) {
          return switch (state) {
            ProductDetailLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            ProductDetailError(:final message) => ErrorView(
                message: message,
                onRetry: () => context.read<ProductDetailCubit>().retry(),
              ),
            ProductDetailLoaded(:final product) => _ProductDetailContent(
                product: product,
              ),
          };
        },
      ),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  const _ProductDetailContent({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final images =
        product.images.isNotEmpty ? product.images : [product.thumbnail];
    final hasDiscount = product.discountPercentage > 0;
    final originalPrice = hasDiscount
        ? product.price / (1 - product.discountPercentage / 100)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ImageGallery(images: images),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.category.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${product.availabilityStatus} (${product.stock} in stock)',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product.title,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (product.brand != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    product.brand!,
                    style: textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: textTheme.headlineSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (originalPrice != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '\$${originalPrice.toStringAsFixed(2)}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-${product.discountPercentage.toStringAsFixed(0)}%',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: colorScheme.tertiary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Description',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.verified_user_outlined,
                          label: 'Warranty',
                          value: product.warrantyInformation,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          icon: Icons.local_shipping_outlined,
                          label: 'Shipping',
                          value: product.shippingInformation,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          icon: Icons.assignment_return_outlined,
                          label: 'Return Policy',
                          value: product.returnPolicy,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Reviews (${product.reviews.length})',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (product.reviews.isEmpty)
                  Text(
                    'No reviews yet.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: product.reviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) => _ReviewCard(
                      review: product.reviews[index],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageGallery extends StatefulWidget {
  const _ImageGallery({required this.images});

  final List<String> images;

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        SizedBox(
          height: 300,
          width: double.infinity,
          child: Container(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (_, index) => CachedNetworkImage(
                imageUrl: widget.images[index],
                fit: BoxFit.contain,
                placeholder: (_, _) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (_, _, _) => Icon(
                  Icons.image_not_supported_outlined,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        if (widget.images.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.images.length,
              (index) {
                final isActive = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final formattedDate = review.date.toLocal().toString().split(' ').first;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    review.reviewerName,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  formattedDate,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  index < review.rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 16,
                  color: colorScheme.tertiary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              review.comment,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
```

### `lib/features/products/presentation/pages/product_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_state.dart';
import 'package:product_explorer/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_explorer/features/products/presentation/widgets/empty_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/error_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/loading_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_card.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductListCubit>()..loadProducts(),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<ProductListCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Explorer'),
        actions: [
          BlocBuilder<ProductListCubit, ProductListState>(
            builder: (context, state) {
              if (state is! ProductListLoaded) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${state.products.length}/${state.total}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<ProductListCubit, ProductListState>(
        listenWhen: (previous, current) =>
            current is ProductListLoaded &&
            current.loadMoreError != null &&
            (previous is! ProductListLoaded ||
                previous.loadMoreError != current.loadMoreError),
        listener: (context, state) {
          if (state is ProductListLoaded && state.loadMoreError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.loadMoreError!)),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            ProductListInitial() || ProductListLoading() => const LoadingView(),
            ProductListEmpty() => EmptyView(
                onRefresh: () => context.read<ProductListCubit>().refresh(),
              ),
            ProductListError(:final message) => ErrorView(
                message: message,
                onRetry: () => context.read<ProductListCubit>().loadProducts(),
              ),
            ProductListLoaded(:final products, :final isLoadingMore) =>
              RefreshIndicator(
                onRefresh: () => context.read<ProductListCubit>().refresh(),
                child: ListView.separated(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: products.length + (isLoadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index >= products.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return ProductCard(
                      product: products[index],
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProductDetailPage(
                              productId: products[index].id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}
```

### `lib/features/products/presentation/widgets/empty_view.dart`

```dart
import 'package:flutter/material.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.message = 'No products found.',
    this.onRefresh,
  });

  final String message;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nothing here yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRefresh != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonalIcon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

### `lib/features/products/presentation/widgets/error_view.dart`

```dart
import 'package:flutter/material.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
```

### `lib/features/products/presentation/widgets/loading_view.dart`

```dart
import 'package:flutter/material.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final placeholderColor =
        Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.6);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: placeholderColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 72,
                      height: 18,
                      decoration: BoxDecoration(
                        color: placeholderColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: placeholderColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 120,
                      height: 14,
                      decoration: BoxDecoration(
                        color: placeholderColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 64,
                          height: 18,
                          decoration: BoxDecoration(
                            color: placeholderColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 22,
                          decoration: BoxDecoration(
                            color: placeholderColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `lib/features/products/presentation/widgets/product_card.dart`

```dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final hasDiscount = product.discountPercentage >= 1;
    final originalPrice = hasDiscount
        ? product.price / (1 - product.discountPercentage / 100)
        : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProductThumbnail(
                imageUrl: product.thumbnail,
                discountPercentage:
                    hasDiscount ? product.discountPercentage : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.category.toUpperCase(),
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const Spacer(),
                        _AvailabilityBadge(status: product.availabilityStatus),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product.brand != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        product.brand!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: textTheme.titleMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (originalPrice != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '\$${originalPrice.toStringAsFixed(2)}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: colorScheme.tertiary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                product.rating.toStringAsFixed(1),
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({
    required this.imageUrl,
    this.discountPercentage,
  });

  final String imageUrl;
  final double? discountPercentage;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 104,
            height: 104,
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: 104,
              height: 104,
              fit: BoxFit.cover,
              placeholder: (_, _) => const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (_, _, _) => Icon(
                Icons.image_not_supported_outlined,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        if (discountPercentage != null)
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '-${discountPercentage!.round()}%',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isLowOrOut = status.toLowerCase().contains('low') ||
        status.toLowerCase().contains('out');
    final dotColor = isLowOrOut ? colorScheme.error : colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          status,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
```

---

## 2. `flutter analyze` and `flutter test` Output

### `flutter analyze`

```text
PS C:\freelance\product_explorer> flutter analyze
Analyzing product_explorer...

warning - Unused import: 'package:flutter/material.dart'. Try removing the
       import directive - test\widget_test.dart:1:8 - unused_import

1 issue found. (ran in 23.8s)
```

### `flutter test`

```text
PS C:\freelance\product_explorer> flutter test
00:17 +1: All tests passed!
```

---

## 3. Requirement Status & File Evidence

| Requirement | Status | File Evidence |
| --- | --- | --- |
| List shows image, title, price, category, rating | **Done** | `lib/features/products/presentation/widgets/product_card.dart` renders `product.thumbnail` via `CachedNetworkImage`, `product.title`, `product.price`, `product.category`, and `product.rating`. `lib/features/products/presentation/pages/product_list_page.dart` renders `ProductCard` inside `ListView.separated`. |
| Loading, empty, error states with retry | **Done** | `lib/features/products/presentation/pages/product_list_page.dart` handles `ProductListInitial`/`ProductListLoading` (`LoadingView`), `ProductListEmpty` (`EmptyView` with `Refresh` button), and `ProductListError` (`ErrorView` with `Retry` calling `loadProducts()`). `lib/features/products/presentation/pages/product_detail_page.dart` handles `ProductDetailLoading` (`CircularProgressIndicator`) and `ProductDetailError` (`ErrorView` with `Retry` calling `retry()`). |
| Details show gallery, title, description, price, discount, rating, brand, category, stock | **Done** | `lib/features/products/presentation/pages/product_detail_page.dart` displays `_ImageGallery` (`PageView.builder` + animated dot indicator), `product.title`, `product.description`, `product.price`, `product.discountPercentage` (badge + strikethrough original price), `product.rating`, conditional `product.brand` (hidden if `null`), `product.category`, and `product.stock` alongside `product.availabilityStatus`. |
| Offline support | **Missing** | `hive_ce` and `hive_ce_flutter` are declared in `pubspec.yaml`, and `lib/core/storage/` exists, but there is no Hive initialization, no local data source, and `lib/features/products/data/repositories/product_repository_impl.dart` only delegates to `ProductRemoteDataSource`. Only network images are cached by `cached_network_image`. |
| Automated tests that need no network | **Partial** | `test/widget_test.dart` contains 1 offline widget test (`Tapping ProductCard navigates to ProductDetailPage`) using `mocktail` (`_MockProductRepository`). However, `bloc_test` is in `pubspec.yaml` and there are no unit tests for `ProductListCubit`, `ProductDetailCubit`, `ProductModel`, `ReviewModel`, `ProductRemoteDataSource`, or `ProductRepositoryImpl`. |

---

## 4. Bugs or Risks Found

1. **Unused import warning in `test/widget_test.dart`**: `flutter analyze` reports `unused_import` on line 1 (`import 'package:flutter/material.dart';`).
2. **No offline persistence**: `hive_ce` and `hive_ce_flutter` are unused, `lib/core/storage/` is empty, and `ProductRepositoryImpl` has no local cache fallback when offline.
3. **Strict JSON casts in `ProductModel.fromJson` / `ReviewModel.fromJson` / `ProductRemoteDataSource`**:
   - Required `String` fields (`title`, `description`, `category`, `availabilityStatus`, `warrantyInformation`, `shippingInformation`, `returnPolicy`, `thumbnail`, `reviewerName`, `comment`) and `DateTime.parse(json['date'] as String)` will throw `TypeError` or `FormatException` if the API omits or returns `null` for any of them.
   - `ProductRemoteDataSource` uses `response.data!` and `data['products'] as List<dynamic>`, which will throw if `response.data` is `null` or malformed. (`ProductRepositoryImpl` catches these and maps them to `UnexpectedFailure`.)
4. **Discount price calculation edge case**: In `product_card.dart` and `product_detail_page.dart`, `originalPrice` is computed as `product.price / (1 - product.discountPercentage / 100)`. If `discountPercentage` were `>= 100`, this would divide by zero or produce a negative value.
5. **Pagination failure UX**: In `product_list_page.dart`, if `loadMore()` fails, `loadMoreError` only shows a `SnackBar` once when `loadMoreError` changes; there is no inline retry footer at the bottom of the list.
6. **Low test coverage**: Only 1 navigation smoke test exists in `test/widget_test.dart`; pagination, duplicate-request blocking, error mapping in `ProductRepositoryImpl`, `ProductDetailCubit`, and model serialization are untested.
7. **Reported tap/navigation issue on device**: User reported tapping a product did not navigate on device despite `ProductCard` having `InkWell(onTap: ...)` and `test/widget_test.dart` passing navigation. This should be verified with a clean rebuild (`flutter clean` / fresh install) on the target device.

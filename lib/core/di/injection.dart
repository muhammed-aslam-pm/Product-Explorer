import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce/hive.dart';
import 'package:product_explorer/core/network/dio_client.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';

final getIt = GetIt.instance;

void setupDependencies({required Box<String> productsBox}) {
  getIt.registerLazySingleton<Dio>(DioClient.create);

  getIt.registerLazySingleton<Box<String>>(() => productsBox);

  getIt.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSource(dio: getIt<Dio>()),
  );

  getIt.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSource(getIt<Box<String>>()),
  );

  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      getIt<ProductRemoteDataSource>(),
      getIt<ProductLocalDataSource>(),
    ),
  );

  getIt.registerFactory<ProductListCubit>(
    () => ProductListCubit(getIt<ProductRepository>()),
  );

  getIt.registerFactory<ProductDetailCubit>(
    () => ProductDetailCubit(getIt<ProductRepository>()),
  );
}

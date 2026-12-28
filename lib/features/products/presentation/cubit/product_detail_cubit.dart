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
      if (isClosed) return;
      emit(ProductDetailLoaded(product));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(ProductDetailError(e.message));
    } catch (_) {
      if (isClosed) return;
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

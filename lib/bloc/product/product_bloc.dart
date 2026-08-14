import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/Service/productService.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final int _limit = 10;

  ProductBloc() : super(const ProductState()) {
    on<FetchProducts>(_onFetchProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
  }

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductState> emit,
  ) async {
    if (!event.isRefresh) {
      emit(state.copyWith(status: ProductStatus.loading, errorMessage: null));
    }

    try {
      final data = await ProductService.getProducts(page: 1, limit: _limit);
      emit(state.copyWith(
        status: ProductStatus.loaded,
        products: data,
        currentPage: 1,
        hasMore: data.length >= _limit,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProductStatus.error,
        errorMessage: _cleanErrorMessage(e),
      ));
    }
  }

  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<ProductState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore || state.status == ProductStatus.loading) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = state.currentPage + 1;
      final newData = await ProductService.getProducts(
        page: nextPage,
        limit: _limit,
      );
      emit(state.copyWith(
        products: [...state.products, ...newData],
        currentPage: nextPage,
        hasMore: newData.length >= _limit,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: _cleanErrorMessage(e),
      ));
    }
  }
}

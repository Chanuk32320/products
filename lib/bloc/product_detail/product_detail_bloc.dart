import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/Service/productService.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

class ProductDetailBloc
    extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc() : super(const ProductDetailState()) {
    on<FetchProductDetail>(_onFetchProductDetail);
    on<ClearProductDetail>(_onClearProductDetail);
  }

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> _onFetchProductDetail(
    FetchProductDetail event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(const ProductDetailState(status: ProductDetailStatus.loading));

    try {
      final product = await ProductService.getProductById(id: event.id);
      emit(ProductDetailState(
        status: ProductDetailStatus.loaded,
        product: product,
      ));
    } catch (e) {
      emit(ProductDetailState(
        status: ProductDetailStatus.error,
        errorMessage: _cleanErrorMessage(e),
      ));
    }
  }

  void _onClearProductDetail(
    ClearProductDetail event,
    Emitter<ProductDetailState> emit,
  ) {
    emit(const ProductDetailState());
  }
}

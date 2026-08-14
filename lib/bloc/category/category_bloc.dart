import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/Service/productService.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc() : super(const CategoryState()) {
    on<FetchCategories>(_onFetchCategories);
    on<FetchCategoryProducts>(_onFetchCategoryProducts);
  }

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> _onFetchCategories(
    FetchCategories event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(
      status: CategoryStatus.loading,
      categoryErrorMessage: null,
    ));

    try {
      final categoryList = await ProductService.getCategory();
      emit(state.copyWith(
        status: CategoryStatus.loaded,
        categories: categoryList,
      ));

      // โหลดสินค้าของหมวดหมู่แรกอัตโนมัติ
      if (categoryList.isNotEmpty) {
        final firstCategory = categoryList[0];
        final firstName = firstCategory.name ?? firstCategory.slug ?? '';
        if (firstName.isNotEmpty) {
          add(FetchCategoryProducts(categoryName: firstName));
        }
      }
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.error,
        categories: const [],
        categoryErrorMessage: _cleanErrorMessage(e),
      ));
    }
  }

  Future<void> _onFetchCategoryProducts(
    FetchCategoryProducts event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(
      selectedCategoryName: event.categoryName,
      isCategoryProductsLoading: true,
      categoryProductsErrorMessage: null,
    ));

    try {
      final products = await ProductService.getCategoryByname(
        keyword: event.categoryName,
      );
      emit(state.copyWith(
        categoryProducts: products,
        isCategoryProductsLoading: false,
        categoryProductsErrorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        categoryProducts: const [],
        isCategoryProductsLoading: false,
        categoryProductsErrorMessage: _cleanErrorMessage(e),
      ));
    }
  }
}

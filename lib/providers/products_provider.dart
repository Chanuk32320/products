import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Service/productService.dart';
import 'package:products/models/productsModel.dart';

class ProductsState {
  final List<ProductsModel> products;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int currentPage;
  final String? errorMessage;

  const ProductsState({
    this.products = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.errorMessage,
  });

  ProductsState copyWith({
    List<ProductsModel>? products,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? currentPage,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProductsNotifier extends StateNotifier<ProductsState> {
  ProductsNotifier() : super(const ProductsState());

  static const int _limit = 10;

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> fetchProducts({bool isRefresh = false}) async {
    if (isRefresh) {
      state = state.copyWith(currentPage: 1, hasMore: true);
    } else {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    try {
      final data = await ProductService.getProducts(page: 1, limit: _limit);
      state = state.copyWith(
        products: data,
        isLoading: false,
        currentPage: 1,
        hasMore: data.length >= _limit,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _cleanErrorMessage(e),
      );
    }
  }

  Future<void> loadMoreProducts() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final nextPage = state.currentPage + 1;
      final newData = await ProductService.getProducts(
        page: nextPage,
        limit: _limit,
      );

      state = state.copyWith(
        currentPage: nextPage,
        products: [...state.products, ...newData],
        hasMore: newData.length >= _limit,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: _cleanErrorMessage(e),
      );
    }
  }
}

final productsNotifierProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
      return ProductsNotifier();
    });

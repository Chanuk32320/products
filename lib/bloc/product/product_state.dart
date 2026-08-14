import 'package:equatable/equatable.dart';
import 'package:products/models/productsModel.dart';

enum ProductStatus { initial, loading, loaded, error }

class ProductState extends Equatable {
  final ProductStatus status;
  final List<ProductsModel> products;
  final bool hasMore;
  final int currentPage;
  final bool isLoadingMore;
  final String? errorMessage;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.hasMore = true,
    this.currentPage = 1,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  ProductState copyWith({
    ProductStatus? status,
    List<ProductsModel>? products,
    bool? hasMore,
    int? currentPage,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    hasMore,
    currentPage,
    isLoadingMore,
    errorMessage,
  ];
}

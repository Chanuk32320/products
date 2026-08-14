import 'package:equatable/equatable.dart';
import 'package:products/models/category.dart';
import 'package:products/models/productsModel.dart';

enum CategoryStatus { initial, loading, loaded, error }

class CategoryState extends Equatable {
  final CategoryStatus status;
  final List<Category> categories;
  final List<ProductsModel> categoryProducts;
  final String? selectedCategoryName;
  final bool isCategoryProductsLoading;
  final String? categoryErrorMessage;
  final String? categoryProductsErrorMessage;

  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.categoryProducts = const [],
    this.selectedCategoryName,
    this.isCategoryProductsLoading = false,
    this.categoryErrorMessage,
    this.categoryProductsErrorMessage,
  });

  CategoryState copyWith({
    CategoryStatus? status,
    List<Category>? categories,
    List<ProductsModel>? categoryProducts,
    String? selectedCategoryName,
    bool? isCategoryProductsLoading,
    String? categoryErrorMessage,
    String? categoryProductsErrorMessage,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      categoryProducts: categoryProducts ?? this.categoryProducts,
      selectedCategoryName: selectedCategoryName ?? this.selectedCategoryName,
      isCategoryProductsLoading:
          isCategoryProductsLoading ?? this.isCategoryProductsLoading,
      categoryErrorMessage: categoryErrorMessage,
      categoryProductsErrorMessage: categoryProductsErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    categories,
    categoryProducts,
    selectedCategoryName,
    isCategoryProductsLoading,
    categoryErrorMessage,
    categoryProductsErrorMessage,
  ];
}

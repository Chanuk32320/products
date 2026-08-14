import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Service/productService.dart';
import 'package:products/models/category.dart';
import 'package:products/models/productsModel.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return await ProductService.getCategory();
});

final selectedCategoryNameProvider = StateProvider<String?>((ref) => null);

final categoryProductsProvider = FutureProvider.autoDispose
    .family<List<ProductsModel>, String>((ref, categoryName) async {
  if (categoryName.isEmpty) return [];
  return await ProductService.getCategoryByname(keyword: categoryName);
});

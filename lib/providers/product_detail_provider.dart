import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Service/productService.dart';
import 'package:products/models/productsModel.dart';

final productDetailProvider = FutureProvider.autoDispose
    .family<ProductsModel, int>((ref, id) async {
  return await ProductService.getProductById(id: id);
});

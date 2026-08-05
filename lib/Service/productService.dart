import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:products/constants.dart';
import 'package:products/models/category.dart';
import 'package:products/models/productsModel.dart';

class ProductService {
  const ProductService();

  static Future<List<ProductsModel>> getProducts({
    int limit = 10,
    int skip = 0,
    int? page,
  }) async {
    final effectiveSkip = page != null ? (page - 1) * limit : skip;

    final url = Uri.https(publicUrl, '/products', {
      "limit": '$limit',
      "skip": '$effectiveSkip',
      "select": 'id,title,price,thumbnail',
    });

    final headers = {'Content-Type': 'application/json'};

    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = convert.jsonDecode(response.body);
      final List rawList = data['products'] ?? (data is List ? data : []);
      return rawList
          .map((e) => ProductsModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      try {
        final data = convert.jsonDecode(response.body);
        throw Exception(
          data['message'] ??
              'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      } catch (_) {
        throw Exception(
          'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      }
    }
  }

  static Future<ProductsModel> getProductById({required int id}) async {
    final headers = {'Content-Type': 'application/json'};
    final url = Uri.https(publicUrl, '/products/$id');
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = convert.jsonDecode(response.body);
      return ProductsModel.fromJson(data as Map<String, dynamic>);
    } else {
      try {
        final data = convert.jsonDecode(response.body);
        throw Exception(
          data['message'] ??
              'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      } catch (_) {
        throw Exception(
          'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      }
    }
  }

  static Future<List<ProductsModel>> getSearch({
    required String keyword,
  }) async {
    final headers = {'Content-Type': 'application/json'};

    final url = Uri.https(publicUrl, '/products/search', {"q": keyword});
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = convert.jsonDecode(response.body);
      final List rawList = data['products'] ?? (data is List ? data : []);
      return rawList
          .map((e) => ProductsModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      try {
        final data = convert.jsonDecode(response.body);
        throw Exception(
          data['message'] ??
              'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      } catch (_) {
        throw Exception(
          'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      }
    }
  }

  static Future<List<Category>> getCategory() async {
    final headers = {'Content-Type': 'application/json'};

    final url = Uri.https(publicUrl, '/products/categories');
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = convert.jsonDecode(response.body);
      final List rawList = data ?? (data is List ? data : []);
      return rawList
          .map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      try {
        final data = convert.jsonDecode(response.body);
        throw Exception(
          data['message'] ??
              'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      } catch (_) {
        throw Exception(
          'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      }
    }
  }

  static Future<List<ProductsModel>> getCategoryByname({
    required String keyword,
  }) async {
    final headers = {'Content-Type': 'application/json'};

    final url = Uri.https(publicUrl, '/products/category/$keyword');
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = convert.jsonDecode(response.body);
      final List rawList = data['products'] ?? (data is List ? data : []);
      return rawList
          .map((e) => ProductsModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      try {
        final data = convert.jsonDecode(response.body);
        throw Exception(
          data['message'] ??
              'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      } catch (_) {
        throw Exception(
          'เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (${response.statusCode})',
        );
      }
    }
  }
}

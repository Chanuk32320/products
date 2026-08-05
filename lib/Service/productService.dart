import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:products/constants.dart';
import 'package:products/models/category.dart';
import 'package:products/models/productsModel.dart';

class ProductService {
  const ProductService();

  static Exception _handleException(Object error) {
    if (error is Exception &&
        error.toString().startsWith('Exception: ') &&
        !error.toString().contains('SocketException') &&
        !error.toString().contains('ClientException') &&
        !error.toString().contains('TimeoutException')) {
      return error;
    }
    final errStr = error.toString().toLowerCase();
    if (errStr.contains('socketexception') ||
        errStr.contains('clientexception') ||
        errStr.contains('failed host lookup') ||
        errStr.contains('handshakeexception') ||
        errStr.contains('connection refused') ||
        errStr.contains('network is unreachable')) {
      return Exception(
        'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ กรุณาตรวจสอบการเชื่อมต่อของคุณ',
      );
    } else if (errStr.contains('timeoutexception')) {
      return Exception('หมดเวลาการเชื่อมต่อ กรุณาลองใหม่อีกครั้ง');
    } else if (errStr.contains('formatexception')) {
      return Exception('เกิดข้อผิดพลาดในการประมวลผลข้อมูลจากเซิร์ฟเวอร์');
    }
    return Exception('เกิดข้อผิดพลาดไม่ทราบสาเหตุ กรุณาลองใหม่อีกครั้ง');
  }

  static Exception _handleHttpResponseError(int statusCode, String body) {
    if (statusCode >= 500) {
      return Exception(
        'ระบบเซิร์ฟเวอร์เกิดข้อผิดพลาด กรุณาลองใหม่อีกครั้งในภายหลัง (Error $statusCode)',
      );
    } else if (statusCode == 404) {
      return Exception('ไม่พบข้อมูลที่ต้องการ (Error 404)');
    } else if (statusCode == 401 || statusCode == 403) {
      return Exception('ไม่มีสิทธิ์เข้าถึงข้อมูลสินค้า (Error $statusCode)');
    }
    try {
      final data = convert.jsonDecode(body);
      if (data is Map &&
          data.containsKey('message') &&
          data['message'] != null) {
        final rawMsg = data['message'].toString();
        return Exception('เกิดข้อผิดพลาด: $rawMsg');
      }
    } catch (_) {}
    return Exception('เกิดข้อผิดพลาดในการดึงข้อมูลสินค้า (Error $statusCode)');
  }

  static Future<List<ProductsModel>> getProducts({
    int limit = 10,
    int skip = 0,
    int? page,
  }) async {
    try {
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
        throw _handleHttpResponseError(response.statusCode, response.body);
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  static Future<ProductsModel> getProductById({required int id}) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      final url = Uri.https(publicUrl, '/products/$id');
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = convert.jsonDecode(response.body);
        return ProductsModel.fromJson(data as Map<String, dynamic>);
      } else {
        throw _handleHttpResponseError(response.statusCode, response.body);
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  static Future<List<ProductsModel>> getSearch({
    required String keyword,
  }) async {
    try {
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
        throw _handleHttpResponseError(response.statusCode, response.body);
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  static Future<List<Category>> getCategory() async {
    try {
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
        throw _handleHttpResponseError(response.statusCode, response.body);
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  static Future<List<ProductsModel>> getCategoryByname({
    required String keyword,
  }) async {
    try {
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
        throw _handleHttpResponseError(response.statusCode, response.body);
      }
    } catch (e) {
      throw _handleException(e);
    }
  }
}

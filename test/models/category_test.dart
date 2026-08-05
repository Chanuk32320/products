import 'package:flutter_test/flutter_test.dart';
import 'package:products/models/category.dart';

void main() {
  group('Category Model Unit Test', () {
    test('should correctly parse Category from valid JSON', () {
      // 1. Arrange (เตรียมข้อมูล)
      final Map<String, dynamic> jsonMap = {
        'slug': 'beauty',
        'name': 'Beauty',
        'url': 'https://dummyjson.com/products/category/beauty',
      };

      // 2. Act (ประมวลผลฟังก์ชันที่ต้องการทดสอบ)
      final category = Category.fromJson(jsonMap);

      // 3. Assert (ตรวจสอบผลลัพธ์)
      expect(category.slug, equals('beauty'));
      expect(category.name, equals('Beauty'));
      expect(category.url, equals('https://dummyjson.com/products/category/beauty'));
    });

    test('should convert Category instance to Map JSON', () {
      // 1. Arrange
      final category = Category(
        slug: 'electronics',
        name: 'Electronics',
        url: 'https://dummyjson.com/products/category/electronics',
      );

      // 2. Act
      final jsonResult = category.toJson();

      // 3. Assert
      expect(jsonResult['slug'], equals('electronics'));
      expect(jsonResult['name'], equals('Electronics'));
      expect(jsonResult['url'], equals('https://dummyjson.com/products/category/electronics'));
    });

    test('should handle null fields in Category JSON', () {
      // 1. Arrange
      final Map<String, dynamic> emptyJson = {};

      // 2. Act
      final category = Category.fromJson(emptyJson);

      // 3. Assert
      expect(category.slug, isNull);
      expect(category.name, isNull);
      expect(category.url, isNull);
    });
  });
}

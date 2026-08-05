import 'package:flutter_test/flutter_test.dart';
import 'package:products/models/productsModel.dart';

void main() {
  group('ProductsModel Unit Test', () {
    test('should correctly parse ProductsModel from JSON', () {
      // Arrange
      final jsonMap = {
        'id': 1,
        'title': 'Essence Mascara Lash Princess',
        'description': 'The Essence Mascara Lash Princess is a popular mascara...',
        'category': 'beauty',
        'price': 9.99,
        'discountPercentage': 7.17,
        'rating': 4.94,
        'stock': 5,
        'tags': ['beauty', 'mascara'],
        'brand': 'Essence',
        'sku': 'R33XF4WD',
        'weight': 2.0,
        'warrantyInformation': '1 month warranty',
        'shippingInformation': 'Ships in 1 month',
        'availabilityStatus': 'Low Stock',
        'returnPolicy': '30 days return policy',
        'minimumOrderQuantity': 24,
        'images': [
          'https://cdn.dummyjson.com/products/images/beauty/Essence%20Mascara%20Lash%20Princess/1.png'
        ],
        'thumbnail': 'https://cdn.dummyjson.com/products/images/beauty/Essence%20Mascara%20Lash%20Princess/thumbnail.png',
      };

      // Act
      final product = ProductsModel.fromJson(jsonMap);

      // Assert
      expect(product.id, equals(1));
      expect(product.title, equals('Essence Mascara Lash Princess'));
      expect(product.price, equals(9.99));
      expect(product.rating, equals(4.94));
      expect(product.tags, contains('beauty'));
      expect(product.images?.length, equals(1));
    });

    test('should convert ProductsModel instance to JSON', () {
      // Arrange
      final product = ProductsModel(
        100,
        'Test Smartphone',
        'A test phone description',
        'smartphones',
        699.99,
        10.0,
        4.5,
        50,
        ['phone', 'tech'],
        'TestBrand',
        'SKU12345',
        1.5,
        null, // dimensions
        '1 year',
        'Free shipping',
        'In Stock',
        null, // reviews
        '7 days',
        1,
        null, // meta
        ['http://image.com/1.jpg'],
        'http://image.com/thumb.jpg',
      );

      // Act
      final json = product.toJson();

      // Assert
      expect(json['id'], equals(100));
      expect(json['title'], equals('Test Smartphone'));
      expect(json['price'], equals(699.99));
      expect(json['brand'], equals('TestBrand'));
    });
  });
}

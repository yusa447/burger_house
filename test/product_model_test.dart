import 'package:burger_house/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Product modeli SQLite map dönüşümünü korur', () {
    const product = Product(
      id: 5,
      name: 'Test Burger',
      description: 'Test açıklaması',
      category: 'burger',
      price: 199.90,
      isActive: true,
    );

    final restored = Product.fromMap(product.toMap());

    expect(restored.id, 5);
    expect(restored.name, 'Test Burger');
    expect(restored.price, 199.90);
    expect(restored.isActive, isTrue);
  });
}

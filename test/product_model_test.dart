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

  test('Pasif ürün SQLite dönüşümünde pasif kalır', () {
    const product = Product(
      id: 9,
      name: 'Pasif Burger',
      description: 'Satış dışı ürün',
      category: 'burger',
      price: 120.0,
      isActive: false,
    );

    final map = product.toMap();
    expect(map['is_active'], 0);

    final restored = Product.fromMap(map);
    expect(restored.isActive, isFalse);
    expect(restored.description, product.description);
    expect(restored.category, product.category);
  });

  test('Yeni ürünün SQLite map verisinde id alanı bulunmaz', () {
    const product = Product(
      name: 'Yeni Ürün',
      description: '',
      category: 'sos',
      price: 10.0,
    );

    expect(product.toMap().containsKey('id'), isFalse);
    expect(product.toMap()['is_active'], 1);
    expect(Product.fromMap(product.toMap()).id, isNull);
  });

  test('SQLite tam sayı fiyatları double olarak okunur', () {
    final product = Product.fromMap({
      'id': 1,
      'name': 'Patates',
      'description': '',
      'category': 'patates',
      'price': 50,
      'is_active': 1,
    });

    expect(product.price, isA<double>());
    expect(product.price, 50.0);
  });

  test('copyWith yalnızca belirtilen alanları değiştirir', () {
    const original = Product(
      id: 7,
      name: 'Burger',
      description: 'Açıklama',
      category: 'burger',
      price: 150.0,
    );

    final updated = original.copyWith(price: 175.0, isActive: false);

    expect(updated.id, original.id);
    expect(updated.name, original.name);
    expect(updated.description, original.description);
    expect(updated.category, original.category);
    expect(updated.price, 175.0);
    expect(updated.isActive, isFalse);
    expect(original.price, 150.0);
    expect(original.isActive, isTrue);
  });
}

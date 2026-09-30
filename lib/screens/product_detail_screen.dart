import 'package:flutter/material.dart';

import '../core/category_ui.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../state/app_scope.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final category = CategoryUi.fromKey(product.category);
    final total = product.price * quantity;

    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Detayı')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Hero(
                    tag: 'product-${product.id}',
                    child: Container(
                      height: 245,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            category.color,
                            category.color.withValues(alpha: 0.35),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(category.emoji, style: const TextStyle(fontSize: 118)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Chip(
                        avatar: Icon(category.icon, size: 18),
                        label: Text(category.title),
                      ),
                      const Spacer(),
                      Text(
                        formatPrice(product.price),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    product.description,
                    style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.55),
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Adet',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          SizedBox(
                            width: 48,
                            child: Text(
                              '$quantity',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                          ),
                          IconButton.filled(
                            onPressed: () => setState(() => quantity++),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              decoration: const BoxDecoration(
                color: Color(0xFF171A1D),
                border: Border(top: BorderSide(color: Color(0xFF30343A))),
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  AppScope.of(context, listen: false).addToCart(
                    product,
                    quantity: quantity,
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$quantity adet ${product.name} sepete eklendi.')),
                  );
                },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: Text('${formatPrice(total)} · SEPETE EKLE'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/category_ui.dart';
import '../core/formatters.dart';
import '../models/cart_item.dart';
import '../state/app_scope.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepetim'),
        actions: [
          if (appState.cart.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text('Temizle'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: appState.cart.isEmpty
          ? _EmptyCart(onBack: () => Navigator.pop(context))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: appState.cart.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = appState.cart[index];
                      return _CartItemCard(item: item);
                    },
                  ),
                ),
                _CartSummary(total: appState.cartTotal),
              ],
            ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sepeti temizle'),
        content:
            const Text('Sepetteki tüm ürünler kaldırılacak. Devam edilsin mi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Temizle')),
        ],
      ),
    );

    if (approved == true && context.mounted) {
      AppScope.of(context, listen: false).clearCart();
    }
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context, listen: false);
    final category = CategoryUi.fromKey(item.product.category);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: category.color.withValues(alpha: 0.25),
              ),
              alignment: Alignment.center,
              child: Text(category.emoji, style: const TextStyle(fontSize: 38)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    formatPrice(item.subtotal),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _QuantityButton(
                        icon: item.quantity == 1
                            ? Icons.delete_outline
                            : Icons.remove,
                        onPressed: () => appState.decreaseQuantity(item),
                      ),
                      SizedBox(
                        width: 42,
                        child: Text(
                          '${item.quantity}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                      _QuantityButton(
                        icon: Icons.add,
                        onPressed: () => appState.increaseQuantity(item),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Ürünü kaldır',
              onPressed: () => appState.removeFromCart(item),
              icon: const Icon(Icons.close_rounded, color: Colors.white38),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton.filledTonal(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: const BoxDecoration(
          color: Color(0xFF171A1D),
          border: Border(top: BorderSide(color: Color(0xFF30343A))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Toplam',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(
                  formatPrice(total),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaymentScreen()),
                );
              },
              icon: const Icon(Icons.lock_outline_rounded),
              label: const Text('SİPARİŞİ ONAYLA'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF25292D),
              ),
              child: const Icon(Icons.shopping_bag_outlined,
                  size: 52, color: Colors.white30),
            ),
            const SizedBox(height: 20),
            const Text('Sepetin henüz boş',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text(
              'Menüden sevdiğin ürünleri seçerek siparişini oluşturmaya başlayabilirsin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, height: 1.5),
            ),
            const SizedBox(height: 22),
            ElevatedButton(onPressed: onBack, child: const Text('MENÜYE DÖN')),
          ],
        ),
      ),
    );
  }
}

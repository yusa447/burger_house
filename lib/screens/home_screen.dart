import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/category_ui.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/product_card.dart';
import 'admin/admin_login_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openCart(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  void _addToCart(BuildContext context, Product product) {
    AppScope.of(context, listen: false).addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} sepete eklendi.'),
        duration: const Duration(milliseconds: 1100),
        action: SnackBarAction(
          label: 'SEPET',
          onPressed: () => _openCart(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);

    return DefaultTabController(
      length: CategoryUi.all.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 18,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🍔', style: TextStyle(fontSize: 27)),
              SizedBox(width: 9),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BURGER HOUSE',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7),
                  ),
                  Text(
                    'Lezzet bir dokunuş uzağında',
                    style: TextStyle(fontSize: 10, color: Colors.white54),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Menü',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'orders') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const OrderHistoryScreen()),
                  );
                } else if (value == 'admin') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                  );
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'orders',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.receipt_long_outlined),
                    title: Text('Sipariş Geçmişi'),
                  ),
                ),
                PopupMenuItem(
                  value: 'admin',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.admin_panel_settings_outlined),
                    title: Text('Admin Paneli'),
                  ),
                ),
              ],
            ),
            CartIconButton(
              count: appState.cartCount,
              onPressed: () => _openCart(context),
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            indicatorColor: AppTheme.primary,
            indicatorWeight: 3,
            labelColor: AppTheme.primary,
            unselectedLabelColor: Colors.white54,
            dividerColor: Colors.transparent,
            tabs: [
              for (final category in CategoryUi.all)
                Tab(icon: Icon(category.icon), text: category.title),
            ],
          ),
        ),
        body: Column(
          children: [
            const _CampaignBanner(),
            Expanded(
              child: TabBarView(
                children: [
                  for (final category in CategoryUi.all)
                    _ProductList(
                      categoryKey: category.keyName,
                      onProductTap: (product) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        );
                      },
                      onProductAdd: (product) => _addToCart(context, product),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampaignBanner extends StatelessWidget {
  const _CampaignBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 122,
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(
          colors: [Color(0xFFB92B27), Color(0xFFE94F37), Color(0xFFFFB000)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.secondary.withValues(alpha: 0.23),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'BUGÜN NE YESEN?',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white),
                ),
                SizedBox(height: 6),
                Text(
                  'Favorini seç, sepete ekle ve siparişini saniyeler içinde tamamla.',
                  style: TextStyle(
                      fontSize: 12.5, color: Colors.white, height: 1.35),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Text('🍔', style: TextStyle(fontSize: 62)),
        ],
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({
    required this.categoryKey,
    required this.onProductTap,
    required this.onProductAdd,
  });

  final String categoryKey;
  final ValueChanged<Product> onProductTap;
  final ValueChanged<Product> onProductAdd;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final products = appState.productsByCategory(categoryKey);

    if (appState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.no_food_outlined, size: 58, color: Colors.white30),
            SizedBox(height: 12),
            Text('Bu kategoride aktif ürün bulunmuyor.'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: appState.refreshProducts,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 7, 16, 28),
        itemCount: products.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () => onProductTap(product),
            onAdd: () => onProductAdd(product),
          );
        },
      ),
    );
  }
}

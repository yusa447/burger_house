import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../database/database_helper.dart';
import '../../models/order_summary.dart';
import '../../widgets/order_detail_sheet.dart';
import '../../widgets/order_status_badge.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  Map<String, num> _stats = const {};
  List<OrderSummary> _recentOrders = const [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        DatabaseHelper.instance.getDashboardStats(),
        DatabaseHelper.instance.getOrders(),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, num>;
        _recentOrders = (results[1] as List<OrderSummary>).take(5).toList();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    await _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Çıkış Yap',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB92B27), Color(0xFFE94F37)],
                      ),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Hoş Geldin, Admin', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                              SizedBox(height: 6),
                              Text('Burger House yönetim ekranı', style: TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        Text('👨‍🍳', style: TextStyle(fontSize: 55)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _StatCard(
                        icon: Icons.restaurant_menu_rounded,
                        label: 'Aktif Ürün',
                        value: '${_stats['productCount'] ?? 0}',
                        color: AppTheme.primary,
                      ),
                      _StatCard(
                        icon: Icons.receipt_long_rounded,
                        label: 'Toplam Sipariş',
                        value: '${_stats['orderCount'] ?? 0}',
                        color: const Color(0xFF30A7D7),
                      ),
                      _StatCard(
                        icon: Icons.timelapse_rounded,
                        label: 'Aktif Sipariş',
                        value: '${_stats['activeOrderCount'] ?? 0}',
                        color: const Color(0xFF9D6CDF),
                      ),
                      _StatCard(
                        icon: Icons.payments_rounded,
                        label: 'Ciro',
                        value: formatPrice(_stats['revenue'] ?? 0),
                        color: AppTheme.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Yönetim İşlemleri', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 11),
                  _ManagementTile(
                    icon: Icons.inventory_2_outlined,
                    title: 'Ürün Yönetimi',
                    subtitle: 'Ürün ekle, düzenle veya aktif-pasif yap',
                    onTap: () => _openPage(const AdminProductsScreen()),
                  ),
                  const SizedBox(height: 10),
                  _ManagementTile(
                    icon: Icons.room_service_outlined,
                    title: 'Sipariş Yönetimi',
                    subtitle: 'Siparişleri görüntüle ve durumlarını güncelle',
                    onTap: () => _openPage(const AdminOrdersScreen()),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Son Siparişler', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                      ),
                      TextButton(
                        onPressed: () => _openPage(const AdminOrdersScreen()),
                        child: const Text('Tümünü Gör'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_recentOrders.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('Henüz sipariş bulunmuyor.')),
                      ),
                    )
                  else
                    for (final order in _recentOrders)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            onTap: () => showOrderDetailSheet(context, order),
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                              foregroundColor: Theme.of(context).colorScheme.primary,
                              child: Text('#${order.id}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                            ),
                            title: Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text(formatDateTime(order.createdAt)),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(formatPrice(order.total), style: const TextStyle(fontWeight: FontWeight.w900)),
                                const SizedBox(height: 3),
                                OrderStatusBadge(status: order.status),
                              ],
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: color.withValues(alpha: 0.15),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  Text(label, maxLines: 1, style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementTile extends StatelessWidget {
  const _ManagementTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
        onTap: onTap,
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

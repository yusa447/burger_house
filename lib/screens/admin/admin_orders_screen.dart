import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../database/database_helper.dart';
import '../../models/order_summary.dart';
import '../../widgets/order_detail_sheet.dart';
import '../../widgets/order_status_badge.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  static const List<String> statuses = [
    'Alındı',
    'Hazırlanıyor',
    'Yola Çıktı',
    'Teslim Edildi',
    'İptal Edildi',
  ];

  late Future<List<OrderSummary>> _ordersFuture;
  String _filter = 'Tümü';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _ordersFuture = DatabaseHelper.instance.getOrders();
  }

  Future<void> _refresh() async {
    setState(_reload);
    await _ordersFuture;
  }

  Future<void> _updateStatus(OrderSummary order, String status) async {
    await DatabaseHelper.instance.updateOrderStatus(order.id, status);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'Sipariş #${order.id} durumu "$status" olarak güncellendi.')),
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sipariş Yönetimi')),
      body: Column(
        children: [
          SizedBox(
            height: 57,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              children: [
                for (final value in ['Tümü', ...statuses])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(value),
                      selected: _filter == value,
                      onSelected: (_) => setState(() => _filter = value),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<OrderSummary>>(
              future: _ordersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Siparişler yüklenemedi: ${snapshot.error}'));
                }

                final allOrders = snapshot.data ?? [];
                final orders = _filter == 'Tümü'
                    ? allOrders
                    : allOrders
                        .where((order) => order.status == _filter)
                        .toList();

                if (orders.isEmpty) {
                  return const Center(
                      child: Text('Bu durumda sipariş bulunmuyor.'));
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 7, 16, 25),
                    itemCount: orders.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 11),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Sipariş #${order.id}',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                  OrderStatusBadge(status: order.status),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(formatDateTime(order.createdAt),
                                  style:
                                      const TextStyle(color: Colors.white54)),
                              const Divider(height: 24),
                              _OrderInfo(
                                  icon: Icons.person_outline,
                                  text: order.customerName),
                              _OrderInfo(
                                  icon: Icons.phone_outlined,
                                  text: order.phone),
                              _OrderInfo(
                                  icon: Icons.delivery_dining_outlined,
                                  text: order.deliveryType),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatPrice(order.total),
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        fontSize: 21,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        showOrderDetailSheet(context, order),
                                    icon: const Icon(Icons.visibility_outlined,
                                        size: 18),
                                    label: const Text('Detay'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              DropdownButtonFormField<String>(
                                initialValue: order.status,
                                decoration: const InputDecoration(
                                  labelText: 'Sipariş Durumunu Güncelle',
                                  prefixIcon: Icon(Icons.sync_rounded),
                                ),
                                items: [
                                  for (final status in statuses)
                                    DropdownMenuItem(
                                        value: status, child: Text(status)),
                                ],
                                onChanged: (value) {
                                  if (value != null && value != order.status) {
                                    _updateStatus(order, value);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderInfo extends StatelessWidget {
  const _OrderInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.white54),
          const SizedBox(width: 9),
          Expanded(
              child: Text(text, style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }
}

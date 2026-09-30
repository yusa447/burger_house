import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../database/database_helper.dart';
import '../models/order_summary.dart';
import 'order_status_badge.dart';

Future<void> showOrderDetailSheet(
  BuildContext context,
  OrderSummary order,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _OrderDetailContent(order: order),
  );
}

class _OrderDetailContent extends StatelessWidget {
  const _OrderDetailContent({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FutureBuilder<List<OrderLine>>(
          future: DatabaseHelper.instance.getOrderLines(order.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 260,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return SizedBox(
                height: 240,
                child: Center(child: Text('Sipariş detayı yüklenemedi: ${snapshot.error}')),
              );
            }

            final lines = snapshot.data ?? [];
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Sipariş #${order.id}',
                          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
                        ),
                      ),
                      OrderStatusBadge(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(formatDateTime(order.createdAt), style: const TextStyle(color: Colors.white54)),
                  const SizedBox(height: 20),
                  _InfoRow(icon: Icons.person_outline, label: order.customerName),
                  _InfoRow(icon: Icons.phone_outlined, label: order.phone),
                  _InfoRow(icon: Icons.delivery_dining_outlined, label: order.deliveryType),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: order.address.isEmpty ? 'Şubeden teslim' : order.address,
                  ),
                  _InfoRow(icon: Icons.payments_outlined, label: order.paymentMethod),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  const Text('Ürünler', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
                            ),
                            alignment: Alignment.center,
                            child: Text('${line.quantity}x', style: const TextStyle(fontWeight: FontWeight.w900)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(line.productName)),
                          Text(formatPrice(line.subtotal), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Sipariş Toplamı', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      Text(
                        formatPrice(order.total),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.white54),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }
}

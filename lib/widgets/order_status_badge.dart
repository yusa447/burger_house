import 'package:flutter/material.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final String status;

  Color _statusColor() {
    switch (status) {
      case 'Alındı':
        return const Color(0xFF30A7D7);
      case 'Hazırlanıyor':
        return const Color(0xFFFFB000);
      case 'Yola Çıktı':
        return const Color(0xFF9D6CDF);
      case 'Teslim Edildi':
        return const Color(0xFF39B980);
      case 'İptal Edildi':
        return const Color(0xFFE94F37);
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }
}

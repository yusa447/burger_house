import 'package:flutter/material.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF39B980).withValues(alpha: 0.15),
                      border: Border.all(color: const Color(0xFF39B980), width: 2),
                    ),
                    child: const Icon(Icons.check_rounded, size: 82, color: Color(0xFF39B980)),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Siparişin Alındı!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sipariş Numaran: #$orderId',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sipariş bilgileriniz SQLite veritabanına başarıyla kaydedildi. Hazırlık durumu admin panelinden güncellenebilir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, height: 1.55),
                  ),
                  const SizedBox(height: 30),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(17),
                      child: Row(
                        children: [
                          Icon(Icons.timer_outlined, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 13),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tahmini hazırlanma süresi', style: TextStyle(color: Colors.white54)),
                                SizedBox(height: 3),
                                Text('20 - 30 dakika', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('ANA SAYFAYA DÖN'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

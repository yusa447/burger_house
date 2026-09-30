import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/formatters.dart';
import '../state/app_scope.dart';
import 'order_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  String _deliveryType = 'Adrese Teslim';
  String _paymentMethod = 'Kapıda Kart';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final appState = AppScope.of(context, listen: false);
    if (appState.cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sepet boş olduğu için sipariş oluşturulamadı.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final orderId = await appState.placeOrder(
        customerName: _nameController.text,
        phone: _phoneController.text,
        address: _deliveryType == 'Adrese Teslim'
            ? _addressController.text
            : 'Burger House şubesinden teslim',
        deliveryType: _deliveryType,
        paymentMethod: _paymentMethod,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(orderId: orderId),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sipariş kaydedilemedi: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Teslimat ve Ödeme')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _SectionTitle(number: '1', title: 'İletişim Bilgileri'),
            const SizedBox(height: 13),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Ad Soyad',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().length < 3) {
                  return 'Ad soyad en az 3 karakter olmalıdır.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
              decoration: const InputDecoration(
                labelText: 'Telefon',
                hintText: '05XXXXXXXXX',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.length != 11 || !text.startsWith('0')) {
                  return 'Telefon numarasını 11 haneli giriniz.';
                }
                return null;
              },
            ),
            const SizedBox(height: 25),
            _SectionTitle(number: '2', title: 'Teslimat Şekli'),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Adrese Teslim',
                  icon: Icon(Icons.delivery_dining_outlined),
                  label: Text('Adrese Teslim'),
                ),
                ButtonSegment(
                  value: 'Gel-Al',
                  icon: Icon(Icons.storefront_outlined),
                  label: Text('Gel-Al'),
                ),
              ],
              selected: {_deliveryType},
              onSelectionChanged: (selection) {
                setState(() => _deliveryType = selection.first);
              },
            ),
            const SizedBox(height: 12),
            if (_deliveryType == 'Adrese Teslim')
              TextFormField(
                controller: _addressController,
                minLines: 2,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'Teslimat Adresi',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (_deliveryType == 'Adrese Teslim' && (value == null || value.trim().length < 10)) {
                    return 'Teslimat adresini daha ayrıntılı giriniz.';
                  }
                  return null;
                },
              )
            else
              const Card(
                child: ListTile(
                  leading: Icon(Icons.storefront_rounded),
                  title: Text('Burger House Merkez Şube'),
                  subtitle: Text('Siparişiniz hazır olduğunda şubeden teslim alabilirsiniz.'),
                ),
              ),
            const SizedBox(height: 25),
            _SectionTitle(number: '3', title: 'Ödeme Yöntemi'),
            const SizedBox(height: 8),
            ...[
              ('Kapıda Kart', Icons.credit_card_rounded),
              ('Kapıda Nakit', Icons.payments_outlined),
              ('Online Kart', Icons.lock_outline_rounded),
            ].map(
              (method) => RadioListTile<String>(
                value: method.$1,
                groupValue: _paymentMethod,
                onChanged: (value) => setState(() => _paymentMethod = value!),
                title: Text(method.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                secondary: Icon(method.$2),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            if (_paymentMethod == 'Online Kart') ...[
              const SizedBox(height: 5),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _cardHolderController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Kart Üzerindeki İsim'),
                        validator: (value) {
                          if (_paymentMethod == 'Online Kart' && (value == null || value.trim().length < 3)) {
                            return 'Kart sahibinin adını giriniz.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _cardNumberController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
                        decoration: const InputDecoration(
                          labelText: 'Kart Numarası',
                          hintText: '16 hane',
                        ),
                        validator: (value) {
                          if (_paymentMethod == 'Online Kart' && (value?.length ?? 0) != 16) {
                            return 'Kart numarası 16 haneli olmalıdır.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _expiryController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                              decoration: const InputDecoration(labelText: 'SKT', hintText: 'AAYY'),
                              validator: (value) {
                                if (_paymentMethod == 'Online Kart' && (value?.length ?? 0) != 4) {
                                  return 'AAYY giriniz.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _cvvController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                              decoration: const InputDecoration(labelText: 'CVV'),
                              validator: (value) {
                                if (_paymentMethod == 'Online Kart' && (value?.length ?? 0) != 3) {
                                  return 'CVV 3 haneli olmalıdır.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Demo uygulamasında kart bilgileri SQLite veritabanına kaydedilmez.',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 25),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _SummaryRow(label: 'Ürün adedi', value: '${appState.cartCount}'),
                    const SizedBox(height: 11),
                    _SummaryRow(
                      label: 'Ödenecek Toplam',
                      value: formatPrice(appState.cartTotal),
                      emphasized: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submitOrder,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : const Icon(Icons.check_circle_outline_rounded),
              label: Text(_isSubmitting ? 'SİPARİŞ KAYDEDİLİYOR...' : 'ÖDEMEYİ TAMAMLA'),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.black,
          child: Text(number, style: const TextStyle(fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: emphasized ? 17 : 14, fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500)),
        Text(
          value,
          style: TextStyle(
            color: emphasized ? Theme.of(context).colorScheme.primary : Colors.white,
            fontSize: emphasized ? 22 : 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

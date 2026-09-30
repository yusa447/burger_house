class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.deliveryType,
    required this.paymentMethod,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final String customerName;
  final String phone;
  final String address;
  final String deliveryType;
  final String paymentMethod;
  final double total;
  final String status;
  final DateTime createdAt;

  factory OrderSummary.fromMap(Map<String, Object?> map) {
    return OrderSummary(
      id: map['id'] as int,
      customerName: map['customer_name'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      deliveryType: map['delivery_type'] as String,
      paymentMethod: map['payment_method'] as String,
      total: (map['total'] as num).toDouble(),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class OrderLine {
  const OrderLine({
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  factory OrderLine.fromMap(Map<String, Object?> map) {
    return OrderLine(
      productName: map['product_name'] as String,
      unitPrice: (map['unit_price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }
}

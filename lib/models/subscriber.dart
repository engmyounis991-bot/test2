import 'dart:convert';

class Subscriber {
  int? id;
  String name;
  String phone;
  String category;
  double unitPrice; // السعر (للوحدة في perUnit، أو المبلغ في flat)
  double quantity; // الكمية (عدد الوحدات؛ = 1 في flat)
  double amountReceived;
  double previousDebt;
  String expiryDate; // yyyy-MM-dd
  String notes;
  Map<String, String> customValues; // قيم الحقول المخصّصة (id -> value)

  Subscriber({
    this.id,
    required this.name,
    this.phone = '',
    this.category = '',
    this.unitPrice = 0,
    this.quantity = 1,
    this.amountReceived = 0,
    this.previousDebt = 0,
    this.expiryDate = '',
    this.notes = '',
    Map<String, String>? customValues,
  }) : customValues = customValues ?? {};

  double get amount => unitPrice * quantity;
  double get remaining => amount - amountReceived;
  double get totalDebt => previousDebt + (remaining > 0 ? remaining : 0);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'category': category,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'amountReceived': amountReceived,
        'previousDebt': previousDebt,
        'expiryDate': expiryDate,
        'notes': notes,
        'customValues': jsonEncode(customValues),
      };

  factory Subscriber.fromMap(Map<String, dynamic> m) {
    Map<String, String> cv = {};
    final raw = m['customValues'];
    if (raw is String && raw.isNotEmpty) {
      try {
        cv = Map<String, String>.from(
            (jsonDecode(raw) as Map).map((k, v) => MapEntry('$k', '$v')));
      } catch (_) {}
    }
    return Subscriber(
      id: m['id'] as int?,
      name: m['name'] ?? '',
      phone: m['phone'] ?? '',
      category: m['category'] ?? '',
      unitPrice: (m['unitPrice'] ?? 0).toDouble(),
      quantity: (m['quantity'] ?? 1).toDouble(),
      amountReceived: (m['amountReceived'] ?? 0).toDouble(),
      previousDebt: (m['previousDebt'] ?? 0).toDouble(),
      expiryDate: m['expiryDate'] ?? '',
      notes: m['notes'] ?? '',
      customValues: cv,
    );
  }
}

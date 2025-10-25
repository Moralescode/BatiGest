class Payment {
  final String id;
  final String tenantId;
  final String propertyId;
  final double amount;
  final DateTime paymentDate;
  final String paymentMethod;
  final String status; // paid, pending, overdue
  final String? transactionId;
  final String? mobileOperator;
  final String? mobileNumber;
  final String? receiptUrl;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    required this.status,
    this.transactionId,
    this.mobileOperator,
    this.mobileNumber,
    this.receiptUrl,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      tenantId: json['tenant_id'],
      propertyId: json['property_id'],
      amount: json['amount'].toDouble(),
      paymentDate: DateTime.parse(json['payment_date']),
      paymentMethod: json['payment_method'],
      status: json['status'],
      transactionId: json['transaction_id'],
      mobileOperator: json['mobile_operator'],
      mobileNumber: json['mobile_number'],
      receiptUrl: json['receipt_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'amount': amount,
      'payment_date': paymentDate.toIso8601String(),
      'payment_method': paymentMethod,
      'status': status,
      'transaction_id': transactionId,
      'mobile_operator': mobileOperator,
      'mobile_number': mobileNumber,
      'receipt_url': receiptUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
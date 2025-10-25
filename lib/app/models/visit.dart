
class Visit {
  final String? id;
  final String propertyId;
  final String tenantId;
  final DateTime visitDate;
  final String status; // pending, confirmed, cancelled, completed
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Visit({
    this.id,
    required this.propertyId,
    required this.tenantId,
    required this.visitDate,
    this.status = 'pending',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'tenant_id': tenantId,
      'visit_date': visitDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'],
      propertyId: json['property_id'] ?? json['propertyId'],
      tenantId: json['tenant_id'] ?? json['tenantId'],
      visitDate: DateTime.parse(json['visit_date'] ?? json['visitDate']),
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt']),
      updatedAt: DateTime.parse(json['updated_at'] ?? json['updatedAt']),
    );
  }
}
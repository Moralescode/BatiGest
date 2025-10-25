class Contract {
  final String id;
  final String tenantId;
  final String propertyId;
  final DateTime startDate;
  final DateTime endDate;

  Contract({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.startDate,
    required this.endDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'start_date': startDate.toUtc().toIso8601String(),
      'end_date': endDate.toUtc().toIso8601String(),
    };
  }
}
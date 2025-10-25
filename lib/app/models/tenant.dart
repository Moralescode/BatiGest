class Tenant {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String propertyId;
  final String ownerId;
  final DateTime leaseStartDate;
  final DateTime leaseEndDate;
  final double monthlyRent;
  final DateTime createdAt;

  Tenant({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.propertyId,
    required this.ownerId,
    required this.leaseStartDate,
    required this.leaseEndDate,
    required this.monthlyRent,
    required this.createdAt,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      propertyId: json['property_id'],
      ownerId: json['owner_id'],
      leaseStartDate: DateTime.parse(json['lease_start_date']),
      leaseEndDate: DateTime.parse(json['lease_end_date']),
      monthlyRent: json['monthly_rent'].toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'property_id': propertyId,
      'owner_id': ownerId,
      'lease_start_date': leaseStartDate.toIso8601String(),
      'lease_end_date': leaseEndDate.toIso8601String(),
      'monthly_rent': monthlyRent,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Vérifie si le contrat est actif
  bool get isContractActive {
    final now = DateTime.now();
    return leaseStartDate.isBefore(now) && leaseEndDate.isAfter(now);
  }

  /// Vérifie si le contrat est expiré
  bool get isContractExpired {
    return leaseEndDate.isBefore(DateTime.now());
  }

  /// Calcule le nombre de jours restants avant l'expiration du contrat
  int get daysUntilExpiration {
    return leaseEndDate.difference(DateTime.now()).inDays;
  }

  /// Calcule le pourcentage de progression du contrat
  double get contractProgress {
    final totalDuration = leaseEndDate.difference(leaseStartDate).inDays;
    final elapsedDuration = DateTime.now().difference(leaseStartDate).inDays;
    
    if (totalDuration <= 0) return 1.0;
    if (elapsedDuration <= 0) return 0.0;
    
    return (elapsedDuration / totalDuration).clamp(0.0, 1.0).toDouble();
  }
}
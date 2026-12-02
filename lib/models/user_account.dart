/// Local-first farmer account & land profile persisted in SQLite and synced when online.
class UserAccount {
  final String id;
  final String fullName;
  final String identifier; // Phone number or email
  final String village;
  final double farmAreaAcres;
  final String soilType;
  final String irrigationType;
  final String caneVariety;
  final String plantingType;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus; // 'pending' | 'synced'
  final DateTime? syncedAt;

  const UserAccount({
    required this.id,
    required this.fullName,
    required this.identifier,
    this.village = '',
    this.farmAreaAcres = 1.0,
    this.soilType = '',
    this.irrigationType = '',
    this.caneVariety = 'Co 86032',
    this.plantingType = '',
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.syncedAt,
  });

  bool get isSynced => syncStatus == 'synced';
  int get farmAreaGuntha => (farmAreaAcres * 40).round();

  UserAccount copyWith({
    String? id,
    String? fullName,
    String? identifier,
    String? village,
    double? farmAreaAcres,
    String? soilType,
    String? irrigationType,
    String? caneVariety,
    String? plantingType,
    String? passwordHash,
    String? salt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    DateTime? syncedAt,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      identifier: identifier ?? this.identifier,
      village: village ?? this.village,
      farmAreaAcres: farmAreaAcres ?? this.farmAreaAcres,
      soilType: soilType ?? this.soilType,
      irrigationType: irrigationType ?? this.irrigationType,
      caneVariety: caneVariety ?? this.caneVariety,
      plantingType: plantingType ?? this.plantingType,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      identifier: json['identifier'] as String? ?? '',
      village: json['village'] as String? ?? '',
      farmAreaAcres: (json['farm_area_acres'] as num?)?.toDouble() ?? 1.0,
      soilType: json['soil_type'] as String? ?? '',
      irrigationType: json['irrigation_type'] as String? ?? '',
      caneVariety: json['cane_variety'] as String? ?? 'Co 86032',
      plantingType: json['planting_type'] as String? ?? '',
      passwordHash: json['password_hash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      syncStatus: json['sync_status'] as String? ?? 'pending',
      syncedAt: json['synced_at'] != null
          ? DateTime.tryParse(json['synced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'identifier': identifier,
      'village': village,
      'farm_area_acres': farmAreaAcres,
      'soil_type': soilType,
      'irrigation_type': irrigationType,
      'cane_variety': caneVariety,
      'planting_type': plantingType,
      'password_hash': passwordHash,
      'salt': salt,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus,
      if (syncedAt != null) 'synced_at': syncedAt!.toIso8601String(),
    };
  }

  /// Safe remote payload excluding local password hash & salt.
  Map<String, dynamic> toRemoteJson() {
    return {
      'id': id,
      'full_name': fullName,
      'identifier': identifier,
      'village': village,
      'farm_area_acres': farmAreaAcres,
      'farm_area_guntha': farmAreaGuntha,
      'soil_type': soilType,
      'irrigation_type': irrigationType,
      'cane_variety': caneVariety,
      'planting_type': plantingType,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

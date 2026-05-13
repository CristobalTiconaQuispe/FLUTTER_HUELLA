import 'auth_role.dart';

// Modelo de Usuario. Representa la estructura de datos de un usuario
// en el frontend. No depende de ninguna fuente de datos externa.
class UserModel {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final AuthRole role;
  final bool isActive;
  final String? avatarUrl;
  final DateTime createdAt;
  final String? phone;

  UserModel({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    this.isActive = true,
    this.avatarUrl,
    DateTime? createdAt,
    this.phone,
  }) : createdAt = createdAt ?? DateTime.now();

  // Copia del modelo con campos modificables (patrón inmutable)
  UserModel copyWith({
    String? id,
    String? username,
    String? fullName,
    String? email,
    AuthRole? role,
    bool? isActive,
    String? avatarUrl,
    DateTime? createdAt,
    String? phone,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      phone: phone ?? this.phone,
    );
  }

  // Serialización: convierte el modelo a Map para almacenamiento/localización
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'email': email,
      'role': role.name,
      'isActive': isActive,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'phone': phone,
    };
  }

  // Deserialización: crea un modelo desde un Map
  // Útil cuando en el futuro conectemos con una API real
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      role: AuthRole.fromString(json['role'] as String),
      isActive: json['isActive'] as bool? ?? true,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      phone: json['phone'] as String?,
    );
  }

  @override
  String toString() => 'UserModel($username, $role, active: $isActive)';
}

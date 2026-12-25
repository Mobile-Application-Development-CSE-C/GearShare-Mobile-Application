import 'user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String shopName;
  final String location;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.role = UserRole.buyer,
    this.shopName = '',
    this.location = 'Pollachi, Tamil Nadu',
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleStr = (json['role'] ?? 'buyer').toString().toLowerCase();
    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: roleStr == 'seller' ? UserRole.seller : UserRole.buyer,
      shopName: (json['shopName'] ?? '').toString(),
      location: (json['location'] ?? 'Pollachi, Tamil Nadu').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) '_id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.isBuyer ? 'buyer' : 'seller',
        'shopName': shopName,
        'location': location,
      };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? shopName,
    String? location,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      shopName: shopName ?? this.shopName,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

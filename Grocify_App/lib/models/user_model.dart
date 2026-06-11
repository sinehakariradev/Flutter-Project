// lib/models/user_model.dart
class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? address;

  UserModel({required this.id, required this.name, required this.email,
    this.phone, this.avatarUrl, this.address});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'], name: j['name'], email: j['email'],
    phone: j['phone'], avatarUrl: j['avatar_url'], address: j['address'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email,
    'phone': phone, 'avatar_url': avatarUrl, 'address': address,
  };
}

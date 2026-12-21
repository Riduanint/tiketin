// Model user hasil login
class UserModel {
  final int id;
  final String name;
  final String email;
  final String role; // 'customer' | 'officer'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: (json['id'] as num).toInt(),
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    role: json['role'] ?? 'customer',
  );

  bool get isCustomer => role == 'customer';
  bool get isOfficer => role == 'officer';
}

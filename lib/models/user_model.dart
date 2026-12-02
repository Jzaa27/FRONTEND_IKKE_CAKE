class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String role;
  final String? imageUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    required this.role,
    this.imageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'] ?? json['user_id'];

    final int parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? 0;

    return UserModel(
      id: parsedId,
      name: (json['name'] ?? json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      role: (json['role'] ?? 'user').toString(),

      // Membaca nama field dari backend
      imageUrl: (json['profile_image_url'] ?? json['image_url'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'profile_image_url': imageUrl,
    };
  }
}

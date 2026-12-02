
class StoreModel {
  final int id;
  final String storeName;
  final String? description;
  final String? address;
  final String? phone;
  final double? latitude;
  final double? longitude;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNumber;
  final String? qrisImageUrl;

  StoreModel({
    required this.id,
    required this.storeName,
    this.description,
    this.address,
    this.phone,
    this.latitude,
    this.longitude,
    this.bankName,
    this.bankAccountName,
    this.bankAccountNumber,
    this.qrisImageUrl,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: int.parse(json['id'].toString()),
      storeName: json['store_name'] ?? '',
      description: json['description']?.toString(),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      latitude: json['latitude'] == null
          ? null
          : double.tryParse(json['latitude'].toString()),
      longitude: json['longitude'] == null
          ? null
          : double.tryParse(json['longitude'].toString()),
      bankName: json['bank_name']?.toString(),
      bankAccountName: json['bank_account_name']?.toString(),
      bankAccountNumber: json['bank_account_number']?.toString(),
      qrisImageUrl: json['qris_image_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_name': storeName,
      'description': description,
      'address': address,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'bank_name': bankName,
      'bank_account_name': bankAccountName,
      'bank_account_number': bankAccountNumber,
      'qris_image_url': qrisImageUrl,
    };
  }
}

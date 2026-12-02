
class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      description: json['description'],
      isActive: json['is_active'] == 1 ||
          json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'is_active': isActive,
    };
  }
}

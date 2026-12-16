/// Age category filter options for sorting users.
enum AgeCategoryFilter {
  all,
  older,
  younger,
}

/// Data model representing a user in totalX.
class UserModel {
  final String id;
  final String name;
  final String phoneNumber;
  final int age;
  final String? imagePath;

  const UserModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.age,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phoneNumber': phoneNumber,
        'age': age,
        'imagePath': imagePath,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        phoneNumber: json['phoneNumber'] as String,
        age: json['age'] as int,
        imagePath: json['imagePath'] as String?,
      );
}

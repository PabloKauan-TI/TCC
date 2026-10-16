class UserModel {
  final int? id;
  final String name;
  final String email;
  final double taxa;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.taxa,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      taxa: double.tryParse(json['taxa']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'taxa': taxa,
    };
  }
}

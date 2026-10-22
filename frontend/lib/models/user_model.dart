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

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    double? taxa,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      taxa: taxa ?? this.taxa,
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get formattedTaxa => 'R\$ ${taxa.toStringAsFixed(2)}/kWh';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          taxa == other.taxa;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ email.hashCode ^ taxa.hashCode;

  @override
  String toString() => 'UserModel(id: $id, name: $name, email: $email, taxa: $taxa)';
}

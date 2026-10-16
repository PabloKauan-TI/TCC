class ApplianceModel {
  final int id;
  final String name;
  final double power;
  final double voltage;
  final String marca;
  final int? setorId;
  final String? setorName;

  const ApplianceModel({
    required this.id,
    required this.name,
    required this.power,
    required this.voltage,
    required this.marca,
    this.setorId,
    this.setorName,
  });

  factory ApplianceModel.fromJson(Map<String, dynamic> json) {
    final rawPower = json['power'];
    final rawVoltage = json['voltage'];
    final rawSetor = json['setor'];

    return ApplianceModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      power: rawPower is num ? rawPower.toDouble() : double.tryParse(rawPower?.toString() ?? '0') ?? 0.0,
      voltage: rawVoltage is num ? rawVoltage.toDouble() : double.tryParse(rawVoltage?.toString() ?? '0') ?? 0.0,
      marca: (json['marca'] ?? json['manufacturer'])?.toString() ?? '',
      setorId: json['setor_id'] is int
          ? json['setor_id'] as int
          : (rawSetor is Map ? rawSetor['id'] as int? : int.tryParse(json['setor_id']?.toString() ?? '')),
      setorName: rawSetor is Map ? rawSetor['name']?.toString() : json['setor_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'power': power,
      'voltage': voltage,
      'marca': marca,
      if (setorId != null) 'setor_id': setorId,
    };
  }
}

class TerminalModel {
  final int id;
  final String name;
  final String mac;
  final String ssid;
  final String? password;
  final int? aparelhoId;
  final int? setorId;
  final String? aparelhoName;
  final String? setorName;

  const TerminalModel({
    required this.id,
    required this.name,
    required this.mac,
    required this.ssid,
    this.password,
    this.aparelhoId,
    this.setorId,
    this.aparelhoName,
    this.setorName,
  });

  factory TerminalModel.fromJson(Map<String, dynamic> json) {
    final rawAparelho = json['aparelho'];
    final rawSetor = json['setor'];

    return TerminalModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      mac: json['mac']?.toString() ?? '',
      ssid: (json['ssid'] ?? json['wifi'])?.toString() ?? '',
      password: json['password']?.toString(),
      aparelhoId: json['aparelho_id'] is int
          ? json['aparelho_id'] as int
          : (rawAparelho is Map ? rawAparelho['id'] as int? : int.tryParse(json['aparelho_id']?.toString() ?? '')),
      setorId: json['setor_id'] is int
          ? json['setor_id'] as int
          : (rawSetor is Map ? rawSetor['id'] as int? : int.tryParse(json['setor_id']?.toString() ?? '')),
      aparelhoName: rawAparelho is Map ? rawAparelho['name']?.toString() : json['aparelho_name']?.toString(),
      setorName: rawSetor is Map ? rawSetor['name']?.toString() : json['setor_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mac': mac,
      'ssid': ssid,
      if (password != null) 'password': password,
      if (aparelhoId != null) 'aparelho_id': aparelhoId,
      if (setorId != null) 'setor_id': setorId,
    };
  }
}

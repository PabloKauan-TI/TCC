class TerminalReadingModel {
  final int id;
  final int terminalId;
  final int? aparelhoId;
  final DateTime data;
  final double power;
  final double voltage;
  final double current;
  final double energy;
  final double frequency;
  final double pf;

  const TerminalReadingModel({
    required this.id,
    required this.terminalId,
    this.aparelhoId,
    required this.data,
    required this.power,
    required this.voltage,
    required this.current,
    required this.energy,
    required this.frequency,
    required this.pf,
  });

  factory TerminalReadingModel.fromJson(Map<String, dynamic> json) {
    return TerminalReadingModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      terminalId: json['terminal_id'] is int
          ? json['terminal_id'] as int
          : int.tryParse(json['terminal_id']?.toString() ?? '0') ?? 0,
      aparelhoId: json['aparelho_id'] is int
          ? json['aparelho_id'] as int
          : int.tryParse(json['aparelho_id']?.toString() ?? ''),
      data: DateTime.tryParse(json['data']?.toString() ?? '') ?? DateTime.now(),
      power: double.tryParse(json['power']?.toString() ?? '0') ?? 0.0,
      voltage: double.tryParse(json['voltage']?.toString() ?? '0') ?? 0.0,
      current: double.tryParse(json['current']?.toString() ?? '0') ?? 0.0,
      energy: double.tryParse(json['energy']?.toString() ?? '0') ?? 0.0,
      frequency: double.tryParse(json['frequency']?.toString() ?? '0') ?? 0.0,
      pf: double.tryParse(json['pf']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'terminal_id': terminalId,
      if (aparelhoId != null) 'aparelho_id': aparelhoId,
      'data': data.toIso8601String(),
      'power': power,
      'voltage': voltage,
      'current': current,
      'energy': energy,
      'frequency': frequency,
      'pf': pf,
    };
  }

  @override
  String toString() {
    return 'TerminalReading(id: $id, power: ${power}W, voltage: ${voltage}V, current: ${current}A, energy: ${energy}kWh, time: $data)';
  }
}

class MonthlyExpense {
  final String mes;
  final double valor;

  const MonthlyExpense({required this.mes, required this.valor});

  factory MonthlyExpense.fromJson(Map<String, dynamic> json) {
    return MonthlyExpense(
      mes: json['mes']?.toString() ?? '',
      valor: double.tryParse(json['valor']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class SectorConsumption {
  final String setor;
  final double porcentagem;

  const SectorConsumption({required this.setor, required this.porcentagem});

  factory SectorConsumption.fromJson(Map<String, dynamic> json) {
    return SectorConsumption(
      setor: json['setor']?.toString() ?? '',
      porcentagem: double.tryParse(json['porcentagem']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class DeviceConsumption {
  final String aparelho;
  final double porcentagem;

  const DeviceConsumption({required this.aparelho, required this.porcentagem});

  factory DeviceConsumption.fromJson(Map<String, dynamic> json) {
    return DeviceConsumption(
      aparelho: json['aparelho']?.toString() ?? '',
      porcentagem: double.tryParse(json['porcentagem']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class EnergySummaryData {
  final double gastoMensal;
  final double consumoKwh;
  final int aparelhos;
  final int setores;

  const EnergySummaryData({
    required this.gastoMensal,
    required this.consumoKwh,
    required this.aparelhos,
    required this.setores,
  });
}

class MonthlyExpense {
  final String mes;
  final double valor;
  final double? consumoKwh;

  const MonthlyExpense({
    required this.mes,
    required this.valor,
    this.consumoKwh,
  });

  factory MonthlyExpense.fromJson(Map<String, dynamic> json) {
    return MonthlyExpense(
      mes: json['mes']?.toString() ?? '',
      valor: double.tryParse(json['valor']?.toString() ?? '0') ?? 0.0,
      consumoKwh: double.tryParse(
        json['consumo_kwh']?.toString() ?? json['consumoKwh']?.toString() ?? '',
      ),
    );
  }
}

class SectorConsumption {
  final String setor;
  final double porcentagem;
  final double? consumoKwh;
  final String? subtitulo;

  const SectorConsumption({
    required this.setor,
    required this.porcentagem,
    this.consumoKwh,
    this.subtitulo,
  });

  factory SectorConsumption.fromJson(Map<String, dynamic> json) {
    return SectorConsumption(
      setor: json['setor']?.toString() ?? '',
      porcentagem: double.tryParse(json['porcentagem']?.toString() ?? '0') ?? 0.0,
      consumoKwh: double.tryParse(
        json['consumo_kwh']?.toString() ?? json['consumoKwh']?.toString() ?? '',
      ) ?? (json['consumo'] is num ? (json['consumo'] as num).toDouble() : null),
      subtitulo: json['subtitulo']?.toString(),
    );
  }
}

class DeviceConsumption {
  final String aparelho;
  final double porcentagem;
  final double? consumoKwh;
  final String? subtitulo;

  const DeviceConsumption({
    required this.aparelho,
    required this.porcentagem,
    this.consumoKwh,
    this.subtitulo,
  });

  factory DeviceConsumption.fromJson(Map<String, dynamic> json) {
    return DeviceConsumption(
      aparelho: json['aparelho']?.toString() ?? '',
      porcentagem: double.tryParse(json['porcentagem']?.toString() ?? '0') ?? 0.0,
      consumoKwh: double.tryParse(
        json['consumo_kwh']?.toString() ?? json['consumoKwh']?.toString() ?? '',
      ) ?? (json['consumo'] is num ? (json['consumo'] as num).toDouble() : null),
      subtitulo: json['subtitulo']?.toString(),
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

class HourConsumption {
  final int hora;
  final double consumo;
  final double potenciaMedia;
  final int leituras;

  const HourConsumption({
    required this.hora,
    required this.consumo,
    required this.potenciaMedia,
    required this.leituras,
  });

  factory HourConsumption.fromJson(Map<String, dynamic> json) {
    return HourConsumption(
      hora: json['hora'] is int ? json['hora'] as int : int.tryParse(json['hora']?.toString() ?? '0') ?? 0,
      consumo: double.tryParse(json['consumo']?.toString() ?? '0') ?? 0.0,
      potenciaMedia: double.tryParse(json['potencia_media']?.toString() ?? '0') ?? 0.0,
      leituras: json['leituras'] is int ? json['leituras'] as int : int.tryParse(json['leituras']?.toString() ?? '0') ?? 0,
    );
  }
}

class DayConsumption {
  final String data;
  final double consumoTotal;
  final List<HourConsumption> horas;

  const DayConsumption({
    required this.data,
    required this.consumoTotal,
    required this.horas,
  });

  factory DayConsumption.fromJson(Map<String, dynamic> json) {
    final rawHoras = json['horas'] as List? ?? [];
    return DayConsumption(
      data: json['data']?.toString() ?? '',
      consumoTotal: double.tryParse(json['consumo_total']?.toString() ?? '0') ?? 0.0,
      horas: rawHoras.map((h) => HourConsumption.fromJson(h as Map<String, dynamic>)).toList(),
    );
  }
}

class ApplianceConsumption {
  final int aparelhoId;
  final String aparelhoNome;
  final double consumoTotal;
  final List<DayConsumption> dias;

  const ApplianceConsumption({
    required this.aparelhoId,
    required this.aparelhoNome,
    required this.consumoTotal,
    required this.dias,
  });

  factory ApplianceConsumption.fromJson(Map<String, dynamic> json) {
    final rawDias = json['dias'] as List? ?? [];
    return ApplianceConsumption(
      aparelhoId: json['aparelho_id'] is int
          ? json['aparelho_id'] as int
          : int.tryParse(json['aparelho_id']?.toString() ?? '0') ?? 0,
      aparelhoNome: json['aparelho']?.toString() ?? 'Aparelho',
      consumoTotal: double.tryParse(json['consumo_total']?.toString() ?? '0') ?? 0.0,
      dias: rawDias.map((d) => DayConsumption.fromJson(d as Map<String, dynamic>)).toList(),
    );
  }
}

class SectorConsumptionResponse {
  final int setorId;
  final String? dataInicial;
  final String? dataFinal;
  final List<ApplianceConsumption> aparelhos;

  const SectorConsumptionResponse({
    required this.setorId,
    this.dataInicial,
    this.dataFinal,
    required this.aparelhos,
  });

  double get consumoTotalSetor {
    return aparelhos.fold(0.0, (sum, a) => sum + a.consumoTotal);
  }

  factory SectorConsumptionResponse.fromJson(Map<String, dynamic> json) {
    final rawAparelhos = json['aparelhos'] as List? ?? [];
    return SectorConsumptionResponse(
      setorId: json['setor_id'] is int
          ? json['setor_id'] as int
          : int.tryParse(json['setor_id']?.toString() ?? '0') ?? 0,
      dataInicial: json['data_inicial']?.toString(),
      dataFinal: json['data_final']?.toString(),
      aparelhos: rawAparelhos
          .map((a) => ApplianceConsumption.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }
}

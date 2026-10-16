class PredictionPoint {
  final String timestamp;
  final double value;

  const PredictionPoint({
    required this.timestamp,
    required this.value,
  });

  factory PredictionPoint.fromJson(Map<String, dynamic> json) {
    return PredictionPoint(
      timestamp: json['timestamp']?.toString() ?? '',
      value: double.tryParse(json['value']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class PredictionResponse {
  final List<PredictionPoint> predictions;

  const PredictionResponse({required this.predictions});

  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['predictions'] as List? ?? [];
    return PredictionResponse(
      predictions: rawList
          .map((item) => PredictionPoint.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  double get totalPredictedValue {
    return predictions.fold(0.0, (sum, p) => sum + p.value);
  }
}

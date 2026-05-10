class NutritionData {
  final String fruitType;
  final String? ripeness;

  final double? energy;
  final double? water;
  final double? protein;
  final double? totalFat;
  final double? carbs;
  final double? fiber;
  final double? sugar;
  final double? calcium;
  final double? iron;

  NutritionData({
    required this.fruitType,
    this.ripeness,
    this.energy,
    this.water,
    this.protein,
    this.totalFat,
    this.carbs,
    this.fiber,
    this.sugar,
    this.calcium,
    this.iron,
  });

  factory NutritionData.fromJson(Map<String, dynamic> json) {
    return NutritionData(
      fruitType: json['fruit_type'] ?? '',
      ripeness: json['ripeness'],
      energy: (json['energy'] as num?)?.toDouble(),
      water: (json['water'] as num?)?.toDouble(),
      protein: (json['protein'] as num?)?.toDouble(),
      totalFat: (json['total_fat'] as num?)?.toDouble(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fiber: (json['fiber'] as num?)?.toDouble(),
      sugar: (json['sugar'] as num?)?.toDouble(),
      calcium: (json['calcium'] as num?)?.toDouble(),
      iron: (json['iron'] as num?)?.toDouble(),
    );
  }
}

class PredictionResponse {
  final bool success;
  final String fruitType;
  final String? dateType;
  final String? ripeness;
  final int? estimatedDaysToRipe;
  final Map<String, dynamic> confidence;
  final bool isUnknown;
  final bool weatherUsed;
  final String message;
  final NutritionData? nutrition;

  PredictionResponse({
    required this.success,
    required this.fruitType,
    this.dateType,
    this.ripeness,
    this.estimatedDaysToRipe,
    required this.confidence,
    required this.isUnknown,
    required this.weatherUsed,
    required this.message,
    this.nutrition,
  });

  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    return PredictionResponse(
      success: json['success'] ?? false,
      fruitType: json['fruit_type'] ?? 'unknown',
      dateType: json['date_type'],
      ripeness: json['ripeness'],
      estimatedDaysToRipe: json['estimated_days_to_ripe'] is int
          ? json['estimated_days_to_ripe']
          : int.tryParse('${json['estimated_days_to_ripe']}'),
      confidence: Map<String, dynamic>.from(json['confidence'] ?? {}),
      isUnknown: json['is_unknown'] ?? true,
      weatherUsed: json['weather_used'] ?? false,
      message: json['message'] ?? '',
      nutrition: json['nutrition'] != null
          ? NutritionData.fromJson(
              Map<String, dynamic>.from(json['nutrition']),
            )
          : null,
    );
  }

  double get detectionConfidence =>
      (confidence['detection'] as num?)?.toDouble() ?? 0.0;

  double get fruitTypeConfidence =>
      (confidence['fruit_type'] as num?)?.toDouble() ?? 0.0;

  double get dateTypeConfidence =>
      (confidence['date_type'] as num?)?.toDouble() ?? 0.0;

  double get ripenessConfidence =>
      (confidence['ripeness'] as num?)?.toDouble() ?? 0.0;
}
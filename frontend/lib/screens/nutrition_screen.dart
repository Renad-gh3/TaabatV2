import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:frontend/l10n/app_localizations.dart';
import '../moldels/prediction_response.dart';
import '../utils/fruit_translator.dart';

class NutritionScreen extends StatelessWidget {
  final PredictionResponse prediction;
  final Uint8List? imageBytes;

  const NutritionScreen({super.key, required this.prediction, this.imageBytes});

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final nutrition = prediction.nutrition;

    if (nutrition == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFA000),
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text(FruitTranslator.translate(prediction.fruitType, tr)),
        ),
        body: Center(child: Text(tr.noNutritionData(prediction.fruitType))),
      );
    }

    return NutritionDetailsPage(prediction: prediction, imageBytes: imageBytes);
  }
}

class NutritionDetailsPage extends StatelessWidget {
  final PredictionResponse prediction;
  final Uint8List? imageBytes;

  const NutritionDetailsPage({
    super.key,
    required this.prediction,
    this.imageBytes,
  });

  static const Color _primary = Color(0xFFFFA000);

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final nutrition = prediction.nutrition!;

    const dailyGoal = 2000.0;
    final kcalRatio = ((nutrition.energy ?? 0) / dailyGoal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            height: 190,
            decoration: const BoxDecoration(
              color: _primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      color: Colors.white,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            FruitTranslator.translate(prediction.fruitType, tr),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr.nutritionInformation,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tr.confidence(
                              (prediction.fruitTypeConfidence * 100)
                                  .toStringAsFixed(1),
                            ),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ======= CONTENT UNDER HEADER =======
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 170),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageBytes != null) ...[
                      Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          image: DecorationImage(
                            image: MemoryImage(imageBytes!),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 90,
                            height: 90,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 90,
                                  height: 90,
                                  child: CircularProgressIndicator(
                                    value: kcalRatio,
                                    strokeWidth: 8,
                                    backgroundColor: _primary.withOpacity(0.15),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          _primary,
                                        ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      (nutrition.energy ?? 0).toStringAsFixed(
                                        0,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      tr.kilocalorie,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr.calories,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  tr.energyDescription(
                                    FruitTranslator.translate(
                                      prediction.fruitType,
                                      tr,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  tr.dailyIntake(
                                    (kcalRatio * 100).toStringAsFixed(1),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ---- Macronutrients cards ----
                    Text(
                      tr.macronutrients,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _MacroCard(
                            label: tr.carbs,
                            value:
                                '${(nutrition.carbs ?? 0).toStringAsFixed(1)} g',
                            barValue: ((nutrition.carbs ?? 0) / 80).clamp(0, 1),
                            barColor: _primary,
                            subtitle: tr.carbsDescription,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MacroCard(
                            label: tr.protein,
                            value:
                                '${(nutrition.protein ?? 0).toStringAsFixed(1)} g',
                            barValue: ((nutrition.protein ?? 0) / 5).clamp(
                              0,
                              1,
                            ),
                            barColor: const Color(0xFF66BB6A),
                            subtitle: tr.proteinDescription,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MacroCard(
                            label: tr.totalFat,
                            value:
                                '${(nutrition.totalFat ?? 0).toStringAsFixed(2)} g',
                            barValue: ((nutrition.totalFat ?? 0) / 5).clamp(
                              0,
                              1,
                            ),
                            barColor: const Color(0xFF90A4AE),
                            subtitle: tr.fatDescription,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr.fiberSugar,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniStat(
                                  title: tr.fiber,
                                  value:
                                      '${(nutrition.fiber ?? 0).toStringAsFixed(1)} g',
                                  description: tr.fiberDescription,
                                  icon: Icons.grass_rounded,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MiniStat(
                                  title: tr.sugar,
                                  value:
                                      '${(nutrition.sugar ?? 0).toStringAsFixed(1)} g',
                                  description: tr.sugarDescription,
                                  icon: Icons.cake_rounded,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      tr.micronutrients,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _MicronutrientTile(
                            label: tr.water,
                            value:
                                '${(nutrition.water ?? 0).toStringAsFixed(1)} ${tr.gram}',
                            icon: Icons.water_drop_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MicronutrientTile(
                            label: tr.calcium,
                            value:
                                '${(nutrition.calcium ?? 0).toStringAsFixed(0)} ${tr.milligram}',
                            icon: Icons.health_and_safety_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _MicronutrientTile(
                            label: tr.iron,
                            value:
                                '${(nutrition.iron ?? 0).toStringAsFixed(2)} ${tr.milligram}',
                            icon: Icons.bloodtype_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(child: SizedBox.shrink()),
                      ],
                    ),

                    const SizedBox(height: 24),
                    Text(
                      tr.nutritionDisclaimer,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label;
  final String value;
  final double barValue;
  final Color barColor;
  final String subtitle;

  const _MacroCard({
    required this.label,
    required this.value,
    required this.barValue,
    required this.barColor,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: barValue.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: const Color(0xFFF0F0F0),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String value;
  final String description;
  final IconData icon;

  const _MiniStat({
    required this.title,
    required this.value,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: Color(0xFFFFA000),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MicronutrientTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MicronutrientTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7FB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF90A4AE)),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

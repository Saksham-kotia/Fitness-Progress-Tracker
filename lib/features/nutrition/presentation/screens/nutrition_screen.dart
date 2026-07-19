import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../viewmodels/nutrition_viewmodel.dart';
import '../widgets/meal_input_dialog.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailyNutritionSummaryProvider);
    final logsAsync = ref.watch(nutritionLogsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCalorieSummary(summaryAsync),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Today\'s Meals',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: AppColors.primary),
                  onPressed: () => _showAddMealDialog(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 12),
            logsAsync.when(
              data: (logs) => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(log.foodName),
                    subtitle: Text(log.mealType),
                    trailing: Text(
                      '${log.calories} kcal',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieSummary(AsyncValue<NutritionSummary> summaryAsync) {
    return AppCard(
      child: summaryAsync.when(
        data: (summary) => Column(
          children: [
            const Text('Calories Consumed', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(
              '${summary.calories}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroInfo('Protein', '${summary.protein.toInt()}g', AppColors.secondary),
                _buildMacroInfo('Carbs', '${summary.carbs.toInt()}g', AppColors.tertiary),
                _buildMacroInfo('Fats', '${summary.fats.toInt()}g', AppColors.error),
              ],
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => const Text('Error loading summary'),
      ),
    );
  }

  Widget _buildMacroInfo(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  void _showAddMealDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => const MealInputDialog(),
    );
  }
}

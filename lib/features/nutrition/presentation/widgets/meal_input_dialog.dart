import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/nutrition_viewmodel.dart';

class MealInputDialog extends ConsumerStatefulWidget {
  const MealInputDialog({super.key});

  @override
  ConsumerState<MealInputDialog> createState() => _MealInputDialogState();
}

class _MealInputDialogState extends ConsumerState<MealInputDialog> {
  final _nameController = TextEditingController();
  final _calController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();
  String _selectedMeal = 'Lunch';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Meal'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Food Name')),
            TextField(controller: _calController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Calories')),
            Row(
              children: [
                Expanded(child: TextField(controller: _proteinController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'P (g)'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _carbsController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'C (g)'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _fatsController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'F (g)'))),
              ],
            ),
            DropdownButtonFormField<String>(
              initialValue: _selectedMeal,
              items: const [
                DropdownMenuItem(value: 'Breakfast', child: Text('Breakfast')),
                DropdownMenuItem(value: 'Lunch', child: Text('Lunch')),
                DropdownMenuItem(value: 'Dinner', child: Text('Dinner')),
                DropdownMenuItem(value: 'Snack', child: Text('Snack')),
              ],
              onChanged: (val) => setState(() => _selectedMeal = val!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(
          onPressed: () {
            ref.read(nutritionNotifierProvider.notifier).addLog(
              _nameController.text,
              int.tryParse(_calController.text) ?? 0,
              double.tryParse(_proteinController.text) ?? 0,
              double.tryParse(_carbsController.text) ?? 0,
              double.tryParse(_fatsController.text) ?? 0,
              _selectedMeal,
            );
            Navigator.pop(context);
          },
          child: const Text('SAVE'),
        ),
      ],
    );
  }
}

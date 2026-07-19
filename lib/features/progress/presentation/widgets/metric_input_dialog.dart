import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/metrics_viewmodel.dart';

class MetricInputDialog extends ConsumerStatefulWidget {
  const MetricInputDialog({super.key});

  @override
  ConsumerState<MetricInputDialog> createState() => _MetricInputDialogState();
}

class _MetricInputDialogState extends ConsumerState<MetricInputDialog> {
  final _controller = TextEditingController();
  String _selectedType = 'weight';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Measurement'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedType,
            items: const [
              DropdownMenuItem(value: 'weight', child: Text('Weight (kg)')),
              DropdownMenuItem(value: 'body_fat', child: Text('Body Fat (%)')),
            ],
            onChanged: (val) => setState(() => _selectedType = val!),
          ),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Value'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(
          onPressed: () {
            final val = double.tryParse(_controller.text);
            if (val != null) {
              ref.read(metricsNotifierProvider.notifier).addMeasurement(_selectedType, val);
              Navigator.pop(context);
            }
          },
          child: const Text('SAVE'),
        ),
      ],
    );
  }
}

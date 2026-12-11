import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CostConfigDialog extends StatefulWidget {
  final double currentCost;
  final Function(double newCost) onSave;

  const CostConfigDialog({
    super.key,
    required this.currentCost,
    required this.onSave,
  });

  @override
  State<CostConfigDialog> createState() => _CostConfigDialogState();
}

class _CostConfigDialogState extends State<CostConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _costController;

  @override
  void initState() {
    super.initState();
    _costController =
        TextEditingController(text: widget.currentCost.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _costController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newCost = double.parse(_costController.text.trim());
      widget.onSave(newCost);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      title: const Row(
        children: [
          Icon(Icons.currency_rupee, color: AppTheme.twitterBlue),
          SizedBox(width: 8),
          Text('Electricity Tariff Rate', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set your electricity cost per kWh unit to accurately estimate your monthly bill.',
              style: TextStyle(fontSize: 13, color: mutedTextColor),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              decoration: const InputDecoration(
                labelText: 'Cost Per Unit (₹)',
                prefixText: '₹ ',
                suffixText: '/ kWh',
              ),
              autofocus: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter cost';
                }
                final val = double.tryParse(value);
                if (val == null || val < 0) {
                  return 'Enter valid positive cost';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: mutedTextColor,
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.twitterBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            elevation: 0,
          ),
          child: const Text('Save Rate', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

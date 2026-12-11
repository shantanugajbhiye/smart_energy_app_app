import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tariff.dart';
import '../theme/app_theme.dart';

class TariffConfigDialog extends StatefulWidget {
  final Tariff currentTariff;
  final Function(Tariff newTariff) onSave;

  const TariffConfigDialog({
    super.key,
    required this.currentTariff,
    required this.onSave,
  });

  @override
  State<TariffConfigDialog> createState() => _TariffConfigDialogState();
}

class _TariffConfigDialogState extends State<TariffConfigDialog> {
  late TariffMode _mode;
  late TextEditingController _flatRateController;
  late TextEditingController _slab1Controller;
  late TextEditingController _slab2Controller;
  late TextEditingController _slab3Controller;

  @override
  void initState() {
    super.initState();
    _mode = widget.currentTariff.mode;
    _flatRateController = TextEditingController(
        text: widget.currentTariff.flatRate.toStringAsFixed(2));

    final slabs = widget.currentTariff.slabs;
    _slab1Controller = TextEditingController(
        text: slabs.isNotEmpty ? slabs[0].ratePerUnit.toStringAsFixed(2) : '5.0');
    _slab2Controller = TextEditingController(
        text: slabs.length > 1 ? slabs[1].ratePerUnit.toStringAsFixed(2) : '7.0');
    _slab3Controller = TextEditingController(
        text: slabs.length > 2 ? slabs[2].ratePerUnit.toStringAsFixed(2) : '9.0');
  }

  @override
  void dispose() {
    _flatRateController.dispose();
    _slab1Controller.dispose();
    _slab2Controller.dispose();
    _slab3Controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_mode == TariffMode.flat) {
      final flat = double.tryParse(_flatRateController.text.trim()) ?? 8.0;
      widget.onSave(Tariff(mode: TariffMode.flat, flatRate: flat));
    } else {
      final s1 = double.tryParse(_slab1Controller.text.trim()) ?? 5.0;
      final s2 = double.tryParse(_slab2Controller.text.trim()) ?? 7.0;
      final s3 = double.tryParse(_slab3Controller.text.trim()) ?? 9.0;

      final slabs = [
        TariffSlab(maxUnits: 100, ratePerUnit: s1),
        TariffSlab(maxUnits: 300, ratePerUnit: s2),
        TariffSlab(maxUnits: double.infinity, ratePerUnit: s3),
      ];

      widget.onSave(Tariff(mode: TariffMode.slab, slabs: slabs));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor =
        isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      title: const Row(
        children: [
          Icon(Icons.request_quote, color: AppTheme.twitterBlue),
          SizedBox(width: 8),
          Text('Electricity Tariff Rate',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose how your electricity utility charges your bill:',
              style: TextStyle(fontSize: 13, color: mutedTextColor),
            ),
            const SizedBox(height: 14),

            // Mode radio options
            RadioListTile<TariffMode>(
              title: const Text('Flat Rate (Same price for all units)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              value: TariffMode.flat,
              groupValue: _mode,
              activeColor: AppTheme.twitterBlue,
              contentPadding: EdgeInsets.zero,
              onChanged: (val) => setState(() => _mode = val!),
            ),
            RadioListTile<TariffMode>(
              title: const Text('Tiered Slab Rates (Varies by consumption)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              value: TariffMode.slab,
              groupValue: _mode,
              activeColor: AppTheme.twitterBlue,
              contentPadding: EdgeInsets.zero,
              onChanged: (val) => setState(() => _mode = val!),
            ),
            const SizedBox(height: 12),

            // Form inputs
            if (_mode == TariffMode.flat) ...[
              TextFormField(
                controller: _flatRateController,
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
              ),
            ] else ...[
              Text(
                'Configure Tiered Slabs (₹/unit):',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: mutedTextColor),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _slab1Controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'First 100 units (0-100)',
                  prefixText: '₹ ',
                  suffixText: '/ kWh',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _slab2Controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Next 200 units (101-300)',
                  prefixText: '₹ ',
                  suffixText: '/ kWh',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _slab3Controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Above 300 units (300+)',
                  prefixText: '₹ ',
                  suffixText: '/ kWh',
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: mutedTextColor)),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.twitterBlue,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            elevation: 0,
          ),
          child: const Text('Save Tariff',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

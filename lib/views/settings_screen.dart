import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../services/energy_storage_service.dart';
import '../services/export_service.dart';
import '../theme/app_theme.dart';
import '../widgets/tariff_config_dialog.dart';

class SettingsScreen extends StatelessWidget {
  final EnergyStorageService storageService;
  final Tariff currentTariff;
  final double currentBudget;
  final bool isDarkMode;
  final List<Appliance> appliances;
  final Function(Tariff tariff) onUpdateTariff;
  final Function(double budget) onUpdateBudget;
  final Function(bool isDark) onToggleTheme;
  final VoidCallback onClearAllData;

  const SettingsScreen({
    super.key,
    required this.storageService,
    required this.currentTariff,
    required this.currentBudget,
    required this.isDarkMode,
    required this.appliances,
    required this.onUpdateTariff,
    required this.onUpdateBudget,
    required this.onToggleTheme,
    required this.onClearAllData,
  });

  void _openTariffDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => TariffConfigDialog(
        currentTariff: currentTariff,
        onSave: onUpdateTariff,
      ),
    );
  }

  void _openBudgetDialog(BuildContext context) {
    final controller =
        TextEditingController(text: currentBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Set Monthly Budget Target'),
        content: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Target Monthly Budget (₹)',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newBudget = double.tryParse(controller.text.trim());
              if (newBudget != null && newBudget >= 0) {
                onUpdateBudget(newBudget);
              }
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.twitterBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            child: const Text('Save Budget'),
          ),
        ],
      ),
    );
  }

  void _openExportDialog(BuildContext context) {
    final reportText = ExportService.generateTextReport(
      appliances: appliances,
      tariff: currentTariff,
      budget: currentBudget,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.share, color: AppTheme.twitterBlue),
            SizedBox(width: 8),
            Text('Export Energy Report'),
          ],
        ),
        content: SingleChildScrollView(
          child: SelectableText(
            reportText,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: reportText));
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Report copied to clipboard!'),
                  backgroundColor: AppTheme.twitterBlue,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.twitterBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Report'),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.twitterRed),
            SizedBox(width: 8),
            Text('Clear All Data?'),
          ],
        ),
        content: const Text(
          'This action will permanently delete all your saved appliances, budget targets, custom tariffs, and history logs from your device storage.\n\nAre you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onClearAllData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('All local data cleared.'),
                  backgroundColor: AppTheme.twitterRed,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.twitterRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            child: const Text('Delete Everything'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode;
    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final mutedTextColor =
        isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    final tariffModeText = currentTariff.mode == TariffMode.flat
        ? 'Flat Rate (₹${currentTariff.flatRate.toStringAsFixed(1)}/u)'
        : 'Tiered Slab Rate (3 Tiers)';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tariff Section
            Text('Electricity Rate & Tariff',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: mutedTextColor)),
            const SizedBox(height: 8),
            Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: borderColor),
              ),
              child: ListTile(
                leading: const Icon(Icons.request_quote,
                    color: AppTheme.twitterBlue),
                title: const Text('Tariff Calculation Mode',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(tariffModeText),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openTariffDialog(context),
              ),
            ),
            const SizedBox(height: 20),

            // Budget Goal Section
            Text('Budget Goal',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: mutedTextColor)),
            const SizedBox(height: 8),
            Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: borderColor),
              ),
              child: ListTile(
                leading: const Icon(Icons.track_changes,
                    color: AppTheme.twitterGreen),
                title: const Text('Monthly Budget Target',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Target: ₹${currentBudget.toStringAsFixed(0)}/month'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openBudgetDialog(context),
              ),
            ),
            const SizedBox(height: 20),

            // Export & Report
            Text('Report & Sharing',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: mutedTextColor)),
            const SizedBox(height: 8),
            Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: borderColor),
              ),
              child: ListTile(
                leading:
                    const Icon(Icons.ios_share, color: AppTheme.twitterBlue),
                title: const Text('Export Energy Report',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Generate formatted summary text or JSON'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openExportDialog(context),
              ),
            ),
            const SizedBox(height: 20),

            // Appearance Section
            Text('Appearance',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: mutedTextColor)),
            const SizedBox(height: 8),
            Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: borderColor),
              ),
              child: SwitchListTile(
                secondary: Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: isDark ? AppTheme.twitterGold : AppTheme.twitterBlue,
                ),
                title: const Text('Dark Mode (Lights Out)',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(isDark ? 'OLED Black Theme' : 'Clean White Theme'),
                value: isDark,
                activeColor: AppTheme.twitterBlue,
                onChanged: (val) => onToggleTheme(val),
              ),
            ),
            const SizedBox(height: 20),

            // Data Management / Reset
            Text('Data Management',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.twitterRed)),
            const SizedBox(height: 8),
            Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: AppTheme.twitterRed.withValues(alpha: 0.3)),
              ),
              child: ListTile(
                leading:
                    const Icon(Icons.delete_forever, color: AppTheme.twitterRed),
                title: const Text('Clear All Data',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppTheme.twitterRed)),
                subtitle: const Text(
                    'Wipe all appliances, budgets, and saved history'),
                onTap: () => _confirmClearData(context),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

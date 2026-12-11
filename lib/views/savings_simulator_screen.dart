import 'package:flutter/material.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../services/energy_calculation_service.dart';
import '../theme/app_theme.dart';

class SavingsSimulatorScreen extends StatefulWidget {
  final List<Appliance> appliances;
  final Tariff tariff;
  final Function(Appliance updatedAppliance) onUpdateAppliance;

  const SavingsSimulatorScreen({
    super.key,
    required this.appliances,
    required this.tariff,
    required this.onUpdateAppliance,
  });

  @override
  State<SavingsSimulatorScreen> createState() => _SavingsSimulatorScreenState();
}

class _SavingsSimulatorScreenState extends State<SavingsSimulatorScreen> {
  Appliance? _selectedAppliance;
  double _simulatedHours = 4.0;

  @override
  void initState() {
    super.initState();
    if (widget.appliances.isNotEmpty) {
      _selectedAppliance = EnergyCalculationService.getHighestApplianceConsumer(widget.appliances) ??
          widget.appliances.first;
      _simulatedHours = _selectedAppliance!.hoursPerDay;
    }
  }

  @override
  void didUpdateWidget(covariant SavingsSimulatorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.appliances.isNotEmpty) {
      if (_selectedAppliance == null ||
          !widget.appliances.any((a) => a.id == _selectedAppliance!.id)) {
        _selectedAppliance = widget.appliances.first;
        _simulatedHours = _selectedAppliance!.hoursPerDay;
      }
    } else {
      _selectedAppliance = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;
    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    if (widget.appliances.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.tune, size: 64, color: mutedTextColor.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              const Text(
                'No Appliances Added Yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Add appliances to your home first to simulate usage adjustments and see potential monthly bill savings!',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedTextColor),
              ),
            ],
          ),
        ),
      );
    }

    final appliance = _selectedAppliance!;
    final simulation = EnergyCalculationService.simulateSavings(
      appliances: widget.appliances,
      tariff: widget.tariff,
      applianceId: appliance.id,
      newHoursPerDay: _simulatedHours,
    );

    final currentBill = simulation['currentBill']!;
    final newBill = simulation['newBill']!;
    final savings = simulation['savings']!;
    final kwhSaved = simulation['kwhSaved']!;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Experiment with reducing your daily appliance usage to see how much money you could save on your monthly bill.',
              style: TextStyle(fontSize: 13, color: mutedTextColor),
            ),
            const SizedBox(height: 16),

            // Appliance Picker
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Appliance>(
                  value: _selectedAppliance,
                  isExpanded: true,
                  dropdownColor: cardBg,
                  items: widget.appliances.map((app) {
                    return DropdownMenuItem(
                      value: app,
                      child: Text(
                        '${app.name} (${app.room}) — ${app.hoursPerDay} hrs/day',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedAppliance = val;
                        _simulatedHours = val.hoursPerDay;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Slider Container
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Adjust Daily Usage Hours',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.twitterBlue.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_simulatedHours.toStringAsFixed(1)} hrs/day',
                          style: const TextStyle(
                            color: AppTheme.twitterBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Slider(
                    value: _simulatedHours,
                    min: 0.5,
                    max: 24.0,
                    divisions: 47,
                    activeColor: AppTheme.twitterBlue,
                    label: '${_simulatedHours.toStringAsFixed(1)} hrs',
                    onChanged: (val) => setState(() => _simulatedHours = val),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('0.5 hrs', style: TextStyle(fontSize: 11, color: mutedTextColor)),
                      Text('Current: ${appliance.hoursPerDay} hrs',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      Text('24 hrs', style: TextStyle(fontSize: 11, color: mutedTextColor)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Results Cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current Bill', style: TextStyle(fontSize: 12, color: mutedTextColor)),
                        const SizedBox(height: 4),
                        Text(
                          '₹${currentBill.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('New Est. Bill', style: TextStyle(fontSize: 12, color: mutedTextColor)),
                        const SizedBox(height: 4),
                        Text(
                          '₹${newBill.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.twitterBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Potential Savings Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: savings > 0
                    ? (isDark ? const Color(0xFF072418) : const Color(0xFFE8F8F0))
                    : cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: savings > 0 ? AppTheme.twitterGreen : borderColor,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.twitterGreen.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.savings, color: AppTheme.twitterGreen, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          savings > 0 ? 'Potential Monthly Savings' : 'No Savings',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.twitterGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          savings > 0
                              ? 'Save ₹${savings.toStringAsFixed(0)}/month (${kwhSaved.toStringAsFixed(1)} kWh energy saved)'
                              : 'Increase in hours will add to your monthly bill.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppTheme.darkForeground : AppTheme.lightForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Apply button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  final updated = appliance.copyWith(hoursPerDay: _simulatedHours);
                  widget.onUpdateAppliance(updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Updated ${appliance.name} schedule to ${_simulatedHours.toStringAsFixed(1)} hrs/day'),
                      backgroundColor: AppTheme.twitterBlue,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.twitterBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                icon: const Icon(Icons.check),
                label: const Text(
                  'Apply Schedule Change',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

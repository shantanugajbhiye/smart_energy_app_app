import 'package:flutter/material.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../services/energy_calculation_service.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatelessWidget {
  final List<Appliance> appliances;
  final Tariff tariff;

  const AnalyticsScreen({
    super.key,
    required this.appliances,
    required this.tariff,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;
    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final mutedBg = isDark ? AppTheme.darkMuted : AppTheme.lightMuted;

    final totalMonthlyKwh = EnergyCalculationService.calculateTotalMonthlyKwh(appliances);
    final roomBreakdown = EnergyCalculationService.getRoomBreakdown(appliances);

    final sortedAppliances = List<Appliance>.from(appliances)
      ..sort((a, b) => b.monthlyKwh().compareTo(a.monthlyKwh()));

    if (appliances.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.pie_chart_outline, size: 64, color: mutedTextColor.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              const Text(
                'No Data Available Yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Add your home appliances to see where your energy is going and view room-by-room breakdowns.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedTextColor),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appliance Breakdown Section
            Text(
              'Where is my electricity going?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? AppTheme.darkForeground : AppTheme.lightForeground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Appliance percentage contribution to your monthly energy bill',
              style: TextStyle(fontSize: 12, color: mutedTextColor),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: sortedAppliances.map((app) {
                  final pct = EnergyCalculationService.getAppliancePercentage(app, appliances);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${app.name} (${app.room})',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              '${pct.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppTheme.twitterBlue),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (pct / 100).clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: mutedBg,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.twitterBlue),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Room Breakdown Section
            Text(
              'Room Breakdown',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? AppTheme.darkForeground : AppTheme.lightForeground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Which room consumes the most electricity?',
              style: TextStyle(fontSize: 12, color: mutedTextColor),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: roomBreakdown.entries.map((entry) {
                  final roomName = entry.key;
                  final roomKwh = entry.value;
                  final pct = totalMonthlyKwh > 0 ? (roomKwh / totalMonthlyKwh) * 100 : 0.0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.twitterBlue.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.meeting_room, color: AppTheme.twitterBlue, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(roomName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    '${roomKwh.toStringAsFixed(1)} kWh (${pct.toStringAsFixed(0)}%)',
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (pct / 100).clamp(0.0, 1.0),
                                  minHeight: 6,
                                  backgroundColor: mutedBg,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.twitterBlue),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Energy History Section
            Text(
              'Usage History',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? AppTheme.darkForeground : AppTheme.lightForeground,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  const Icon(Icons.history_toggle_off, color: AppTheme.twitterBlue, size: 36),
                  const SizedBox(height: 10),
                  const Text(
                    'History Log Active',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your daily usage history will accumulate over time as you track your home appliances.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: mutedTextColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

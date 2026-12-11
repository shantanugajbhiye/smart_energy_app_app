import 'package:flutter/material.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../services/energy_calculation_service.dart';
import '../theme/app_theme.dart';

class HighestConsumerAlert extends StatelessWidget {
  final Appliance highestAppliance;
  final Tariff tariff;
  final List<Appliance> appliances;
  final double budget;

  const HighestConsumerAlert({
    super.key,
    required this.highestAppliance,
    required this.tariff,
    required this.appliances,
    required this.budget,
  });

  @override
  Widget build(BuildContext context) {
    final monthlyKwh = highestAppliance.monthlyKwh().toStringAsFixed(1);
    final pctShare =
        EnergyCalculationService.getAppliancePercentage(highestAppliance, appliances);
    final recommendation =
        EnergyCalculationService.getSmartRecommendation(appliances, tariff, budget);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1B0B0C) : const Color(0xFFFFF0F1);
    final borderColor = isDark ? const Color(0xFF670E14) : const Color(0xFFFDCED2);
    final textColor = isDark ? AppTheme.darkForeground : AppTheme.lightForeground;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.twitterRed.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppTheme.twitterRed,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Biggest Energy User',
                          style: TextStyle(
                            color: AppTheme.twitterRed,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.twitterRed,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${pctShare.toStringAsFixed(0)}% OF USAGE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${highestAppliance.name} (${highestAppliance.room}) consumes $monthlyKwh kWh/month',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (recommendation != null) ...[
            const Divider(height: 18, color: Color(0xFF670E14)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    recommendation.replaceAll('💡 ', '').replaceAll('⚠️ ', ''),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFFECDD3) : const Color(0xFF881337),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

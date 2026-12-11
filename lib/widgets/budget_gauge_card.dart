import 'package:flutter/material.dart';
import '../services/energy_calculation_service.dart';
import '../theme/app_theme.dart';

class BudgetGaugeCard extends StatelessWidget {
  final double currentBill;
  final double monthlyBudget;
  final VoidCallback onEditBudget;

  const BudgetGaugeCard({
    super.key,
    required this.currentBill,
    required this.monthlyBudget,
    required this.onEditBudget,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status =
        EnergyCalculationService.getBudgetStatus(currentBill, monthlyBudget);

    final double ratio = monthlyBudget > 0
        ? (currentBill / monthlyBudget).clamp(0.0, 1.0)
        : 0.0;
    final int percentage = (ratio * 100).toInt();

    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case BudgetStatus.onTrack:
        statusColor = AppTheme.twitterGreen;
        statusText = "You're on track";
        statusIcon = Icons.check_circle_outline;
        break;
      case BudgetStatus.close:
        statusColor = Colors.amber;
        statusText = "You're getting close";
        statusIcon = Icons.error_outline;
        break;
      case BudgetStatus.exceeded:
        statusColor = AppTheme.twitterRed;
        statusText = "You've exceeded your budget";
        statusIcon = Icons.warning_amber_rounded;
        break;
    }

    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final mutedTextColor =
        isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.track_changes,
                      color: AppTheme.twitterBlue, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Monthly Budget Goal',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onEditBudget,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        'Target',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.twitterBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.edit,
                          size: 13, color: AppTheme.twitterBlue),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Budget ratio text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppTheme.darkForeground
                        : AppTheme.lightForeground,
                  ),
                  children: [
                    TextSpan(
                      text: '₹${currentBill.toStringAsFixed(0)}',
                      style: TextStyle(
                          color: status == BudgetStatus.exceeded
                              ? AppTheme.twitterRed
                              : null),
                    ),
                    TextSpan(
                      text: ' / ₹${monthlyBudget.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: mutedTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percentage%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 12),

          // Status Badge Footer
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 16),
              const SizedBox(width: 6),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

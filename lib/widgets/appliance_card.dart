import 'package:flutter/material.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../theme/app_theme.dart';
import '../utils/appliance_icon_helper.dart';

class ApplianceCard extends StatelessWidget {
  final Appliance appliance;
  final Tariff tariff;
  final double totalMonthlyKwh;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ApplianceCard({
    super.key,
    required this.appliance,
    required this.tariff,
    required this.totalMonthlyKwh,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dailyKwh = appliance.dailyKwh.toStringAsFixed(2);
    final monthlyKwh = appliance.monthlyKwh().toStringAsFixed(1);
    final costPerKwhRate = tariff.mode == TariffMode.flat ? tariff.flatRate : 8.0;
    final monthlyCost = (appliance.monthlyKwh() * costPerKwhRate).toStringAsFixed(2);

    final double pctShare = totalMonthlyKwh > 0
        ? (appliance.monthlyKwh() / totalMonthlyKwh) * 100
        : 0.0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final mutedBg = isDark ? AppTheme.darkMuted : AppTheme.lightMuted;
    final mutedTextColor =
        isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon Avatar
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.twitterBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    ApplianceIconHelper.getIcon(appliance.name),
                    color: AppTheme.twitterBlue,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                // Name & Room/Specs
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appliance.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          // Room tag
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: mutedBg,
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: borderColor, width: 0.5),
                            ),
                            child: Text(
                              appliance.room,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppTheme.darkForeground
                                    : AppTheme.lightForeground,
                              ),
                            ),
                          ),
                          Text(
                            '${appliance.quantity}x • ${appliance.powerWatts.toInt()}W • ${appliance.hoursPerDay} hrs/day',
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedTextColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Cost Badge & Popup menu
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹$monthlyCost',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.twitterBlue,
                      ),
                    ),
                    Text(
                      '/ month',
                      style: TextStyle(
                        fontSize: 10,
                        color: mutedTextColor,
                      ),
                    ),
                  ],
                ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.more_vert, size: 20, color: mutedTextColor),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              size: 18, color: AppTheme.twitterRed),
                          SizedBox(width: 8),
                          Text('Delete',
                              style: TextStyle(color: AppTheme.twitterRed)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Energy Share Progress Bar (Clean Twitter Blue accent, no High Impact text)
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (pctShare / 100).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: isDark
                          ? AppTheme.darkMuted
                          : AppTheme.lightMuted,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.twitterBlue),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${pctShare.toStringAsFixed(0)}% of bill',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.twitterBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Usage stats row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkBackground : AppTheme.lightMuted,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: borderColor.withValues(alpha: 0.5), width: 0.8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.today, size: 12, color: mutedTextColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Daily: $dailyKwh kWh',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? AppTheme.darkForeground
                                  : AppTheme.lightForeground,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_month,
                            size: 12, color: mutedTextColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Monthly: $monthlyKwh kWh',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? AppTheme.darkForeground
                                  : AppTheme.lightForeground,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

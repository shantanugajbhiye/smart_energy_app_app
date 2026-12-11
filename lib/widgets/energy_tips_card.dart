import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EnergyTipsCard extends StatefulWidget {
  const EnergyTipsCard({super.key});

  @override
  State<EnergyTipsCard> createState() => _EnergyTipsCardState();
}

class _EnergyTipsCardState extends State<EnergyTipsCard> {
  bool _isExpanded = false;

  final List<Map<String, String>> _tips = [
    {
      'title': 'Avoid Phantom Energy Drain',
      'desc': 'Unplug chargers and electronics when not in active use.',
      'icon': '⚡',
    },
    {
      'title': 'Switch to LED Lighting',
      'desc': 'LED bulbs consume up to 90% less electricity than incandescent bulbs.',
      'icon': '💡',
    },
    {
      'title': 'Clean Air Conditioner Filters',
      'desc': 'Clean AC filters regularly to improve cooling efficiency and save power.',
      'icon': '❄️',
    },
    {
      'title': 'Optimize Refrigerator Temperature',
      'desc': 'Keep fridge temperature around 3°C to 5°C to avoid unnecessary energy usage.',
      'icon': '🧊',
    },
    {
      'title': 'Use Daylight Effectively',
      'desc': 'Utilize natural sunlight during the day instead of keeping artificial lights on.',
      'icon': '☀️',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final mutedBg = isDark ? AppTheme.darkMuted : AppTheme.lightMuted;
    final mutedTextColor = isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: BorderRadius.circular(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Text(
                        '💡',
                        style: TextStyle(fontSize: 20),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Energy Saving Tips',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppTheme.twitterBlue,
                  ),
                ],
              ),
            ),
            if (_isExpanded) ...[
              Divider(height: 24, color: borderColor),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _tips.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final tip = _tips[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: mutedBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor.withValues(alpha: 0.5), width: 0.8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tip['icon']!,
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tip['title']!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tip['desc']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

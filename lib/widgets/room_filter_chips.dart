import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RoomFilterChips extends StatelessWidget {
  final String selectedRoom;
  final Function(String room) onRoomSelected;

  static const List<String> rooms = [
    'All',
    'Living Room',
    'Kitchen',
    'Bedroom',
    'Bathroom',
    'Home Office',
    'Outdoor',
    'Other',
  ];

  const RoomFilterChips({
    super.key,
    required this.selectedRoom,
    required this.onRoomSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: rooms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final room = rooms[index];
          final isSelected = room == selectedRoom;

          return ChoiceChip(
            label: Text(room),
            selected: isSelected,
            onSelected: (_) => onRoomSelected(room),
            selectedColor: AppTheme.twitterBlue,
            backgroundColor: isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
            labelStyle: TextStyle(
              color: isSelected
                  ? Colors.white
                  : isDark
                      ? AppTheme.darkForeground
                      : AppTheme.lightForeground,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 12,
            ),
            visualDensity: VisualDensity.compact,
            side: BorderSide(
              color: isSelected
                  ? AppTheme.twitterBlue
                  : isDark
                      ? AppTheme.darkBorder
                      : AppTheme.lightBorder,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }
}

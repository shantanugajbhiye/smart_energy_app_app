import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/appliance.dart';
import '../theme/app_theme.dart';

class AddApplianceBottomSheet extends StatefulWidget {
  final Appliance? initialAppliance;
  final Function(Appliance appliance) onSave;

  const AddApplianceBottomSheet({
    super.key,
    this.initialAppliance,
    required this.onSave,
  });

  @override
  State<AddApplianceBottomSheet> createState() =>
      _AddApplianceBottomSheetState();
}

class _AddApplianceBottomSheetState extends State<AddApplianceBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _powerController;
  late TextEditingController _hoursController;
  late int _quantity;
  late String _selectedRoom;

  static const List<String> _rooms = [
    'Living Room',
    'Kitchen',
    'Bedroom',
    'Bathroom',
    'Home Office',
    'Outdoor',
    'Other',
  ];

  final List<Map<String, dynamic>> _presets = [
    {'name': 'Air Conditioner', 'power': 1500, 'hours': 8.0, 'icon': Icons.ac_unit_rounded, 'room': 'Bedroom'},
    {'name': 'Ceiling Fan', 'power': 75, 'hours': 12.0, 'icon': Icons.air_rounded, 'room': 'Living Room'},
    {'name': 'Room Heater', 'power': 1500, 'hours': 4.0, 'icon': Icons.whatshot_rounded, 'room': 'Bedroom'},
    {'name': 'Refrigerator', 'power': 200, 'hours': 24.0, 'icon': Icons.kitchen_rounded, 'room': 'Kitchen'},
    {'name': 'LED Bulb', 'power': 12, 'hours': 6.0, 'icon': Icons.lightbulb_outline_rounded, 'room': 'Living Room'},
    {'name': 'Smart TV', 'power': 100, 'hours': 5.0, 'icon': Icons.tv_rounded, 'room': 'Living Room'},
    {'name': 'Washing Machine', 'power': 500, 'hours': 1.5, 'icon': Icons.local_laundry_service_rounded, 'room': 'Bathroom'},
    {'name': 'Water Heater (Geyser)', 'power': 2000, 'hours': 1.0, 'icon': Icons.whatshot_rounded, 'room': 'Bathroom'},
    {'name': 'Microwave Oven', 'power': 1200, 'hours': 0.5, 'icon': Icons.microwave_rounded, 'room': 'Kitchen'},
  ];

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.initialAppliance?.name ?? '');
    _powerController = TextEditingController(
        text: widget.initialAppliance?.powerWatts.toStringAsFixed(0) ?? '');
    _hoursController = TextEditingController(
        text: widget.initialAppliance?.hoursPerDay.toStringAsFixed(1) ?? '');
    _quantity = widget.initialAppliance?.quantity ?? 1;
    _selectedRoom = widget.initialAppliance?.room ?? 'Living Room';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _powerController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _applyPreset(Map<String, dynamic> preset) {
    setState(() {
      _nameController.text = preset['name'];
      _powerController.text = preset['power'].toString();
      _hoursController.text = preset['hours'].toString();
      if (_rooms.contains(preset['room'])) {
        _selectedRoom = preset['room'];
      }
    });
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final power = double.parse(_powerController.text.trim());
      final hours = double.parse(_hoursController.text.trim());

      final appliance = Appliance(
        id: widget.initialAppliance?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        powerWatts: power,
        hoursPerDay: hours,
        quantity: _quantity,
        room: _selectedRoom,
      );

      widget.onSave(appliance);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialAppliance != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor =
        isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Appliance' : 'Add New Appliance',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppTheme.darkForeground
                          : AppTheme.lightForeground,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Presets chips if creating new
              if (!isEditing) ...[
                Text(
                  'Quick Presets',
                  style: TextStyle(
                    color: mutedTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _presets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final preset = _presets[index];
                      return ActionChip(
                        avatar: Icon(preset['icon'] as IconData,
                            size: 16, color: AppTheme.twitterBlue),
                        label: Text(preset['name']),
                        onPressed: () => _applyPreset(preset),
                        visualDensity: VisualDensity.compact,
                        backgroundColor:
                            isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                          side: BorderSide(
                            color: isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Name input
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Appliance Name',
                  hintText: 'e.g. Air Conditioner',
                  prefixIcon: Icon(Icons.devices_other),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter appliance name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Power W & Usage Hours
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _powerController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Power (Watts)',
                        hintText: '1500',
                        prefixIcon: Icon(Icons.bolt),
                        suffixText: 'W',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter power';
                        }
                        final numVal = double.tryParse(value);
                        if (numVal == null || numVal <= 0) {
                          return 'Must be > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _hoursController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Hours/Day',
                        hintText: '8.0',
                        prefixIcon: Icon(Icons.schedule),
                        suffixText: 'hrs',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter hours';
                        }
                        final numVal = double.tryParse(value);
                        if (numVal == null || numVal <= 0 || numVal > 24) {
                          return 'Between 0.1 & 24';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Room Dropdown Selector
              DropdownButtonFormField<String>(
                value: _selectedRoom,
                decoration: const InputDecoration(
                  labelText: 'Assigned Room',
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                ),
                dropdownColor:
                    isDark ? AppTheme.darkCard : AppTheme.lightCard,
                items: _rooms.map((room) {
                  return DropdownMenuItem(
                    value: room,
                    child: Text(room),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRoom = val);
                },
              ),
              const SizedBox(height: 14),

              // Quantity Stepper
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.numbers, color: mutedTextColor),
                        const SizedBox(width: 12),
                        Text(
                          'Quantity',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppTheme.darkForeground
                                : AppTheme.lightForeground,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                          color: AppTheme.twitterBlue,
                        ),
                        Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _quantity++),
                          icon: const Icon(Icons.add_circle_outline),
                          color: AppTheme.twitterBlue,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.twitterBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  icon: Icon(isEditing ? Icons.check : Icons.add),
                  label: Text(
                    isEditing ? 'Update Appliance' : 'Add Appliance',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';

enum EnergyImpact { low, medium, high }

class Appliance {
  final String id;
  final String name;
  final double powerWatts;
  final double hoursPerDay;
  final int quantity;
  final String room;

  Appliance({
    required this.id,
    required this.name,
    required this.powerWatts,
    required this.hoursPerDay,
    required this.quantity,
    this.room = 'Living Room',
  });

  /// Energy consumption in kWh per day
  /// Formula: (Power in Watts * Hours per Day * Quantity) / 1000
  double get dailyKwh => (powerWatts * hoursPerDay * quantity) / 1000.0;

  /// Energy consumption in kWh per month (default 30 days)
  double monthlyKwh({int days = 30}) => dailyKwh * days;

  /// Energy Impact classification based on percentage of total monthly kWh
  EnergyImpact getImpact(double totalMonthlyKwh) {
    if (totalMonthlyKwh <= 0) return EnergyImpact.low;
    final percentage = (monthlyKwh() / totalMonthlyKwh) * 100;
    if (percentage >= 25) {
      return EnergyImpact.high;
    } else if (percentage >= 10) {
      return EnergyImpact.medium;
    } else {
      return EnergyImpact.low;
    }
  }

  /// Copy method for updating fields
  Appliance copyWith({
    String? id,
    String? name,
    double? powerWatts,
    double? hoursPerDay,
    int? quantity,
    String? room,
  }) {
    return Appliance(
      id: id ?? this.id,
      name: name ?? this.name,
      powerWatts: powerWatts ?? this.powerWatts,
      hoursPerDay: hoursPerDay ?? this.hoursPerDay,
      quantity: quantity ?? this.quantity,
      room: room ?? this.room,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'powerWatts': powerWatts,
      'hoursPerDay': hoursPerDay,
      'quantity': quantity,
      'room': room,
    };
  }

  factory Appliance.fromMap(Map<String, dynamic> map) {
    return Appliance(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      powerWatts: (map['powerWatts'] as num?)?.toDouble() ?? 
                 (map['power'] as num?)?.toDouble() ?? 0.0,
      hoursPerDay: (map['hoursPerDay'] as num?)?.toDouble() ?? 
                  (map['hours'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 
                (map['qty'] as num?)?.toInt() ?? 1,
      room: map['room'] ?? 'Living Room',
    );
  }

  String toJson() => json.encode(toMap());

  factory Appliance.fromJson(String source) =>
      Appliance.fromMap(json.decode(source));
}

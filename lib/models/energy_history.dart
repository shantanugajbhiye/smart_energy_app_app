import 'dart:convert';

class DailyHistoryRecord {
  final DateTime date;
  final double dailyKwh;
  final double estimatedCost;

  DailyHistoryRecord({
    required this.date,
    required this.dailyKwh,
    required this.estimatedCost,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'dailyKwh': dailyKwh,
      'estimatedCost': estimatedCost,
    };
  }

  factory DailyHistoryRecord.fromMap(Map<String, dynamic> map) {
    return DailyHistoryRecord(
      date: DateTime.parse(map['date']),
      dailyKwh: (map['dailyKwh'] as num).toDouble(),
      estimatedCost: (map['estimatedCost'] as num).toDouble(),
    );
  }

  String toJson() => json.encode(toMap());

  factory DailyHistoryRecord.fromJson(String source) =>
      DailyHistoryRecord.fromMap(json.decode(source));
}

import 'dart:convert';
import '../models/appliance.dart';
import '../models/tariff.dart';
import 'energy_calculation_service.dart';

class ExportService {
  /// Generate a clean formatted text energy report
  static String generateTextReport({
    required List<Appliance> appliances,
    required Tariff tariff,
    required double budget,
  }) {
    final totalDailyKwh =
        EnergyCalculationService.calculateTotalDailyKwh(appliances);
    final totalMonthlyKwh =
        EnergyCalculationService.calculateTotalMonthlyKwh(appliances);
    final totalBill =
        EnergyCalculationService.calculateTotalMonthlyBill(appliances, tariff);
    final topConsumer =
        EnergyCalculationService.getHighestApplianceConsumer(appliances);

    final buffer = StringBuffer();
    buffer.writeln('⚡ SMART ENERGY MONITOR REPORT');
    buffer.writeln('------------------------------------');
    buffer.writeln('Daily Usage: ${totalDailyKwh.toStringAsFixed(2)} kWh');
    buffer.writeln('Monthly Usage: ${totalMonthlyKwh.toStringAsFixed(1)} kWh');
    buffer.writeln('Estimated Monthly Bill: ₹${totalBill.toStringAsFixed(2)}');
    buffer.writeln('Monthly Budget Target: ₹${budget.toStringAsFixed(2)}');
    buffer.writeln('------------------------------------');
    buffer.writeln('\n📱 APPLIANCES SUMMARY (${appliances.length}):');

    if (appliances.isEmpty) {
      buffer.writeln('No appliances added.');
    } else {
      for (var app in appliances) {
        final pct = EnergyCalculationService.getAppliancePercentage(
            app, appliances);
        final cost = app.monthlyKwh() *
            (tariff.mode == TariffMode.flat ? tariff.flatRate : 8.0);
        buffer.writeln(
            '• ${app.name} (${app.room}): ${app.quantity}x ${app.powerWatts.toInt()}W @ ${app.hoursPerDay} hrs/day');
        buffer.writeln(
            '  Monthly: ${app.monthlyKwh().toStringAsFixed(1)} kWh (~₹${cost.toStringAsFixed(0)}) | ${pct.toStringAsFixed(1)}% of total');
      }
    }

    if (topConsumer != null) {
      buffer.writeln('\n⚠️ TOP ENERGY CONSUMER:');
      buffer.writeln(
          '${topConsumer.name} (${topConsumer.monthlyKwh().toStringAsFixed(1)} kWh/month)');
    }

    buffer.writeln('\n------------------------------------');
    buffer.writeln('Generated with Smart Energy App (Fully Offline)');
    return buffer.toString();
  }

  /// Generate a JSON representation
  static String generateJsonReport({
    required List<Appliance> appliances,
    required Tariff tariff,
    required double budget,
  }) {
    final map = {
      'generatedAt': DateTime.now().toIso8601String(),
      'metrics': {
        'totalDailyKwh':
            EnergyCalculationService.calculateTotalDailyKwh(appliances),
        'totalMonthlyKwh':
            EnergyCalculationService.calculateTotalMonthlyKwh(appliances),
        'totalMonthlyBill': EnergyCalculationService.calculateTotalMonthlyBill(
            appliances, tariff),
        'monthlyBudget': budget,
      },
      'appliances': appliances.map((a) => a.toMap()).toList(),
      'tariff': tariff.toMap(),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }
}

import '../models/appliance.dart';
import '../models/tariff.dart';

enum BudgetStatus { onTrack, close, exceeded }

class EnergyCalculationService {
  /// Calculate total daily kWh across all appliances
  static double calculateTotalDailyKwh(List<Appliance> appliances) {
    return appliances.fold(0.0, (sum, app) => sum + app.dailyKwh);
  }

  /// Calculate total monthly kWh (assumes 30 days)
  static double calculateTotalMonthlyKwh(List<Appliance> appliances) {
    return calculateTotalDailyKwh(appliances) * 30.0;
  }

  /// Calculate total estimated monthly bill using the active Tariff strategy
  static double calculateTotalMonthlyBill(
      List<Appliance> appliances, Tariff tariff) {
    final totalKwh = calculateTotalMonthlyKwh(appliances);
    return tariff.calculateMonthlyCost(totalKwh);
  }

  /// Calculate budget status and percentage
  static BudgetStatus getBudgetStatus(
      double monthlyBill, double monthlyBudget) {
    if (monthlyBudget <= 0) return BudgetStatus.onTrack;
    final ratio = monthlyBill / monthlyBudget;
    if (ratio >= 1.0) {
      return BudgetStatus.exceeded;
    } else if (ratio >= 0.8) {
      return BudgetStatus.close;
    } else {
      return BudgetStatus.onTrack;
    }
  }

  /// Get percentage contribution of a specific appliance
  static double getAppliancePercentage(
      Appliance appliance, List<Appliance> appliances) {
    final totalMonthlyKwh = calculateTotalMonthlyKwh(appliances);
    if (totalMonthlyKwh <= 0) return 0.0;
    return (appliance.monthlyKwh() / totalMonthlyKwh) * 100.0;
  }

  /// Get room-by-room energy consumption breakdown
  static Map<String, double> getRoomBreakdown(List<Appliance> appliances) {
    final Map<String, double> roomMap = {};
    for (var app in appliances) {
      final room = app.room;
      roomMap[room] = (roomMap[room] ?? 0.0) + app.monthlyKwh();
    }
    return roomMap;
  }

  /// Get highest energy consumer appliance
  static Appliance? getHighestApplianceConsumer(List<Appliance> appliances) {
    if (appliances.isEmpty) return null;
    Appliance? highest;
    double maxKwh = -1;
    for (var app in appliances) {
      final kwh = app.monthlyKwh();
      if (kwh > maxKwh) {
        maxKwh = kwh;
        highest = app;
      }
    }
    return highest;
  }

  /// Get highest energy consuming room
  static MapEntry<String, double>? getHighestRoomConsumer(
      List<Appliance> appliances) {
    final breakdown = getRoomBreakdown(appliances);
    if (breakdown.isEmpty) return null;
    MapEntry<String, double>? highest;
    for (var entry in breakdown.entries) {
      if (highest == null || entry.value > highest.value) {
        highest = entry;
      }
    }
    return highest;
  }

  /// Generate personalized savings recommendation
  static String? getSmartRecommendation(
      List<Appliance> appliances, Tariff tariff, double budget) {
    if (appliances.isEmpty) return null;

    final topAppliance = getHighestApplianceConsumer(appliances);
    if (topAppliance == null || topAppliance.monthlyKwh() <= 0) return null;

    final totalBill = calculateTotalMonthlyBill(appliances, tariff);
    final topPercentage = getAppliancePercentage(topAppliance, appliances);

    // If top appliance uses substantial hours (> 2 hrs), simulate reducing 2 hours/day
    if (topAppliance.hoursPerDay > 1.0) {
      final reducedHours = (topAppliance.hoursPerDay - 2.0).clamp(0.5, 24.0);
      final simulatedAppliance =
          topAppliance.copyWith(hoursPerDay: reducedHours);

      final simulatedList = appliances.map((a) {
        return a.id == topAppliance.id ? simulatedAppliance : a;
      }).toList();

      final newBill = calculateTotalMonthlyBill(simulatedList, tariff);
      final savings = (totalBill - newBill).clamp(0.0, double.infinity);

      if (savings > 50) {
        final hoursReducedText =
            (topAppliance.hoursPerDay - reducedHours).toStringAsFixed(0);
        return '💡 Reduce ${topAppliance.name} usage by $hoursReducedText hrs/day to save ~₹${savings.toStringAsFixed(0)}/month.';
      }
    }

    if (topPercentage > 30) {
      return '⚠️ ${topAppliance.name} accounts for ${topPercentage.toStringAsFixed(0)}% of your total energy consumption.';
    }

    return null;
  }

  /// Simulate savings when modifying an appliance's usage hours
  static Map<String, double> simulateSavings({
    required List<Appliance> appliances,
    required Tariff tariff,
    required String applianceId,
    required double newHoursPerDay,
  }) {
    final currentBill = calculateTotalMonthlyBill(appliances, tariff);
    final currentKwh = calculateTotalMonthlyKwh(appliances);

    final modifiedList = appliances.map((app) {
      if (app.id == applianceId) {
        return app.copyWith(hoursPerDay: newHoursPerDay);
      }
      return app;
    }).toList();

    final newBill = calculateTotalMonthlyBill(modifiedList, tariff);
    final newKwh = calculateTotalMonthlyKwh(modifiedList);
    final savings = (currentBill - newBill).clamp(0.0, double.infinity);
    final kwhSaved = (currentKwh - newKwh).clamp(0.0, double.infinity);

    return {
      'currentBill': currentBill,
      'newBill': newBill,
      'savings': savings,
      'kwhSaved': kwhSaved,
    };
  }
}

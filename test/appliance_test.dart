import 'package:flutter_test/flutter_test.dart';
import 'package:smart_energy_app/models/appliance.dart';
import 'package:smart_energy_app/models/tariff.dart';
import 'package:smart_energy_app/services/energy_calculation_service.dart';

void main() {
  group('Appliance & Tariff Engine Tests', () {
    test('Calculates daily kWh correctly with room field', () {
      final ac = Appliance(
        id: '1',
        name: 'Air Conditioner',
        powerWatts: 1500,
        hoursPerDay: 8,
        quantity: 1,
        room: 'Bedroom',
      );

      expect(ac.dailyKwh, 12.0);
      expect(ac.room, 'Bedroom');
    });

    test('Flat rate tariff calculation', () {
      final tariff = Tariff(mode: TariffMode.flat, flatRate: 8.0);
      final cost = tariff.calculateMonthlyCost(360.0); // 360 kWh
      expect(cost, 2880.0);
    });

    test('Tiered slab tariff calculation', () {
      // Slabs: 0-100 @ 5.0, 101-300 (200 units) @ 7.0, 300+ (60 units) @ 9.0
      // 100*5 + 200*7 + 60*9 = 500 + 1400 + 540 = 2440
      final tariff = Tariff(
        mode: TariffMode.slab,
        slabs: [
          TariffSlab(maxUnits: 100, ratePerUnit: 5.0),
          TariffSlab(maxUnits: 300, ratePerUnit: 7.0),
          TariffSlab(maxUnits: double.infinity, ratePerUnit: 9.0),
        ],
      );

      final cost = tariff.calculateMonthlyCost(360.0);
      expect(cost, 2440.0);
    });

    test('Energy impact classification', () {
      final app1 = Appliance(
        id: '1',
        name: 'AC',
        powerWatts: 1500,
        hoursPerDay: 8,
        quantity: 1,
      );
      final impact = app1.getImpact(360.0); // 360 monthly kwh, app1 is 360 => 100% => High
      expect(impact, EnergyImpact.high);
    });

    test('Savings simulation calculation', () {
      final appliances = [
        Appliance(id: '1', name: 'AC', powerWatts: 1500, hoursPerDay: 8, quantity: 1),
      ];
      final tariff = Tariff(mode: TariffMode.flat, flatRate: 8.0);

      final sim = EnergyCalculationService.simulateSavings(
        appliances: appliances,
        tariff: tariff,
        applianceId: '1',
        newHoursPerDay: 6.0,
      );

      // Current: 12 kWh/day * 30 * 8 = 2880
      // New: 9 kWh/day * 30 * 8 = 2160
      // Savings = 720
      expect(sim['currentBill'], 2880.0);
      expect(sim['newBill'], 2160.0);
      expect(sim['savings'], 720.0);
    });
  });
}

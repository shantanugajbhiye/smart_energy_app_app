import 'dart:convert';

enum TariffMode { flat, slab }

class TariffSlab {
  final double maxUnits; // double.infinity for highest tier
  final double ratePerUnit;

  TariffSlab({
    required this.maxUnits,
    required this.ratePerUnit,
  });

  Map<String, dynamic> toMap() {
    return {
      'maxUnits': maxUnits.isInfinite ? -1 : maxUnits,
      'ratePerUnit': ratePerUnit,
    };
  }

  factory TariffSlab.fromMap(Map<String, dynamic> map) {
    final max = (map['maxUnits'] as num).toDouble();
    return TariffSlab(
      maxUnits: max < 0 ? double.infinity : max,
      ratePerUnit: (map['ratePerUnit'] as num).toDouble(),
    );
  }
}

class Tariff {
  final TariffMode mode;
  final double flatRate;
  final List<TariffSlab> slabs;

  Tariff({
    this.mode = TariffMode.flat,
    this.flatRate = 8.0,
    List<TariffSlab>? slabs,
  }) : slabs = slabs ?? defaultSlabs;

  static List<TariffSlab> get defaultSlabs => [
        TariffSlab(maxUnits: 100, ratePerUnit: 5.0),
        TariffSlab(maxUnits: 300, ratePerUnit: 7.0),
        TariffSlab(maxUnits: double.infinity, ratePerUnit: 9.0),
      ];

  /// Calculate monthly cost for a given total monthly kWh consumption
  double calculateMonthlyCost(double totalKwh) {
    if (totalKwh <= 0) return 0.0;

    if (mode == TariffMode.flat) {
      return totalKwh * flatRate;
    } else {
      double totalCost = 0.0;
      double remainingUnits = totalKwh;
      double previousLimit = 0.0;

      for (var slab in slabs) {
        if (remainingUnits <= 0) break;

        double currentTierRange = slab.maxUnits - previousLimit;
        if (slab.maxUnits.isInfinite || remainingUnits <= currentTierRange) {
          totalCost += remainingUnits * slab.ratePerUnit;
          break;
        } else {
          totalCost += currentTierRange * slab.ratePerUnit;
          remainingUnits -= currentTierRange;
          previousLimit = slab.maxUnits;
        }
      }
      return totalCost;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'mode': mode == TariffMode.flat ? 'flat' : 'slab',
      'flatRate': flatRate,
      'slabs': slabs.map((s) => s.toMap()).toList(),
    };
  }

  factory Tariff.fromMap(Map<String, dynamic> map) {
    final modeStr = map['mode'] as String? ?? 'flat';
    final slabsList = (map['slabs'] as List<dynamic>?)
            ?.map((s) => TariffSlab.fromMap(s as Map<String, dynamic>))
            .toList() ??
        defaultSlabs;

    return Tariff(
      mode: modeStr == 'slab' ? TariffMode.slab : TariffMode.flat,
      flatRate: (map['flatRate'] as num?)?.toDouble() ?? 8.0,
      slabs: slabsList,
    );
  }

  String toJson() => json.encode(toMap());

  factory Tariff.fromJson(String source) =>
      Tariff.fromMap(json.decode(source));
}

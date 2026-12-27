import 'dart:math' as math;

import '../core/utils/dates.dart';

class AssetYear {
  const AssetYear(this.date, this.value, this.gain);
  final DateTime date;
  final int value;
  final int gain;
}

/// Compounds the entered value by the entered yearly growth.
List<AssetYear> projectAsset(int value, double growth, DateTime from, int years) => [
      for (var y = 1; y <= years; y++)
        () {
          final v = (value * math.pow(1 + growth / 100, y)).round();
          return AssetYear(addMonths(from, 12 * y), v, v - value);
        }(),
    ];

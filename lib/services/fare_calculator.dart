import 'dart:math' as math;
import 'package:flutter/material.dart';

enum VehicleType { bike, car, truck }


extension VehicleBackend on VehicleType {
  /// Backend vehicle names are rider | car | truck.
  String get backendValue => this == VehicleType.bike ? 'rider' : name;
}

extension VehicleTypeX on VehicleType {
  String get label => switch (this) {
        VehicleType.bike => 'Bike',
        VehicleType.car => 'Car',
        VehicleType.truck => 'Truck',
      };

  IconData get icon => switch (this) {
        VehicleType.bike => Icons.two_wheeler,
        VehicleType.car => Icons.directions_car,
        VehicleType.truck => Icons.local_shipping,
      };
}

class FareRule {
  const FareRule({
    required this.base,
    required this.perKm,
    required this.perMin,
    required this.minFare,
  });
  final double base, perKm, perMin, minFare;
}

class FareCalculator {
  /// PLACEHOLDER naira rates. Tune these to your market.
  static const Map<VehicleType, FareRule> rules = {
    VehicleType.bike:  FareRule(base: 300,  perKm: 70,  perMin: 8,  minFare: 700),
    VehicleType.car:   FareRule(base: 500,  perKm: 120, perMin: 15, minFare: 1200),
    VehicleType.truck: FareRule(base: 3000, perKm: 350, perMin: 30, minFare: 8000),
  };

  /// fare = max(base + perKm*km + perMin*min, minFare) * surge,
  /// rounded to the nearest ₦50.
  static int calculate(
    VehicleType v, {
    required double km,
    required double minutes,
    double surge = 1.0,
  }) {
    final r = rules[v]!;
    final raw = r.base + r.perKm * km + r.perMin * minutes;
    final fare = math.max(raw, r.minFare) * surge;
    return ((fare / 50).round() * 50);
  }
}
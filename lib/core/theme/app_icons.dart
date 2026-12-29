import 'package:flutter/material.dart';

import '../../domain/enums.dart';

/// Icon names stored in the database resolve here.
abstract final class AppIcons {
  static const _byName = <String, IconData>{
    'food': Icons.restaurant_rounded,
    'groceries': Icons.local_grocery_store_rounded,
    'transport': Icons.directions_bus_rounded,
    'home': Icons.home_rounded,
    'bills': Icons.receipt_long_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'health': Icons.favorite_rounded,
    'entertainment': Icons.movie_rounded,
    'education': Icons.school_rounded,
    'travel': Icons.flight_rounded,
    'card': Icons.credit_card_rounded,
    'other': Icons.category_rounded,
    'salary': Icons.payments_rounded,
    'rent': Icons.vpn_key_rounded,
    'oneTime': Icons.star_rounded,
    'loan': Icons.account_balance_rounded,
    'pets': Icons.pets_rounded,
    'gift': Icons.card_giftcard_rounded,
    'fitness': Icons.fitness_center_rounded,
    'fuel': Icons.local_gas_station_rounded,
    'child': Icons.child_care_rounded,
    'phone': Icons.phone_android_rounded,
    'repair': Icons.build_rounded,
    'coffee': Icons.local_cafe_rounded,
    'subscriptions': Icons.subscriptions_rounded,
  };

  static const show = Icons.visibility_rounded, hide = Icons.visibility_off_rounded;

  static IconData named(String n) => _byName[n] ?? Icons.category_rounded;

  static const choices = [
    'pets', 'gift', 'fitness', 'fuel', 'child', 'phone', 'repair', 'coffee',
    'subscriptions', 'other', 'food', 'shopping', 'bills', 'home', 'travel',
  ];

  static IconData loan(LoanCategory c) => switch (c) {
        LoanCategory.home => Icons.home_rounded,
        LoanCategory.topUp => Icons.add_home_rounded,
        LoanCategory.car => Icons.directions_car_rounded,
        LoanCategory.education => Icons.school_rounded,
        LoanCategory.personal => Icons.person_rounded,
        LoanCategory.creditCard => Icons.credit_card_rounded,
        LoanCategory.gold => Icons.diamond_rounded,
        LoanCategory.other => Icons.account_balance_rounded,
      };

  static IconData asset(AssetType t) => switch (t) {
        AssetType.property => Icons.apartment_rounded,
        AssetType.gold => Icons.diamond_rounded,
        AssetType.fixedDeposit => Icons.savings_rounded,
        AssetType.mutualFund => Icons.pie_chart_rounded,
        AssetType.stocks => Icons.candlestick_chart_rounded,
        AssetType.vehicle => Icons.directions_car_rounded,
        AssetType.other => Icons.work_rounded,
      };

  static IconData paper(PaperKind k) => switch (k) {
        PaperKind.loan => Icons.account_balance_rounded,
        PaperKind.insurance => Icons.shield_rounded,
        PaperKind.warranty => Icons.verified_rounded,
        PaperKind.bill => Icons.receipt_long_rounded,
        PaperKind.identity => Icons.badge_rounded,
        PaperKind.other => Icons.description_rounded,
      };

  static IconData status(EmiStatus s) => switch (s) {
        EmiStatus.paid || EmiStatus.paidLate => Icons.check_rounded,
        EmiStatus.overdue => Icons.priority_high_rounded,
        EmiStatus.pending => Icons.schedule_rounded,
        EmiStatus.upcoming => Icons.event_rounded,
      };
}

import 'dart:math' as math;

import '../core/constants/app_constants.dart';

/// How much of a year's home loan payments the income tax rules count, before
/// any other claim. Rupee limits live in AppConstants.
class HomeLoanTax {
  const HomeLoanTax({
    required this.homeInterest,
    required this.topUpInterest,
    required this.principal,
    required this.letOut,
  });

  /// Paid in the year, in paise.
  final int homeInterest, topUpInterest, principal;

  /// Rented out rather than lived in.
  final bool letOut;

  bool get isEmpty => homeInterest + topUpInterest + principal == 0;
  int get interest => homeInterest + topUpInterest;

  /// A top-up for repairs has a small limit of its own inside the main one. A
  /// home that is let out has no limit on interest.
  int get interestCounted => letOut
      ? interest
      : math.min(AppConstants.taxInterestLimit,
          homeInterest + math.min(topUpInterest, AppConstants.taxRepairLimit));

  int get principalCounted => math.min(principal, AppConstants.taxPrincipalLimit);
}

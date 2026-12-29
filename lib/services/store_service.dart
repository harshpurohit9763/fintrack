import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../core/constants/app_constants.dart';

/// Something Google Play sells, with the price Google Play gives.
class ProPlan {
  const ProPlan(this.id, this.price, {this.trialDays = 0, this.raw});
  final String id, price;
  final int trialDays;
  final ProductDetails? raw;
}

enum BuyResult { bought, pending, cancelled, failed }

/// Talks to the Play Store app on the phone. FinTrack has no internet access
/// of its own: Google Play does the connecting and takes the payment.
class StoreService {
  InAppPurchase get _iap => InAppPurchase.instance;

  Future<bool> available() => _iap.isAvailable();

  /// Plans on sale, in the order of [AppConstants.proPlans].
  Future<List<ProPlan>> plans() async {
    final found = await _iap.queryProductDetails(AppConstants.proPlans.toSet());
    if (found.error != null) throw StateError(found.error!.message);
    return [
      for (final id in AppConstants.proPlans)
        ?_best(found.productDetails.where((p) => p.id == id).map(_plan))
    ];
  }

  /// Google Play lists a plan once for each offer. The free trial wins.
  static ProPlan? _best(Iterable<ProPlan> all) =>
      all.isEmpty ? null : all.reduce((a, b) => b.trialDays > a.trialDays ? b : a);

  static ProPlan _plan(ProductDetails p) {
    if (p is! GooglePlayProductDetails || p.subscriptionIndex == null) {
      return ProPlan(p.id, p.price, raw: p);
    }
    // The first phase of a trial costs nothing; the last one is the real price.
    final phases =
        p.productDetails.subscriptionOfferDetails![p.subscriptionIndex!].pricingPhases;
    final free = phases.first.priceAmountMicros == 0 ? phases.first : null;
    return ProPlan(p.id, phases.last.formattedPrice, trialDays: _days(free), raw: p);
  }

  static int _days(PricingPhaseWrapper? p) {
    if (p == null) return 0;
    var days = 0;
    for (final m in RegExp(r'(\d+)([DWMY])').allMatches(p.billingPeriod)) {
      days += int.parse(m[1]!) * switch (m[2]) { 'W' => 7, 'M' => 30, 'Y' => 365, _ => 1 };
    }
    return days * (p.billingCycleCount < 1 ? 1 : p.billingCycleCount);
  }

  final _held = <String, GooglePlayPurchaseDetails>{};

  /// Whether [id] will be charged again. Null when that is not known.
  bool? renews(String id) => _held[id]?.billingClientPurchase.isAutoRenewing;

  /// Product ids this Google account owns now. Null when Google Play cannot
  /// say, which is not the same as owning nothing.
  Future<Set<String>?> owned() async {
    _held.clear();
    final past = await _iap
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (past.error != null) return null;
    final ids = <String>{};
    for (final p in past.pastPurchases) {
      if (p.billingClientPurchase.purchaseState != PurchaseStateWrapper.purchased) continue;
      // Google refunds a purchase that is not accepted within three days.
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
      ids.add(p.productID);
      _held[p.productID] = p;
    }
    return ids;
  }

  Stream<BuyResult> get results => _iap.purchaseStream.asyncExpand((all) async* {
        for (final p in all) {
          switch (p.status) {
            case PurchaseStatus.purchased || PurchaseStatus.restored:
              yield BuyResult.bought;
            case PurchaseStatus.pending:
              yield BuyResult.pending;
            case PurchaseStatus.canceled:
              yield BuyResult.cancelled;
            case PurchaseStatus.error:
              yield BuyResult.failed;
          }
        }
      });

  /// With [replacing], the subscription held now turns into [plan] instead of
  /// a second one starting next to it.
  Future<bool> buy(ProPlan plan, {String? replacing}) {
    final p = plan.raw!;
    final old = _held[replacing];
    if (replacing != null && old == null) return Future.value(false);
    return _iap.buyNonConsumable(
        purchaseParam: p is GooglePlayProductDetails
            ? GooglePlayPurchaseParam(
                productDetails: p,
                offerToken: p.offerToken,
                changeSubscriptionParam: old == null
                    ? null
                    : ChangeSubscriptionParam(
                        oldPurchaseDetails: old,
                        // A longer plan starts at once and keeps the days
                        // already paid. A shorter one waits for them to end.
                        replacementMode: plan.id == AppConstants.proYearly
                            ? ReplacementMode.chargeFullPrice
                            : ReplacementMode.deferred))
            : PurchaseParam(productDetails: p));
  }
}

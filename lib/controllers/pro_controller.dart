import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../domain/pro_feature.dart';
import '../services/pro_memory.dart';
import '../services/store_service.dart';
import 'finance_store.dart';

enum PlansState { loading, ready, unavailable }

/// Knows whether Pro is on. In a build that sells nothing, it always is.
class ProController extends GetxController with WidgetsBindingObserver {
  ProController({this.sells = AppConstants.sells, StoreService? shop, this.memory = const ProMemory()})
      : shop = shop ?? StoreService();

  static ProController get to =>
      Get.isRegistered<ProController>() ? Get.find() : Get.put(ProController(), permanent: true);

  final bool sells;
  final StoreService shop;
  final ProMemory memory;

  /// The product that gives Pro, if any.
  final owned = RxnString();
  final plans = <ProPlan>[].obs;
  final state = PlansState.loading.obs;
  final buying = false.obs;
  StreamSubscription? _sub;

  bool get isPro => !sells || owned.value != null;

  @override
  void onInit() {
    super.onInit();
    if (!sells) return;
    WidgetsBinding.instance.addObserver(this);
    _sub = shop.results.listen(_onResult, onError: (Object e) => debugPrint('Purchase failed: $e'));
    _recall().then((_) => refreshOwned());
  }

  @override
  void onClose() {
    if (sells) WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    super.onClose();
  }

  /// A purchase can finish, or end, outside the app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) refreshOwned();
  }

  Future<void> _recall() async {
    try {
      final kept = (await memory.read() ?? '').split(' ');
      if (kept.length != 2) return;
      final since = DateTime.tryParse('${kept.last}T00:00:00Z');
      if (kept.first == AppConstants.proLifetime ||
          (since != null && daysBetween(since, today()) <= AppConstants.proGraceDays)) {
        owned.value = kept.first;
      }
    } catch (e) {
      debugPrint('Could not read what was bought: $e');
    }
  }

  /// True when Google Play answered.
  Future<bool> refreshOwned() async {
    try {
      if (!await shop.available()) return false;
      final ids = await shop.owned();
      if (ids == null) return false;
      final best = [AppConstants.proLifetime, AppConstants.proYearly, AppConstants.proMonthly]
          .firstWhereOrNull(ids.contains);
      owned.value = best;
      await memory.write(best == null ? null : '$best ${Fmt.iso(today())}');
      return true;
    } catch (e) {
      debugPrint('Google Play did not answer: $e');
      return false;
    }
  }

  Future<void> loadPlans() async {
    state.value = PlansState.loading;
    try {
      plans.assignAll(await shop.available() ? await shop.plans() : const []);
    } catch (e) {
      debugPrint('Plans not loaded: $e');
      plans.clear();
    }
    state.value = plans.isEmpty ? PlansState.unavailable : PlansState.ready;
  }

  Future<void> buy(ProPlan p) async {
    if (buying.value) return;
    buying.value = true;
    try {
      if (!await shop.buy(p)) _failed();
    } catch (e) {
      debugPrint('Could not start the purchase: $e');
      _failed();
    }
  }

  void _failed() {
    buying.value = false;
    AppOverlay.toast(AppStrings.buyFailed, tone: ToastTone.bad);
  }

  Future<void> _onResult(BuyResult r) async {
    switch (r) {
      case BuyResult.bought:
        await refreshOwned();
        final started = buying.value;
        buying.value = false;
        if (started && isPro) AppOverlay.toast(AppStrings.proOn);
      case BuyResult.pending:
        buying.value = false;
        AppOverlay.toast(AppStrings.buyPending, tone: ToastTone.info);
      case BuyResult.cancelled:
        buying.value = false;
      case BuyResult.failed:
        _failed();
    }
  }

  Future<void> restore() async {
    final answered = await refreshOwned();
    AppOverlay.toast(
        !answered
            ? AppStrings.playUnreachable
            : isPro
                ? AppStrings.proOn
                : AppStrings.nothingToRestore,
        tone: answered && isPro ? ToastTone.good : ToastTone.bad);
  }

  bool allows(ProFeature f, FinanceStore store) =>
      isPro ||
      switch (f) {
        ProFeature.loans => store.activeLoans.length < AppConstants.freeLoans,
        ProFeature.cards => store.cards.length < AppConstants.freeCards,
        _ => false,
      };
}

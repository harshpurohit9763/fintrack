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
  /// Whether the subscription goes on by itself. Null when not known.
  final renews = RxnBool();

  /// A subscription still running next to a lifetime purchase.
  final extraPlan = RxnString();
  final plans = <ProPlan>[].obs;
  final state = PlansState.loading.obs;
  final buying = false.obs;
  StreamSubscription? _sub;

  String get planLabel => !sells
      ? AppStrings.planOwn
      : owned.value == null
          ? AppStrings.planFree
          : '${AppStrings.pro}, ${AppStrings.planName(owned.value!)}';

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
      renews.value = best == null ? null : shop.renews(best);
      extraPlan.value = best != AppConstants.proLifetime
          ? null
          : ids.where((id) => id != best && shop.renews(id) != false).firstOrNull;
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
      final from = owned.value;
      final change = from != null && p.id != AppConstants.proLifetime;
      if (!await shop.buy(p, replacing: change ? from : null)) _failed();
    } catch (e) {
      debugPrint('Could not start the purchase: $e');
      _failed();
    }
  }

  /// What the user could change to from what they have.
  List<ProPlan> get choices => [
        for (final p in plans)
          if (owned.value != AppConstants.proLifetime && p.id != owned.value) p
      ];

  void _failed() {
    buying.value = false;
    AppOverlay.toast(AppStrings.buyFailed, tone: ToastTone.bad);
  }

  Future<void> _onResult(BuyResult r) async {
    switch (r) {
      case BuyResult.bought:
        final before = owned.value;
        await refreshOwned();
        final started = buying.value;
        buying.value = false;
        if (started && isPro) {
          // A shorter plan only takes over once the paid time ends.
          final waits = before == owned.value && before != null;
          AppOverlay.toast(waits ? AppStrings.changeStarted : AppStrings.proOn);
        }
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
        ProFeature.papers => store.papers.length < AppConstants.freePapers,
        ProFeature.statements => store.statements.length < AppConstants.freeStatements,
        _ => false,
      };
}

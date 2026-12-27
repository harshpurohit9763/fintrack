import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/income_split.dart';
import 'finance_store.dart';
import 'form_errors.dart';

class SplitForm extends GetxController with FormErrors {
  SplitForm(this.store, [this.editing]);
  final FinanceStore store;
  final SplitRule? editing;

  final name = TextEditingController();
  final percent = TextEditingController();
  final emis = false.obs;
  final chosen = <int>{}.obs;

  /// Rule that pays when this one goes over; [guiltFree] is the default.
  final cover = guiltFree.obs;
  static const guiltFree = 0;
  List<int> get covers => [guiltFree, for (final r in _others) r.id];
  String coverName(int id) =>
      _others.firstWhereOrNull((r) => r.id == id)?.name ?? AppStrings.guiltFreeMoney;
  bool get canGoOver => emis.value || chosen.isNotEmpty;

  late final List<SplitRule> _others =
      store.splitRules.where((r) => r.id != editing?.id).toList();

  /// What the other rules leave to give out.
  double get free => AppConstants.fullShare - SplitRule.total(_others);

  /// Money counts under one rule only, so what another rule has is not offered.
  bool get emisFree => !_others.any((r) => r.emis);
  List<Category> get options => store
      .categoriesOf(EntryKind.expense)
      .where((c) => !_others.any((r) => r.categories.contains(c.id)))
      .toList();
  bool get someTaken => _others.any((r) => !r.keptAside);

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'name': name, 'percent': percent});
    final r = editing;
    if (r == null) {
      name.addListener(_match);
      return;
    }
    name.text = r.name;
    percent.text = Fmt.number(r.percent);
    emis.value = r.emis;
    chosen.addAll(r.categories);
    cover.value = covers.contains(r.coverFrom) ? r.coverFrom! : guiltFree;
  }

  @override
  void onClose() {
    name.dispose();
    percent.dispose();
    super.onClose();
  }

  bool _picked = false;

  void toggleEmis() {
    _picked = true;
    emis.toggle();
  }

  void toggle(int id) {
    _picked = true;
    chosen.contains(id) ? chosen.remove(id) : chosen.add(id);
  }

  /// A rule called EMIs with nothing linked would set the money aside and
  /// still take the EMIs off, so the name picks its match until the user does.
  void _match() {
    if (_picked) return;
    final n = name.text.trim().toLowerCase();
    emis.value = emisFree && AppConstants.emiWords.hasMatch(n);
    chosen.assignAll({
      for (final c in options)
        if (c.name.toLowerCase() == n) c.id
    });
  }

  Future<bool> save() async {
    errors.clear();
    final n = name.text.trim(), p = Fmt.parseRate(percent.text);
    if (n.isEmpty) {
      errors['name'] = AppStrings.errName;
    } else if (_others.any((r) => r.name.toLowerCase() == n.toLowerCase())) {
      errors['name'] = AppStrings.errCategoryExists;
    }
    if (p == null || p <= 0) {
      errors['percent'] = AppStrings.errShare;
    } else if (p > free + AppConstants.shareTolerance) {
      errors['percent'] = AppStrings.errShareLeft(Fmt.rate(free));
    }
    if (errors.isNotEmpty) return false;
    final all = store.splitRules;
    final rule = SplitRule(
      id: editing?.id ?? all.fold(0, (m, r) => r.id > m ? r.id : m) + 1,
      name: n,
      percent: p!,
      emis: emis.value,
      categories: {...chosen},
      coverFrom: canGoOver && cover.value != guiltFree ? cover.value : null,
    );
    await store.repo.saveSplitRules(editing == null
        ? [...all, rule]
        : [for (final r in all) r.id == rule.id ? rule : r]);
    AppOverlay.toast(AppStrings.saved);
    return true;
  }

  Future<bool> delete() async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteRule,
        body: AppStrings.deleteRuleBody,
        action: AppStrings.delete,
        danger: true);
    if (ok) {
      final gone = editing!.id;
      await store.repo.saveSplitRules([
        for (final r in store.splitRules)
          if (r.id != gone) r.forgetRule(gone)
      ]);
    }
    return ok;
  }
}

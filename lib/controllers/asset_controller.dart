import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/asset_projection.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'finance_store.dart';
import 'form_errors.dart';

class AssetController extends GetxController {
  AssetController(this.store);
  final FinanceStore store;
  final years = AppConstants.projectionYears.obs;

  List<AssetYear> projection(Asset a) => projectAsset(a.value, a.growth, a.valuedOn, years.value);

  int get projectedTotal =>
      store.assets.fold(0, (s, a) => s + projection(a).last.value);
}

class AssetForm extends GetxController with FormErrors {
  AssetForm(this.store, [this.editing, this.draft]);
  final FormDraft? draft;
  final FinanceStore store;
  final Asset? editing;

  final name = TextEditingController();
  final value = TextEditingController();
  final growth = TextEditingController();
  final note = TextEditingController();
  final type = AssetType.property.obs;
  final valuedOn = Rxn<DateTime>();
  final loan = Rxn<LoanView>();

  bool get canLink => type.value == AssetType.property || type.value == AssetType.vehicle;

  /// A loan can sit on one asset only, or it would be taken off twice.
  /// Top-ups follow the home loan they are on.
  List<LoanView> get linkable => store.loans
      .where((l) =>
          l.loan.parentId == null &&
          !store.assets.any((a) => a.id != editing?.id && a.loanId == l.loan.id))
      .toList();

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'name': name, 'value': value, 'growth': growth});
    final a = editing;
    valuedOn.value = a?.valuedOn ?? store.now;
    if (a == null) {
      final d = draft;
      if (d == null) return;
      name.text = d.name ?? '';
      value.text = Fmt.input(d.amount);
      growth.text = d.rate == null ? '' : Fmt.number(d.rate!);
      type.value = AssetType.values.asNameMap()[d.sub] ?? AssetType.property;
      valuedOn.value = d.date == null || d.date!.isAfter(store.now) ? store.now : d.date;
      return;
    }
    name.text = a.name;
    value.text = Fmt.input(a.value);
    growth.text = Fmt.number(a.growth);
    note.text = a.note;
    type.value = a.type;
    loan.value = a.loanId == null ? null : store.loan(a.loanId!);
  }

  @override
  void onClose() {
    for (final c in [name, value, growth, note]) {
      c.dispose();
    }
    super.onClose();
  }

  Future<bool> save() async {
    errors.clear();
    final v = Fmt.parseMoney(value.text), g = Fmt.parseRate(growth.text);
    if (name.text.trim().isEmpty) errors['name'] = AppStrings.errName;
    if (v == null || v == 0) errors['value'] = AppStrings.errAmount;
    if (g == null || g > AppConstants.maxRate) errors['growth'] = AppStrings.errRate;
    if (errors.isNotEmpty) return false;
    await store.repo.saveAsset(AssetsCompanion(
      id: editing == null ? const Value.absent() : Value(editing!.id),
      name: Value(name.text.trim()),
      type: Value(type.value),
      value: Value(v!),
      valuedOn: Value(valuedOn.value!),
      growth: Value(g!),
      note: Value(note.text.trim()),
      loanId: Value(canLink ? loan.value?.loan.id : null),
    ));
    AppOverlay.toast(AppStrings.saved);
    return true;
  }

  Future<bool> delete() async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteAsset,
        body: AppStrings.deleteAssetBody(editing!.name),
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deleteAsset(editing!.id);
    return ok;
  }
}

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
  AssetForm(this.store, [this.editing]);
  final FinanceStore store;
  final Asset? editing;

  final name = TextEditingController();
  final value = TextEditingController();
  final growth = TextEditingController();
  final note = TextEditingController();
  final type = AssetType.property.obs;
  final valuedOn = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'name': name, 'value': value, 'growth': growth});
    final a = editing;
    valuedOn.value = a?.valuedOn ?? store.now;
    if (a == null) return;
    name.text = a.name;
    value.text = Fmt.input(a.value);
    growth.text = Fmt.number(a.growth);
    note.text = a.note;
    type.value = a.type;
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

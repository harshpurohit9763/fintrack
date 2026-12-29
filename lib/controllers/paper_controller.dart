import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../services/platform_service.dart';
import 'finance_store.dart';
import 'form_errors.dart';
import 'settings_controller.dart';

/// What a paper belongs to: a loan or an asset.
typedef PaperOwner = ({int? loanId, int? assetId, String name});

class PaperForm extends GetxController with FormErrors {
  PaperForm(this.settings, {this.editing, this.loanId, this.assetId});
  final SettingsController settings;
  final PaperView? editing;

  /// Where a new paper was started from.
  final int? loanId, assetId;
  FinanceStore get store => settings.store;

  final name = TextEditingController(), note = TextEditingController();
  final kind = PaperKind.warranty.obs;
  final expires = Rxn<DateTime>();
  final remind = <int>{}.obs;
  final owner = Rxn<PaperOwner>();
  final added = <PaperFile>[].obs;
  final removed = <int>{}.obs;
  final busy = false.obs;

  List<PaperOwner> get owners => [
        for (final l in store.loans) (loanId: l.loan.id, assetId: null, name: l.loan.name),
        for (final a in store.assets) (loanId: null, assetId: a.id, name: a.name),
      ];

  /// Pages already stored that stay.
  List<({int id, int paperId, bool pdf})> get kept =>
      [for (final p in editing?.pages ?? const []) if (!removed.contains(p.id)) p];

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'name': name}, choices: {'pages': added});
    final p = editing?.paper;
    remind.addAll(FinanceStore.parseDays(p?.reminderDays ?? AppConstants.defaultPaperReminders));
    final loan = p?.loanId ?? loanId, asset = p?.assetId ?? assetId;
    owner.value =
        owners.firstWhereOrNull((o) => o.loanId == loan && o.assetId == asset);
    if (p == null) {
      if (loanId != null) kind.value = PaperKind.loan;
      return;
    }
    name.text = p.name;
    note.text = p.note;
    kind.value = p.kind;
    expires.value = p.expiresOn;
  }

  @override
  void onClose() {
    name.dispose();
    note.dispose();
    super.onClose();
  }

  Future<void> photo() => _add(() async {
        final b = await settings.platform.takePhoto();
        return [if (b != null) (pdf: false, bytes: b)];
      });
  Future<void> files() => _add(settings.platform.pickPapers);

  Future<void> _add(Future<List<PaperFile>> Function() get) async {
    if (busy.value) return;
    busy.value = true;
    try {
      final more = await settings.outside(get);
      final size = [...added, ...more].fold(0, (s, f) => s + f.bytes.length);
      if (await store.repo.paperBytesTotal() + size > AppConstants.papersMostBytes) {
        AppOverlay.toast(AppStrings.papersFull, tone: ToastTone.bad);
      } else {
        added.addAll(more);
      }
    } catch (e) {
      debugPrint('Paper not read: $e');
      AppOverlay.toast(AppStrings.paperRead, tone: ToastTone.bad);
    } finally {
      busy.value = false;
    }
  }

  Future<bool> save() async {
    errors.clear();
    if (name.text.trim().isEmpty) errors['name'] = AppStrings.errName;
    if (kept.isEmpty && added.isEmpty) errors['pages'] = AppStrings.errPages;
    if (errors.isNotEmpty) return false;
    await store.repo.savePaper(
        PapersCompanion(
          id: editing == null ? const Value.absent() : Value(editing!.paper.id),
          name: Value(name.text.trim()),
          kind: Value(kind.value),
          loanId: Value(owner.value?.loanId),
          assetId: Value(owner.value?.assetId),
          expiresOn: Value(expires.value),
          reminderDays: Value(expires.value == null ? '' : FinanceStore.joinDays(remind)),
          note: Value(note.text.trim()),
        ),
        add: added,
        remove: removed);
    AppOverlay.toast(AppStrings.saved);
    return true;
  }

  Future<bool> delete() async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deletePaper,
        body: AppStrings.deletePaperBody,
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deletePaper(editing!.paper.id);
    return ok;
  }
}

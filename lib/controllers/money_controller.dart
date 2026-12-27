import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import 'finance_store.dart';
import 'form_errors.dart';

enum MoneyFilter { all, spent, received }

/// The month being viewed, plus categories and repeating entries.
class MoneyController extends GetxController {
  MoneyController(this.store) : month = store.now.monthStart.obs;
  final FinanceStore store;

  final Rx<DateTime> month;
  final filter = MoneyFilter.all.obs;
  final query = ''.obs;

  MonthSummary get summary => store.summary(month.value);
  bool get canGoNext => month.value.isBefore(store.now.monthStart);
  void shift(int by) => month.value = addMonths(month.value, by);

  List<LedgerItem> get visible {
    final q = query.value.trim().toLowerCase();
    return summary.items
        .where((i) => switch (filter.value) {
              MoneyFilter.all => true,
              MoneyFilter.spent => i.kind == EntryKind.expense,
              MoneyFilter.received => i.kind == EntryKind.income,
            })
        .where((i) =>
            q.isEmpty || i.note.toLowerCase().contains(q) || i.bucket.toLowerCase().contains(q))
        .toList();
  }

  /// Six months of (label, in, out), oldest first.
  List<(String, int, int)> get trend => [
        for (var i = 5; i >= 0; i--)
          () {
            final s = store.summary(addMonths(month.value, -i));
            return (Fmt.monthShort(s.month), s.income, s.out);
          }()
      ];

  Future<void> settle(Recurring r, {required bool record}) async {
    final next = addMonths(r.nextDate, 1, anchorDay: r.day);
    await store.repo.settleRecurring(r, next, record: record);
    if (record) AppOverlay.toast(AppStrings.saved);
  }

  Future<void> stopRecurring(Recurring r) async {
    if (await AppOverlay.confirm(
        title: AppStrings.stopRepeat,
        body: AppStrings.stopRepeatBody,
        action: AppStrings.stop,
        danger: true)) {
      await store.repo.deleteRecurring(r.id);
    }
  }

  /// Returns an error, or null when saved.
  Future<String?> saveCategory(Category? c, String name, String icon) async {
    final n = name.trim();
    if (n.isEmpty) return AppStrings.errName;
    if (n.toLowerCase() == AppStrings.emiBucket.toLowerCase() ||
        store.categories.any((x) => x.id != c?.id && x.name.toLowerCase() == n.toLowerCase())) {
      return AppStrings.errCategoryExists;
    }
    c == null
        ? await store.repo.addCategory(n, icon)
        : await store.repo.editCategory(c.id, n, icon);
    AppOverlay.toast(AppStrings.saved);
    return null;
  }

  Future<void> deleteCategory(Category c) async {
    final others =
        store.categoriesOf(EntryKind.expense).where((x) => x.id != c.id).toList();
    final to = await AppOverlay.pick<Category>(
        title: AppStrings.moveEntriesTo(c.name), options: others, label: (x) => x.name);
    if (to == null) return;
    await store.repo.deleteCategory(c.id, to.id);
    AppOverlay.toast(AppStrings.categoryDeleted(to.name));
  }

  Future<void> setBudget(Category c, int? paise) =>
      store.repo.setBudget(c.id, paise == 0 ? null : paise);
}

class EntryForm extends GetxController with FormErrors {
  EntryForm(this.store, {this.editing, EntryKind? kind})
      : kind = (editing?.kind ?? kind ?? EntryKind.expense).obs;
  final FinanceStore store;
  final Entry? editing;

  final amount = TextEditingController();
  final note = TextEditingController();
  final Rx<EntryKind> kind;
  final category = Rxn<Category>();
  final date = Rxn<DateTime>();
  final mode = Rxn<PaymentMode>();
  final repeat = false.obs;

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'amount': amount}, choices: {'category': category});
    final e = editing;
    date.value = e?.date ?? store.now;
    if (e == null) return;
    amount.text = Fmt.input(e.amount);
    note.text = e.note;
    category.value = store.category(e.categoryId);
    mode.value = e.mode;
  }

  @override
  void onClose() {
    amount.dispose();
    note.dispose();
    super.onClose();
  }

  void setKind(EntryKind k) {
    if (k == kind.value) return;
    kind.value = k;
    category.value = null;
  }

  Future<bool> save() async {
    errors.clear();
    final a = Fmt.parseMoney(amount.text);
    if (a == null || a == 0) errors['amount'] = AppStrings.errAmount;
    if (category.value == null) errors['category'] = AppStrings.errCategory;
    if (errors.isNotEmpty) return false;
    final d = date.value!;
    await store.repo.saveEntry(EntriesCompanion(
      id: editing == null ? const Value.absent() : Value(editing!.id),
      kind: Value(kind.value),
      amount: Value(a!),
      categoryId: Value(category.value!.id),
      date: Value(d),
      note: Value(note.text.trim()),
      mode: Value(kind.value == EntryKind.expense ? mode.value : null),
    ));
    if (repeat.value && editing == null) {
      await store.repo.addRecurring(RecurringsCompanion.insert(
        kind: kind.value,
        amount: a,
        categoryId: category.value!.id,
        note: note.text.trim(),
        mode: Value(kind.value == EntryKind.expense ? mode.value : null),
        day: d.day,
        nextDate: addMonths(d, 1),
      ));
    }
    AppOverlay.toast(AppStrings.saved);
    return true;
  }

  Future<bool> delete() async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteEntry,
        body: AppStrings.deleteEntryBody,
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deleteEntry(editing!.id);
    return ok;
  }
}

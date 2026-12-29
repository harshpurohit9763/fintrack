import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'card_controller.dart';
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

  /// Records or skips one occurrence. Returns false if the user backed out.
  Future<bool> settle(Recurring r,
      {required bool record, int? amount, DateTime? date, bool keepAmount = false}) async {
    if (record &&
        !await confirmNew(store,
            kind: r.kind,
            amount: amount ?? r.amount,
            categoryId: r.categoryId,
            date: date ?? r.nextDate,
            withinDays: AppConstants.duplicateWindowDays)) {
      return false;
    }
    await store.repo.settleRecurring(r, FinanceStore.nextAfter(r, r.nextDate),
        record: record, amount: amount, date: date, keepAmount: keepAmount);
    if (record) AppOverlay.toast(AppStrings.saved);
    return true;
  }

  /// Asks before saving something that looks already recorded.
  static Future<bool> confirmNew(FinanceStore store,
      {required EntryKind kind,
      required int amount,
      required int categoryId,
      required DateTime date,
      int withinDays = 0,
      int? exceptId,
      bool private = false}) async {
    final d = store.findDuplicate(
        kind: kind,
        amount: amount,
        categoryId: categoryId,
        date: date,
        withinDays: withinDays,
        exceptId: exceptId);
    if (d == null) return true;
    return AppOverlay.confirm(
        title: AppStrings.duplicateTitle,
        body: private
            ? AppStrings.duplicatePrivate
            : d.isLoan
                ? AppStrings.duplicateEmi(d.note)
                : AppStrings.duplicateBody(d.note.isEmpty ? d.bucket : d.note,
                    Fmt.exact(d.amount), Fmt.dayShort(d.date)),
        action: AppStrings.addAnyway);
  }

  /// Turns expected income into a real entry. False if the user backed out.
  Future<bool> receive(ExpectedIncome e, int amount, DateTime date) async {
    if (!await confirmNew(store,
        kind: EntryKind.income,
        amount: amount,
        categoryId: e.categoryId,
        date: date,
        withinDays: AppConstants.duplicateWindowDays)) {
      return false;
    }
    await store.repo.receiveExpected(e, amount, date);
    AppOverlay.toast(AppStrings.incomeAdded);
    return true;
  }

  Future<void> moveExpected(ExpectedIncome e) async {
    final d = await AppOverlay.date(
        title: AppStrings.newExpectedDate,
        initial: e.date.isBefore(store.now) ? store.now : e.date,
        first: store.now,
        last: addMonths(store.now, AppConstants.expectedMonthsAhead));
    if (d == null) return;
    await store.repo
        .saveExpected(ExpectedIncomesCompanion(id: Value(e.id), date: Value(d)));
    AppOverlay.toast(AppStrings.movedTo(Fmt.day(d)));
  }

  Future<bool> stopRecurring(Recurring r) async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.stopRepeat,
        body: AppStrings.stopRepeatBody,
        action: AppStrings.stop,
        danger: true);
    if (ok) await store.repo.deleteRecurring(r.id);
    return ok;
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
  EntryForm(this.store,
      {this.editing, this.expecting, EntryKind? kind, this.private = false, bool later = false, this.draft})
      : kind = (editing?.kind ?? (expecting != null ? EntryKind.income : kind) ?? EntryKind.expense)
            .obs,
        later = (expecting != null || later).obs;
  final FinanceStore store;
  final Entry? editing;

  /// What was said in chat.
  final FormDraft? draft;

  /// Expected income being changed.
  final ExpectedIncome? expecting;

  /// Income that has not come yet.
  final RxBool later;

  /// The app is locked: shows nothing of what is already recorded.
  final bool private;

  final amount = TextEditingController();
  final note = TextEditingController();
  final Rx<EntryKind> kind;
  final category = Rxn<Category>();
  final date = Rxn<DateTime>();
  final mode = Rxn<PaymentMode>();
  final card = Rxn<CardView>();
  final property = Rxn<Asset>();
  final repeat = false.obs;

  /// The pop-up form keeps date and payment folded away until asked.
  final more = false.obs;
  final every = 1.obs;
  final varies = false.obs;

  /// For a repeating bill: when it was made, and the next date if it is not
  /// simply one interval after this payment.
  final billedOn = Rxn<DateTime>();
  final chosenNext = Rxn<DateTime>();
  DateTime get nextOn => chosenNext.value ?? addMonths(date.value!, every.value);
  final reminders = <int>{...FinanceStore.parseDays(AppConstants.defaultBillReminders)}.obs;

  /// Earlier entries whose description starts like the one being typed.
  final suggestions = <Entry>[].obs;
  bool _choseCategory = false, _choseMode = false;

  bool get isExpense => kind.value == EntryKind.expense;
  bool get needsCard =>
      isExpense && mode.value == PaymentMode.creditCard && store.cards.isNotEmpty;
  bool get isLater => !isExpense && later.value;

  /// One-time and expected income happen once.
  bool get canRepeat =>
      editing == null && !isLater && !store.isOneTime(category.value);
  bool get repeats => repeat.value && canRepeat;
  bool get needsProperty => !isLater && store.isRent(category.value) && store.properties.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    watchFields(
        text: {'amount': amount}, choices: {'category': category, 'card': card, 'mode': mode});
    final e = editing, x = expecting;
    date.value = e?.date ?? x?.date ?? store.now;
    if (x != null) {
      amount.text = Fmt.input(x.amount);
      note.text = x.note;
      category.value = store.category(x.categoryId);
      return;
    }
    if (e == null) {
      if (!private) note.addListener(_suggest);
      _fromDraft();
      return;
    }
    card.value = store.card(e.cardId);
    property.value = store.asset(e.assetId);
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

  void _fromDraft() {
    final d = draft, c = store.category(d?.refId ?? -1);
    if (d == null) return;
    amount.text = Fmt.input(d.amount);
    note.text = d.name ?? '';
    if (d.date != null && (isLater || !d.date!.isAfter(store.now))) date.value = d.date;
    if (c != null) pickCategory(c);
    if (d.every != null) {
      repeat.value = true;
      every.value = d.every!;
      varies.value = false;
    }
  }

  void setKind(EntryKind k) {
    if (k == kind.value) return;
    kind.value = k;
    if (!isLater && date.value!.isAfter(store.now)) date.value = store.now;
    category.value = null;
  }

  void setLater(bool v) {
    later.value = v;
    // Real income cannot be dated ahead.
    if (!v && date.value!.isAfter(store.now)) date.value = store.now;
  }

  void pickCategory(Category c) {
    _choseCategory = true;
    _setCategory(c);
  }

  void _setCategory(Category c) {
    category.value = c;
    varies.value = store.isBills(c);
    final homes = store.properties;
    property.value = store.isRent(c) ? property.value ?? homes.firstWhereOrNull((_) => homes.length == 1) : null;
  }

  void pickMode(PaymentMode m) {
    _choseMode = true;
    _setMode(m);
  }

  void _setMode(PaymentMode? m, [int? cardId]) {
    mode.value = m;
    card.value = m != PaymentMode.creditCard
        ? null
        : store.card(cardId) ?? (store.cards.length == 1 ? store.cards.first : null);
  }

  void _suggest() {
    final q = note.text.trim().toLowerCase();
    if (q.isEmpty) {
      suggestions.clear();
      return;
    }
    final found = <String, Entry>{};
    for (final e in store.entries) {
      final n = e.note.toLowerCase();
      if (e.kind == kind.value && n.startsWith(q)) found.putIfAbsent(n, () => e);
    }
    final same = found.remove(q);
    suggestions.assignAll(found.values.take(AppConstants.suggestionCount));
    if (same != null) _fill(same);
  }

  /// Takes category and payment from an earlier entry, but never over a
  /// choice already made by hand.
  void _fill(Entry e) {
    final c = store.category(e.categoryId);
    if (!_choseCategory && c != null) {
      _setCategory(c);
      if (store.isRent(c)) property.value = store.asset(e.assetId) ?? property.value;
    }
    if (!_choseMode && isExpense) _setMode(e.mode, e.cardId);
  }

  void useSuggestion(Entry e) {
    note.value = TextEditingValue(
        text: e.note, selection: TextSelection.collapsed(offset: e.note.length));
  }

  void toggleReminder(int d) => reminders.contains(d) ? reminders.remove(d) : reminders.add(d);

  /// Null when backed out, true when it was saved as a card bill payment.
  Future<bool?> _asCardBill(int amount) async {
    if (editing != null ||
        store.cards.isEmpty ||
        !store.isCardCategory(category.value) ||
        mode.value == PaymentMode.creditCard) {
      return false;
    }
    final bill = await AppOverlay.pick<bool>(
        title: AppStrings.isCardBill,
        options: const [true, false],
        label: (b) => b ? AppStrings.yesCardBill : AppStrings.noCardBill);
    if (bill != true) return bill;
    final c = store.cards.length == 1
        ? store.cards.first
        : await AppOverlay.pick<CardView>(
            title: AppStrings.whichCard, options: store.cards, label: (c) => c.card.name);
    if (c == null) return null;
    return await CardController(store).pay(c, amount, date.value!) ? true : null;
  }

  Future<bool> save() async {
    errors.clear();
    final a = Fmt.parseMoney(amount.text);
    if (a == null || a == 0) errors['amount'] = AppStrings.errAmount;
    if (category.value == null) errors['category'] = AppStrings.errCategory;
    final keepsNoCard = editing != null &&
        editing!.mode == PaymentMode.creditCard &&
        editing!.cardId == null;
    if (needsCard && card.value == null && !keepsNoCard) errors['card'] = AppStrings.errCategory;
    if (errors.isNotEmpty) return false;
    if (isLater) {
      await store.repo.saveExpected(ExpectedIncomesCompanion(
        id: expecting == null ? const Value.absent() : Value(expecting!.id),
        amount: Value(a!),
        categoryId: Value(category.value!.id),
        note: Value(note.text.trim()),
        date: Value(date.value!),
      ));
      AppOverlay.toast(AppStrings.saved);
      return true;
    }
    final d = date.value!, old = editing;
    final bill = await _asCardBill(a!);
    if (bill != false) return bill ?? false;
    final changed = old == null ||
        old.amount != a ||
        old.categoryId != category.value!.id ||
        old.date != d;
    if (changed &&
        !await MoneyController.confirmNew(store,
            kind: kind.value,
            amount: a,
            categoryId: category.value!.id,
            date: d,
            exceptId: old?.id,
            private: private)) {
      return false;
    }
    final cardId = Value(isExpense ? card.value?.card.id : null);
    final assetId = Value(store.isRent(category.value) ? property.value?.id : null);
    final entry = EntriesCompanion(
      id: editing == null ? const Value.absent() : Value(editing!.id),
      kind: Value(kind.value),
      amount: Value(a),
      categoryId: Value(category.value!.id),
      date: Value(d),
      note: Value(note.text.trim()),
      mode: Value(isExpense ? mode.value : null),
      cardId: cardId,
      assetId: assetId,
    );
    if (repeats) {
      await store.repo.saveRepeating(
          entry,
          RecurringsCompanion.insert(
            kind: kind.value,
            amount: a,
            categoryId: category.value!.id,
            note: note.text.trim(),
            mode: Value(isExpense ? mode.value : null),
            day: (chosenNext.value ?? d).day,
            nextDate: nextOn,
            billedOn: Value(isExpense ? billedOn.value : null),
            cardId: cardId,
            assetId: assetId,
            reminderDays: Value(isExpense ? FinanceStore.joinDays(reminders) : ''),
            everyMonths: Value(every.value),
            varies: Value(varies.value),
          ));
    } else {
      await store.repo.saveEntry(entry);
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
    if (ok) {
      expecting != null
          ? await store.repo.deleteExpected(expecting!.id)
          : await store.repo.deleteEntry(editing!.id);
    }
    return ok;
  }
}

/// Changes a repeating entry from its next date on, or adds a bill that has
/// not come yet.
class RecurringForm extends GetxController with FormErrors {
  RecurringForm(this.store, [this.r, this.draft]);
  final FormDraft? draft;
  final FinanceStore store;
  final Recurring? r;

  late final amount = TextEditingController(text: Fmt.input(r?.amount ?? draft?.amount));
  late final note = TextEditingController(text: r?.note ?? draft?.name);
  late final next = Rxn<DateTime>(r?.nextDate ?? draft?.next);
  late final lastPaid = Rxn<DateTime>(r == null ? draft?.date : store.lastPaid(r!));
  late final billedOn = Rxn<DateTime>(r?.billedOn);
  late final every = (r?.everyMonths ?? draft?.every ?? 1).obs;

  /// Keeps the 31st in mind where the next month is shorter.
  int? _anchor;
  late final varies = (r?.varies ?? true).obs;
  late final category = Rxn<Category>(r == null
      ? store.category(draft?.refId ?? -1) ?? store.categories.firstWhereOrNull(store.isBills)
      : store.category(r!.categoryId));
  late final mode = Rxn<PaymentMode>(r?.mode);
  late final card = Rxn<CardView>(store.card(r?.cardId));
  late final reminders = <int>{
    ...FinanceStore.parseDays(r?.reminderDays ?? AppConstants.defaultBillReminders)
  }.obs;

  bool get isExpense => r == null || r!.kind == EntryKind.expense;
  bool get needsCard => mode.value == PaymentMode.creditCard && store.cards.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    watchFields(
        text: {'amount': amount, 'note': note},
        choices: {'next': next, 'category': category, 'card': card, 'mode': mode});
    if (r == null && next.value == null) _workOutNext();
    if (r == null && next.value != null) _anchor ??= next.value!.day;
  }

  @override
  void onClose() {
    amount.dispose();
    note.dispose();
    super.onClose();
  }

  void setEvery(int n) {
    every.value = n;
    if (r == null) _workOutNext();
  }

  void setLastPaid(DateTime d) {
    lastPaid.value = d;
    _workOutNext();
  }

  void setBilledOn(DateTime d) {
    billedOn.value = d;
    _workOutNext();
  }

  void setNext(DateTime d) {
    next.value = d;
    _anchor = d.day;
  }

  /// One interval after the last payment, or after the bill without one.
  void _workOutNext() {
    final from = lastPaid.value ?? billedOn.value;
    if (from == null) return;
    next.value = addMonths(from, every.value);
    _anchor = from.day;
  }

  void toggleReminder(int d) => reminders.contains(d) ? reminders.remove(d) : reminders.add(d);

  void pickMode(PaymentMode m) {
    mode.value = m;
    card.value = needsCard && store.cards.length == 1 ? store.cards.first : null;
  }

  Future<bool> save() async {
    errors.clear();
    final a = Fmt.parseMoney(amount.text), n = note.text.trim(), old = r;
    if (a == null || a == 0) errors['amount'] = AppStrings.errAmount;
    if (next.value == null) errors['next'] = AppStrings.errDate;
    if (category.value == null) errors['category'] = AppStrings.errCategory;
    if (old == null) {
      if (n.isEmpty) {
        errors['note'] = AppStrings.errName;
      } else if (store.recurrings.any((x) => x.note.toLowerCase() == n.toLowerCase())) {
        errors['note'] = AppStrings.errCategoryExists;
      }
    }
    if (needsCard && card.value == null && old?.mode != PaymentMode.creditCard) {
      errors['card'] = AppStrings.errCategory;
    }
    if (errors.isNotEmpty) return false;
    final c = RecurringsCompanion(
      amount: Value(a!),
      note: Value(n),
      nextDate: Value(next.value!),
      day: Value(next.value == old?.nextDate ? old!.day : _anchor ?? next.value!.day),
      lastPaid: lastPaid.value == (old == null ? null : store.lastPaid(old))
          ? const Value.absent()
          : Value(lastPaid.value),
      billedOn: Value(billedOn.value),
      reminderDays: Value(FinanceStore.joinDays(reminders)),
      everyMonths: Value(every.value),
      varies: Value(varies.value),
      mode: Value(mode.value),
      cardId: Value(card.value?.card.id),
    );
    old == null
        ? await store.repo.addRecurring(c.copyWith(
            kind: const Value(EntryKind.expense), categoryId: Value(category.value!.id)))
        : await store.repo.editRecurring(old.id, c);
    AppOverlay.toast(AppStrings.saved);
    return true;
  }
}

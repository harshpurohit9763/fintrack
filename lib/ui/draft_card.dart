import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/draft_controller.dart';
import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/entry_draft.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'form_parts.dart';

/// One entry read from a message, for the user to check, change or remove.
class DraftCard extends StatelessWidget {
  const DraftCard(this.chat, this.m, this.index, this.d, {super.key});
  final ChatController chat;
  final ChatMessage m;
  final int index;
  final EntryDraft d;

  @override
  Widget build(BuildContext context) {
    final store = chat.store, c = context.c;
    final category = store.category(d.categoryId ?? -1);
    final loan = store.loan(d.loanId ?? -1), card = store.card(d.cardId);
    final emi = d.isOpen ? chat.parser.openEmi(d) : null;
    final twin = d.isOpen ? chat.twin(d) : null;
    final ready = !d.isOpen || chat.parser.isComplete(d);
    final (icon, title, where) = switch (d.kind) {
      DraftKind.emi => (
          Icons.account_balance_rounded,
          loan?.loan.name ?? AppStrings.whichLoan,
          AppStrings.emi
        ),
      DraftKind.cardBill => (
          Icons.credit_card_rounded,
          card?.card.name ?? AppStrings.card,
          AppStrings.cardBillFor
        ),
      _ => (
          AppIcons.named(category?.icon ?? ''),
          d.note.isEmpty ? category?.name ?? AppStrings.category : d.note,
          d.note.isEmpty ? AppStrings.kind(d.direction) : category?.name ?? '',
        ),
    };
    final mode = d.mode == PaymentMode.creditCard && card != null
        ? card.card.name
        : d.mode == null
            ? null
            : AppStrings.mode(d.mode!);
    void edit() => openDraftSheet(store, d, (x) => chat.changeDraft(m, index, x),
        (k) => chat.toForm(m, index, k));
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.sm),
      child: Opacity(
        opacity: d.state == DraftState.removed ? 0.5 : 1,
        child: Neu(
          padding: AppDimens.cardTight,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ListRow(
              icon: icon,
              title: title,
              subtitle: [where, Fmt.day(d.date), ?mode].where((s) => s.isNotEmpty).join(', '),
              trailing: MoneyText(
                  '${d.direction == EntryKind.income ? '+' : '−'}${Fmt.exact(d.amount)}',
                  d.direction),
              onTap: d.isOpen ? edit : null,
            ),
            if (emi != null)
              Text(
                  [
                    AppStrings.marksEmi(emi.number, Fmt.day(emi.due)),
                    if (emi.emi != d.amount) AppStrings.emiDiffers(Fmt.money(emi.emi)),
                  ].join(' '),
                  style: context.t.caption),
            if (d.isOpen && d.kind == DraftKind.cardBill)
              Text(AppStrings.notSpending, style: context.t.caption),
            if (!ready)
              Text(
                  d.kind == DraftKind.emi && loan != null && emi == null
                      ? AppStrings.noOpenEmi
                      : AppStrings.needsChoice,
                  style: context.t.caption.copyWith(color: c.overdue)),
            if (twin != null)
              Text(AppStrings.looksAdded, style: context.t.caption.copyWith(color: c.pending)),
            const SizedBox(height: AppDimens.xs),
            if (d.isOpen)
              Row(children: [
                AppIconButton(
                    icon: Icons.close_rounded,
                    label: AppStrings.remove,
                    onTap: () => chat.removeDraft(m, index)),
                const SizedBox(width: AppDimens.sm),
                AppIconButton(icon: Icons.edit_rounded, label: AppStrings.edit, onTap: edit),
                const SizedBox(width: AppDimens.sm),
                Expanded(
                    child: AppButton(
                        label: AppStrings.correctOne,
                        icon: Icons.check_rounded,
                        kind: ButtonKind.soft,
                        onTap: ready ? () => chat.addDraft(m, index) : edit)),
              ])
            else
              Align(
                alignment: Alignment.centerLeft,
                child: d.state == DraftState.added
                    ? Tag(AppStrings.added, c.paid, icon: Icons.check_rounded)
                    : Tag(AppStrings.notAdded, c.inkFaint, icon: Icons.close_rounded),
              ),
          ]),
        ),
      ),
    );
  }
}

Future<void> openDraftSheet(
        FinanceStore store, EntryDraft d, ValueChanged<EntryDraft> onSaved,
        ValueChanged<FormKind> onOther) =>
    AppOverlay.sheet(
      title: AppStrings.editDraft,
      child: GetBuilder<DraftForm>(
        init: DraftForm(store, d),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FieldShell(
              label: AppStrings.cardType,
              child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                for (final k in f.kinds)
                  AppChoiceChip(
                      label: switch (k) {
                        DraftKind.expense => AppStrings.expense,
                        DraftKind.income => AppStrings.income,
                        DraftKind.emi => AppStrings.emi,
                        DraftKind.cardBill => AppStrings.cardBillEntry,
                      },
                      selected: f.kind.value == k,
                      onTap: () => f.setKind(k)),
              ]),
            ),
            AppField(
                label: AppStrings.amount, controller: f.amount, money: true, error: e['amount']),
            if (f.isEntry) ...[
              AppField(
                  label: AppStrings.description, controller: f.note, hint: AppStrings.optional),
              AppSelect<Category>(
                  label: f.isExpense ? AppStrings.category : AppStrings.incomeType,
                  value: f.category.value,
                  options: store
                      .categoriesOf(f.isExpense ? EntryKind.expense : EntryKind.income),
                  text: (c) => c.name,
                  icon: (c) => AppIcons.named(c.icon),
                  error: e['category'],
                  onChanged: (c) => f.category.value = c),
            ],
            if (f.kind.value == DraftKind.emi)
              AppSelect<LoanView>(
                  label: AppStrings.whichLoan,
                  value: f.loan.value,
                  options: store.activeLoans,
                  text: (l) => l.loan.name,
                  error: e['loan'],
                  onChanged: (l) => f.loan.value = l),
            AppDateField(
                label: AppStrings.date,
                value: f.date.value,
                first: addMonths(store.now, -AppConstants.maxTenureMonths),
                last: store.now,
                onChanged: (v) => f.date.value = v),
            if (f.isExpense)
              AppSelect<PaymentMode>(
                  label: AppStrings.paidBy,
                  value: f.mode.value,
                  options: PaymentMode.values,
                  text: AppStrings.mode,
                  hint: AppStrings.optional,
                  onChanged: f.setMode),
            if (f.needsCard)
              AppSelect<CardView>(
                  label: AppStrings.card,
                  value: f.card.value,
                  options: store.cards,
                  text: (c) => c.card.name,
                  error: e['card'],
                  onChanged: (c) => f.card.value = c),
            FormButtons(save: () async {
              final r = f.result();
              if (r != null) onSaved(r);
              return r != null;
            }),
            const SizedBox(height: AppDimens.lg),
            FieldShell(
              label: AppStrings.somethingElse,
              child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                for (final k in const [FormKind.loan, FormKind.asset, FormKind.bill, FormKind.iou])
                  AppChoiceChip(
                      label: AppStrings.formTitle(k),
                      selected: false,
                      onTap: () {
                        Get.back();
                        onOther(k);
                      }),
              ]),
            ),
          ]);
        }),
      ),
    );

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/finance_store.dart';
import '../controllers/rule_plan_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/entry_draft.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import '../domain/income_split.dart';
import 'assets_tab.dart';
import 'cards_page.dart';
import 'entry_sheet.dart';
import 'form_parts.dart';
import 'iou_page.dart';
import 'loan_event_sheet.dart';
import 'loan_form_page.dart';
import 'recurring_sheet.dart';

T? _byName<T extends Enum>(List<T> all, String? name) => all.asNameMap()[name];

/// Opens the form a chat message asked for, filled in with what it said.
Future<void> openChatForm(ChatController chat, ChatMessage m, int i) async {
  final d = m.extra.forms[i], store = chat.store;
  if (!d.isOpen) return;
  void saved() => chat.closeForm(m, i, DraftState.added);
  switch (d.kind) {
    case FormKind.loan:
      await Get.to(() => LoanFormPage(draft: d, onSaved: saved));
    case FormKind.asset:
      await openAssetSheet(null, d, saved);
    case FormKind.bill:
      await openRecurringSheet(null, d, saved);
    case FormKind.iou:
      await openIouForm(null, d, saved);
    case FormKind.card:
      await openCardSheet(null, d, saved);
    case FormKind.entry:
      await openEntrySheet(
          kind: _byName(EntryKind.values, d.sub), later: d.later, draft: d, onDone: saved);
    case FormKind.prepay || FormKind.rate:
      final loans = store.activeLoans;
      final v = store.loan(d.refId ?? -1) ??
          (loans.length < 2
              ? loans.firstOrNull
              : await AppOverlay.pick<LoanView>(
                  title: AppStrings.whichLoan, options: loans, label: (l) => l.loan.name));
      if (v == null) return;
      await openLoanEventSheet(
          v, d.kind == FormKind.rate ? LoanEventType.rateChange : LoanEventType.prepayment,
          amount: d.amount,
          rate: d.rate,
          on: d.date,
          every: d.every,
          repeating: d.every != null,
          onSaved: saved);
    case FormKind.rules:
      await _openRules(chat, m, i);
  }
}

/// A form read from a message: what was understood, and the way in.
class FormCard extends StatelessWidget {
  const FormCard(this.chat, this.m, this.index, this.d, {super.key});
  final ChatController chat;
  final ChatMessage m;
  final int index;
  final FormDraft d;

  @override
  Widget build(BuildContext context) {
    final c = context.c, rules = d.kind == FormKind.rules;
    void open() => openChatForm(chat, m, index);
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.sm),
      child: Opacity(
        opacity: d.state == DraftState.removed ? 0.5 : 1,
        child: Neu(
          padding: AppDimens.cardTight,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ListRow(
                icon: _icon,
                title: AppStrings.formTitle(d.kind),
                subtitle: rules ? null : _name,
                onTap: d.isOpen ? open : null),
            for (final (label, value) in rules ? _shares : _facts) Fact(label, value),
            if (rules && d.isOpen && chat.store.splitRules.isNotEmpty)
              Text(AppStrings.replacesRules(chat.store.splitRules.length),
                  style: context.t.caption.copyWith(color: c.pending)),
            const SizedBox(height: AppDimens.sm),
            if (d.isOpen)
              Row(children: [
                AppIconButton(
                    icon: Icons.close_rounded,
                    label: AppStrings.remove,
                    onTap: () => chat.closeForm(m, index, DraftState.removed)),
                const SizedBox(width: AppDimens.sm),
                if (rules) ...[
                  AppIconButton(icon: Icons.edit_rounded, label: AppStrings.edit, onTap: open),
                  const SizedBox(width: AppDimens.sm),
                ],
                Expanded(
                    child: AppButton(
                        label: rules ? AppStrings.useRules : AppStrings.openForm,
                        onTap: rules ? () => chat.useRules(m, index) : open)),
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

  IconData get _icon => switch (d.kind) {
        FormKind.loan =>
          AppIcons.loan(_byName(LoanCategory.values, d.sub) ?? LoanCategory.other),
        FormKind.asset => AppIcons.asset(_byName(AssetType.values, d.sub) ?? AssetType.other),
        FormKind.bill => Icons.receipt_long_rounded,
        FormKind.iou => Icons.people_alt_rounded,
        FormKind.card => Icons.credit_card_rounded,
        FormKind.entry => Icons.edit_note_rounded,
        FormKind.prepay => Icons.fast_forward_rounded,
        FormKind.rate => Icons.percent_rounded,
        FormKind.rules => Icons.pie_chart_rounded,
      };

  String? get _name => switch (d.kind) {
        FormKind.loan =>
          _byName(LoanCategory.values, d.sub) == null
              ? null
              : AppStrings.loanCategory(_byName(LoanCategory.values, d.sub)!),
        FormKind.iou => AppStrings.iouKind(_byName(IouKind.values, d.sub) ?? IouKind.lent),
        FormKind.entry => AppStrings.kind(_byName(EntryKind.values, d.sub) ?? EntryKind.expense),
        FormKind.prepay || FormKind.rate => chat.store.loan(d.refId ?? -1)?.loan.name,
        _ => d.name,
      };

  List<(String, String)> get _shares => [
        for (final r in SplitRule.decode(d.rules))
          (
            '${r.name}, ${Fmt.rate(r.percent)}',
            Fmt.money((d.amount! * r.percent / 100).round())
          ),
        (
          '${AppStrings.guiltFreeMoney}, ${Fmt.rate(100 - SplitRule.total(SplitRule.decode(d.rules)))}',
          Fmt.money((d.amount! * (100 - SplitRule.total(SplitRule.decode(d.rules))) / 100).round())
        ),
      ];

  List<(String, String)> get _facts {
    final loan = d.kind == FormKind.loan;
    return [
      if (d.party != null) (loan ? AppStrings.lender : AppStrings.person, d.party!),
      if (d.amount != null) (AppStrings.amount, Fmt.exact(d.amount!)),
      if (d.rate != null)
        (d.kind == FormKind.asset ? AppStrings.growth : AppStrings.roi, Fmt.rate(d.rate!)),
      if (d.months != null) (AppStrings.tenure, Fmt.months(d.months!)),
      if (d.emi != null) (AppStrings.emi, Fmt.money(d.emi!)),
      if (d.every != null) (AppStrings.howOften, AppStrings.every(d.every!)),
      if (d.date != null)
        (loan ? AppStrings.startedOn : AppStrings.date, Fmt.day(d.date!)),
      if (d.next != null)
        (
          switch (d.kind) {
            FormKind.loan => AppStrings.firstEmiOn,
            FormKind.iou => d.sub == IouKind.borrowed.name ? AppStrings.repayBy : AppStrings.expectedBy,
            _ => AppStrings.nextOn,
          },
          Fmt.day(d.next!)
        ),
      if (d.day != null) (AppStrings.statementDay, '${d.day}'),
      if (d.dueDay != null) (AppStrings.dueDay, '${d.dueDay}'),
    ];
  }
}

Future<void> _openRules(ChatController chat, ChatMessage m, int i) {
  final d = m.extra.forms[i];
  return AppOverlay.sheet(
    title: AppStrings.changeShares,
    child: GetBuilder<RulePlanForm>(
      init: RulePlanForm(SplitRule.decode(d.rules)),
      global: false,
      builder: (f) => Obx(() =>
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (n, r) in f.rules.indexed)
              AppField(
                  label: r.name,
                  controller: f.shares[n],
                  decimal: true,
                  suffix: AppStrings.percentOfIncome,
                  error: f.errors['$n'],
                  onChanged: (_) => f.changed()),
            Fact(AppStrings.guiltFreeMoney, Fmt.rate(f.left.value), strong: true),
            const SizedBox(height: AppDimens.md),
            FormButtons(save: () async {
              final r = f.result();
              if (r != null) await chat.changeRules(m, i, r);
              return r != null;
            }),
          ])),
    ),
  );
}

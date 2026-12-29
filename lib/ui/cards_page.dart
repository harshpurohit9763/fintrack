import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/card_controller.dart';
import '../controllers/finance_store.dart';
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
import '../domain/form_draft.dart';
import '../domain/pro_feature.dart';
import 'entry_sheet.dart';
import 'form_parts.dart';
import 'pro_page.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      return AppPage(
        title: AppStrings.cards,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded,
              label: AppStrings.addCard,
              primary: true,
              onTap: () => openCardSheet()),
        ],
        children: [
          if (store.cards.isEmpty)
            EmptyState(
                icon: Icons.credit_card_rounded,
                title: AppStrings.noCards,
                body: AppStrings.noCardsBody,
                action: AppStrings.addCard,
                onAction: () => openCardSheet()),
          for (final c in store.cards)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.lg),
              child: CardSummary(c, onTap: () => Get.to(() => CardPage(c.card.id))),
            ),
        ],
      );
    });
  }
}

/// What is owed on a card and when the bill is due.
class CardSummary extends StatelessWidget {
  const CardSummary(this.v, {super.key, this.onTap});
  final CardView v;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = v.bill, now = Get.find<FinanceStore>().now;
    final late = b.toPay > 0 && b.dueOn.isBefore(now);
    return Neu(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const IconBadge(Icons.credit_card_rounded),
          const SizedBox(width: AppDimens.sm),
          Expanded(child: Text(v.card.name, style: context.t.strong)),
        ]),
        const SizedBox(height: AppDimens.sm),
        Text(b.owed < 0 ? AppStrings.inCredit : AppStrings.owedNow, style: context.t.label),
        FittedBox(child: Text(Fmt.money(b.owed.abs()), style: context.t.title)),
        const SizedBox(height: AppDimens.xs),
        Fact(AppStrings.billToPay, Fmt.money(b.toPay), strong: true),
        if (b.toPay > 0)
          Fact(AppStrings.dueOn(Fmt.dayShort(b.dueOn)),
              AppStrings.inDays(daysBetween(now, b.dueOn)),
              color: late ? context.c.overdue : context.c.pending),
        if (b.unbilled > 0) Fact(AppStrings.sinceBill, Fmt.money(b.unbilled)),
      ]),
    );
  }
}

Future<void> openCardPayment(CardView v) {
  final now = Get.find<FinanceStore>().now;
  final b = v.bill;
  return openAmountSheet(
    title: AppStrings.payBill,
    hint: AppStrings.payBillHint,
    initial: b.toPay > 0
        ? b.toPay
        : b.owed > 0
            ? b.owed
            : null,
    on: now,
    first: v.card.openedOn,
    last: now,
    onSave: (a, d, _) => Get.find<CardController>().pay(v, a, d),
  );
}

class CardPage extends StatelessWidget {
  const CardPage(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    final cards = Get.find<CardController>();
    return Obx(() {
      store.version.value;
      final v = store.card(id);
      if (v == null) return const AppPage(title: '', children: []);
      return AppPage(
        title: v.card.name,
        actions: [
          AppIconButton(
              icon: Icons.edit_rounded,
              label: AppStrings.editCard,
              onTap: () => openCardSheet(v.card)),
        ],
        children: [
          CardSummary(v),
          const SizedBox(height: AppDimens.lg),
          AppButton(
              label: AppStrings.payBill,
              icon: Icons.check_rounded,
              onTap: () => openCardPayment(v)),
          const SectionTitle(AppStrings.payments),
          Neu(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (v.payments.isEmpty) Text(AppStrings.nothingYet, style: context.t.body),
              for (final p in v.payments)
                ListRow(
                  icon: Icons.check_rounded,
                  title: Fmt.exact(p.amount),
                  subtitle: Fmt.day(p.date),
                  trailing: AppIconButton(
                      icon: Icons.delete_outline_rounded,
                      label: AppStrings.delete,
                      onTap: () => cards.deletePayment(p)),
                ),
            ]),
          ),
          const SectionTitle(AppStrings.purchases),
          Neu(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final e in v.purchases)
                ListRow(
                  icon: AppIcons.named(store.category(e.categoryId)?.icon ?? ''),
                  title: e.note.isEmpty ? store.category(e.categoryId)?.name ?? '' : e.note,
                  subtitle: Fmt.day(e.date),
                  trailing: MoneyText(Fmt.exact(e.amount), e.kind),
                  onTap: () => openEntrySheet(editing: e),
                ),
              ListRow(
                icon: Icons.flag_rounded,
                title: AppStrings.owedOn(Fmt.day(v.card.openedOn)),
                trailing: Text(Fmt.exact(v.card.opening), style: context.t.amount),
              ),
            ]),
          ),
        ],
      );
    });
  }
}

Future<void> openCardSheet([CreditCard? editing, FormDraft? draft, VoidCallback? onSaved]) async {
  if (editing != null || await allowPro(ProFeature.cards)) await _cardSheet(editing, draft, onSaved);
}

Future<void> _cardSheet(CreditCard? editing, FormDraft? draft, VoidCallback? onSaved) => AppOverlay.sheet(
      title: editing == null ? AppStrings.addCard : AppStrings.editCard,
      child: GetBuilder<CardForm>(
        init: CardForm(Get.find(), editing, draft),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors;
          final days = [for (var i = 1; i <= 31; i++) i];
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppField(
                label: AppStrings.cardName,
                controller: f.name,
                hint: AppStrings.cardNameHint,
                error: e['name']),
            AppField(
                label: AppStrings.owedOn(Fmt.day(f.openedOn)),
                controller: f.opening,
                money: true,
                hint: AppStrings.owedHint,
                error: e['opening']),
            AppSelect<int>(
                label: AppStrings.statementDay,
                value: f.statementDay.value,
                options: days,
                text: AppStrings.dayOfMonth,
                hint: AppStrings.statementHint,
                error: e['statement'],
                onChanged: (d) => f.statementDay.value = d),
            AppSelect<int>(
                label: AppStrings.dueDay,
                value: f.dueDay.value,
                options: days,
                text: AppStrings.dayOfMonth,
                error: e['due'],
                onChanged: (d) => f.dueDay.value = d),
            RemindField(selected: f.reminders.toSet(), onToggle: f.toggleReminder),
            FormButtons(
                save: f.save,
                onSaved: onSaved,
                delete: editing == null
                    ? null
                    : () async {
                        final gone = await Get.find<CardController>().delete(editing);
                        // Leaves the card's own page too.
                        if (gone) Get.back();
                        return gone;
                      }),
          ]);
        }),
      ),
    );

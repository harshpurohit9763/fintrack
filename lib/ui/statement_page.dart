import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/settings_controller.dart';
import '../controllers/statement_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/pro_feature.dart';
import '../services/statement_matcher.dart';
import 'pro_page.dart';

/// Picks a statement, then shows every line and what it would do.
class StatementsPage extends StatelessWidget {
  const StatementsPage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<StatementController>(
        init: StatementController(Get.find<SettingsController>()),
        global: false,
        builder: (c) => Obx(() {
          c.store.version.value;
          return c.file.value == null ? _Choose(c) : _Review(c);
        }),
      );
}

class _Choose extends StatelessWidget {
  const _Choose(this.c);
  final StatementController c;

  Future<void> _pick() async {
    if (await allowPro(ProFeature.statements)) await c.pick();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        final store = c.store;
        store.version.value;
        return AppPage(title: AppStrings.statementsLabel, children: [
          Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(AppStrings.statementsBody, style: context.t.body),
              const SizedBox(height: AppDimens.sm),
              Text(AppStrings.statementsPromise, style: context.t.caption),
              const SizedBox(height: AppDimens.md),
              if (store.cards.isNotEmpty)
                AppSelect<int>(
                    label: AppStrings.statementOf,
                    value: c.cardId.value ?? 0,
                    options: [0, for (final x in store.cards) x.card.id],
                    text: (id) => id == 0 ? AppStrings.bankAccount : store.card(id)?.card.name ?? '',
                    onChanged: (id) => c.cardId.value = id == 0 ? null : id),
              if (c.needsPassword.value) ...[
                AppField(
                    label: AppStrings.statementPassword,
                    controller: c.password,
                    obscure: true,
                    hint: AppStrings.statementPasswordHint,
                    error: c.passwordError.value),
                AppButton(
                    label: AppStrings.openStatement, busy: c.busy.value, onTap: c.unlock),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.chooseOther, kind: ButtonKind.soft, onTap: _pick),
              ] else
                AppButton(
                    label: AppStrings.chooseStatement,
                    icon: Icons.upload_file_rounded,
                    busy: c.busy.value,
                    onTap: _pick),
            ]),
          ),
          if (store.statements.isNotEmpty) ...[
            SectionTitle(AppStrings.earlierStatements),
            Neu(
              child: Column(children: [
                for (final s in store.statements)
                  ListRow(
                      icon: Icons.description_rounded,
                      title: s.name,
                      subtitle: _counts(store, s),
                      trailing: AppIconButton(
                          icon: Icons.undo_rounded,
                          label: AppStrings.takeBack,
                          onTap: () => c.undo(s))),
              ]),
            ),
          ],
        ]);
      });

  static String _counts(FinanceStore store, Statement s) {
    final rows = store.statementRows.where((r) => r.statementId == s.id);
    int of(StatementRowState x) => rows.where((r) => r.state == x).length;
    return AppStrings.statementCounts(of(StatementRowState.added), of(StatementRowState.counted));
  }
}

class _Review extends StatelessWidget {
  const _Review(this.c);
  final StatementController c;

  @override
  Widget build(BuildContext context) => Obx(() {
        final f = c.file.value;
        if (f == null) return const AppPage(title: '', children: []);
        final all = c.items.toList();
        bool check(StatementItem i) => !i.line.sure && i.plan == RowPlan.leave && !i.seen;
        final groups = [
          (AppStrings.toCheck, all.where(check).toList()),
          (AppStrings.newLines, all.where((i) => i.writes).toList()),
          (AppStrings.leftOut, all.where((i) => i.plan == RowPlan.leave && !check(i)).toList()),
          (AppStrings.alreadyHere, all.where((i) => i.plan == RowPlan.counted).toList()),
        ];
        final n = groups[1].$2.length;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (done, _) {
            if (!done) c.clear();
          },
          child: AppPage(
            title: AppStrings.checkStatement,
            bottom: AppButton(
                label: n > 0 ? AppStrings.saveLines(n) : AppStrings.nothingToSave,
                busy: c.busy.value,
                onTap: n > 0 ? c.save : null),
            children: [
              Neu(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(f.checked ? Icons.verified_rounded : Icons.info_rounded,
                      color: f.checked ? context.c.income : context.c.pending),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(f.advice, style: context.t.body),
                      if (f.unread > 0)
                        Text(AppStrings.unreadLines(f.unread), style: context.t.caption),
                      if (n == 0 && groups[0].$2.isEmpty)
                        Text(AppStrings.allKnown, style: context.t.caption),
                    ]),
                  ),
                ]),
              ),
              for (final (title, items) in groups)
                if (items.isNotEmpty) ...[
                  SectionTitle('$title (${items.length})'),
                  Neu(child: Column(children: [for (final i in items) _row(context, i)])),
                ],
            ],
          ),
        );
      });

  Widget _row(BuildContext context, StatementItem i) => ListRow(
        icon: AppIcons.named(i.category?.icon ?? ''),
        title: i.name,
        subtitle: '${Fmt.dayShort(i.line.date)}, ${_does(i)}',
        trailing: MoneyText('${i.into ? '+' : '−'}${Fmt.exact(i.amount)}',
            i.into ? EntryKind.income : EntryKind.expense),
        onTap: () =>
            AppOverlay.sheet<void>(title: i.name, child: _LineSheet(c, i)),
      );

  static String _does(StatementItem i) => i.plan == RowPlan.add
      ? AppStrings.addAs(i.category?.name ?? '')
      : i.reason.isNotEmpty
          ? i.reason
          : i.plan == RowPlan.counted
              ? AppStrings.alreadyHere
              : AppStrings.leftOut;
}

class _LineSheet extends StatefulWidget {
  const _LineSheet(this.c, this.item);
  final StatementController c;
  final StatementItem item;

  @override
  State<_LineSheet> createState() => _LineSheetState();
}

class _LineSheetState extends State<_LineSheet> {
  StatementItem get i => widget.item;
  late final _name = TextEditingController(text: i.name);
  late RowPlan _plan = i.plan;
  late Category? _category = i.category;
  late int? _card = i.cardId ?? widget.c.store.cards.firstOrNull?.card.id;

  /// A bill, plan or expected income the app found for this line.
  late final _found = switch (i.plan) {
    RowPlan.bill || RowPlan.expected || RowPlan.prepay => i.plan,
    _ => null,
  };
  late final String _reason = i.reason;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    widget.c.change(i, _plan,
        category: _category, card: _plan == RowPlan.card ? _card : null, name: _name.text);
    if (_plan == _found) {
      i.reason = _reason;
      widget.c.items.refresh();
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.c.store, card = widget.c.cardId.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(AppStrings.bankText, style: context.t.label),
      Text(i.line.text, style: context.t.body),
      const SizedBox(height: AppDimens.xs),
      Text('${Fmt.day(i.line.date)}, ${i.into ? '+' : '−'}${Fmt.exact(i.amount)}',
          style: context.t.strong),
      const SizedBox(height: AppDimens.md),
      AppSelect<RowPlan>(
          label: AppStrings.whatToDo,
          value: _plan,
          options: [
            ?_found,
            RowPlan.add,
            if (store.cards.isNotEmpty && (card == null ? !i.into : i.into)) RowPlan.card,
            RowPlan.counted,
            RowPlan.leave,
          ],
          text: (p) => switch (p) {
                RowPlan.add => AppStrings.addAsEntry,
                RowPlan.card => AppStrings.payCard,
                RowPlan.counted => AppStrings.itIsHere,
                RowPlan.leave => AppStrings.leaveIt,
                _ => _reason,
              },
          onChanged: (p) => setState(() => _plan = p)),
      if (_plan == RowPlan.add) ...[
        AppField(label: AppStrings.entryName, controller: _name),
        AppSelect<Category>(
            label: AppStrings.category,
            value: _category,
            options: store.categoriesOf(i.into ? EntryKind.income : EntryKind.expense),
            text: (x) => x.name,
            icon: (x) => AppIcons.named(x.icon),
            onChanged: (x) => setState(() => _category = x)),
      ],
      if (_plan == RowPlan.card && card == null)
        AppSelect<int>(
            label: AppStrings.cards,
            value: _card,
            options: [for (final x in store.cards) x.card.id],
            text: (id) => store.card(id)?.card.name ?? '',
            onChanged: (id) => setState(() => _card = id)),
      AppButton(label: AppStrings.useThis, onTap: _done),
    ]);
  }
}

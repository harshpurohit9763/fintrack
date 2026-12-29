import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/loan_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/pro_feature.dart';
import '../domain/loan_engine.dart';
import 'loan_event_sheet.dart';
import 'loan_form_page.dart';
import 'papers_page.dart';
import 'prepay_form.dart';
import 'pro_page.dart';
import 'switch_page.dart';

class LoanPage extends StatefulWidget {
  const LoanPage(this.id, {super.key});
  final int id;
  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> {
  final _store = Get.find<FinanceStore>();
  final _loans = Get.find<LoanController>();
  int? _year;

  Future<void> _more(LoanView v) async {
    final all = <(String, IconData, Future<void>? Function())>[
      (AppStrings.correct, Icons.balance_rounded,
          () => openLoanEventSheet(v, LoanEventType.correction)),
      (AppStrings.switchTitle, Icons.compare_arrows_rounded, () => openSwitchPage(v.loan.id)),
      (AppStrings.exportPdf, Icons.picture_as_pdf_rounded, () async {
        if (await allowPro(ProFeature.reports)) Get.find<SettingsController>().exportLoanPdf(v);
      }),
      (AppStrings.editLoan, Icons.edit_rounded, () => Get.to(() => LoanFormPage(editing: v))),
      (AppStrings.delete, Icons.delete_rounded, () async {
        if (await _loans.delete(v)) Get.back();
      }),
    ];
    final pick = await AppOverlay.pick(
        title: v.loan.name, options: all, label: (x) => x.$1, icon: (x) => x.$2);
    pick?.$3();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        _store.version.value;
        final v = _store.loan(widget.id);
        if (v == null) return const AppPage(title: '', children: []);
        final s = v.schedule, next = s.next;
        final years = s.years;
        final year = years.contains(_year)
            ? _year!
            : years.contains(_store.now.year)
                ? _store.now.year
                : years.lastOrNull ?? _store.now.year;
        return AppPage(
          title: v.loan.name,
          actions: [
            AppIconButton(
                icon: Icons.more_horiz_rounded, label: AppStrings.more, onTap: () => _more(v)),
          ],
          children: [
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppStrings.pendingToday, style: context.t.label),
                FittedBox(child: Text(Fmt.money(s.outstanding), style: context.t.display)),
                const SizedBox(height: AppDimens.sm),
                AppProgress(v.repaid),
                const SizedBox(height: AppDimens.xs),
                Text('${Fmt.percent(v.repaid)} ${AppStrings.repaidLabel}',
                    style: context.t.caption),
                if (next != null && !s.closed) ...[
                  const SizedBox(height: AppDimens.md),
                  Fact(AppStrings.afterEmi(Fmt.dayShort(next.due)), Fmt.money(next.closing),
                      strong: true),
                ],
              ]),
            ),
            if (s.neverEnds) ...[
              const SizedBox(height: AppDimens.lg),
              Neu(
                child: Row(children: [
                  Icon(Icons.error_rounded, color: context.c.overdue),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(child: Text(AppStrings.neverBody, style: context.t.body)),
                ]),
              ),
            ],
            if (!s.closed) ...[
              const SizedBox(height: AppDimens.lg),
              Row(children: [
                Expanded(
                    child: AppButton(
                        label: AppStrings.changeRoi,
                        icon: Icons.percent_rounded,
                        onTap: () => openLoanEventSheet(v, LoanEventType.rateChange))),
                const SizedBox(width: AppDimens.md),
                Expanded(
                    child: AppButton(
                        label: AppStrings.prepay,
                        icon: Icons.fast_forward_rounded,
                        kind: ButtonKind.soft,
                        onTap: () => openLoanEventSheet(v, LoanEventType.prepayment))),
              ]),
            ],
            if (!s.closed || v.prepays.isNotEmpty) ...[
              SectionTitle(AppStrings.repeatPrepay),
              RepeatPrepaySection(v),
            ],
            const SizedBox(height: AppDimens.lg),
            Neu(
              child: Column(children: [
                Fact(AppStrings.lender, v.loan.lender, color: context.c.upcoming),
                Fact(AppStrings.borrowed, Fmt.money(v.loan.principal)),
                Fact(AppStrings.started, Fmt.day(v.loan.startDate)),
                Fact(AppStrings.roi, Fmt.rate(s.currentRate), color: context.c.newEmi),
                if (next != null) Fact(AppStrings.emi, Fmt.money(next.emi)),
                Fact(AppStrings.emisLeft, '${s.remainingCount}'),
                Fact(AppStrings.payoff,
                    s.payoff == null ? AppStrings.never : Fmt.monthYear(s.payoff!),
                    color: s.payoff == null ? context.c.overdue : null),
                Fact(AppStrings.interestPaid, Fmt.money(s.interestPaid)),
                if (!s.neverEnds) Fact(AppStrings.interestAhead, Fmt.money(s.interestAhead)),
                if (s.preEmiInterest > 0)
                  Fact(AppStrings.preEmi, Fmt.money(s.preEmiInterest)),
                if (v.loan.parentId != null)
                  Fact(AppStrings.topUpOn, _store.loan(v.loan.parentId!)?.loan.name ?? ''),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
            Neu(
              child: PapersRow(
                  [for (final p in _store.papers) if (p.paper.loanId == v.loan.id) p],
                  onTap: () => Get.to(() => PapersPage(loanId: v.loan.id))),
            ),
            if (years.length > 1) ...[
              SectionTitle(AppStrings.balanceCurve),
              Neu(
                child: Column(children: [
                  BalanceChart([
                    ChartPoint(Fmt.monthShort(v.loan.startDate), v.loan.principal),
                    for (final y in years)
                      ChartPoint('$y', s.totals(y).closing,
                          marked: v.events.any((e) =>
                              e.type == LoanEventType.rateChange && e.date.year == y)),
                  ]),
                  if (v.events.any((e) => e.type == LoanEventType.rateChange))
                    Row(children: [
                      Dot(context.c.newEmi),
                      const SizedBox(width: AppDimens.xs),
                      Text(AppStrings.roiMark, style: context.t.caption),
                    ]),
                ]),
              ),
            ],
            if (years.isNotEmpty) ...[
              SectionTitle(AppStrings.schedule),
              _YearPicker(
                  years: years, value: year, onChanged: (y) => setState(() => _year = y)),
              const SizedBox(height: AppDimens.md),
              _YearCard(v, year),
            ],
            SectionTitle(AppStrings.history),
            _History(v),
          ],
        );
      });
}

class _YearPicker extends StatefulWidget {
  const _YearPicker({required this.years, required this.value, required this.onChanged});
  final List<int> years;
  final int value;
  final ValueChanged<int> onChanged;
  @override
  State<_YearPicker> createState() => _YearPickerState();
}

class _YearPickerState extends State<_YearPicker> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _selected.currentContext;
      if (c == null) return;
      final box = c.findRenderObject()!;
      Scrollable.of(c).position.ensureVisible(box, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(children: [
          for (final y in widget.years)
            Padding(
              key: y == widget.value ? _selected : null,
              padding: const EdgeInsets.only(right: AppDimens.sm),
              child: AppChoiceChip(
                  label: '$y', selected: y == widget.value, onTap: () => widget.onChanged(y)),
            ),
        ]),
      );
}

class _YearCard extends StatelessWidget {
  const _YearCard(this.v, this.year);
  final LoanView v;
  final int year;

  @override
  Widget build(BuildContext context) {
    final s = v.schedule, t = s.totals(year);
    return Neu(
      child: Column(children: [
        Fact(AppStrings.paidInYear, Fmt.money(t.paid)),
        Fact(AppStrings.interestInYear, Fmt.money(t.interest)),
        Fact(AppStrings.principalInYear, Fmt.money(t.principal)),
        Fact(AppStrings.closingYear, Fmt.money(t.closing), strong: true),
        const SizedBox(height: AppDimens.sm),
        for (final r in s.forYear(year)) _EmiRow(v, r),
      ]),
    );
  }
}

class _EmiRow extends StatelessWidget {
  const _EmiRow(this.v, this.r);
  final LoanView v;
  final Instalment r;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final vintage = v.schedule.vintage(r);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openEmiSheet(v, r),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.xs),
          child: IntrinsicHeight(
            child: Row(children: [
              Container(
                  width: AppDimens.accentEdge,
                  decoration: BoxDecoration(
                      color: c.status(r.status),
                      borderRadius: BorderRadius.circular(AppDimens.rBar))),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(Fmt.dayShort(r.due), style: context.t.strong),
                  const SizedBox(height: AppDimens.xxs),
                  Wrap(spacing: AppDimens.xxs, runSpacing: AppDimens.xxs, children: [
                    Tag.status(context, r.status),
                    if (vintage != EmiVintage.unchanged)
                      Tag(
                          vintage == EmiVintage.current ? AppStrings.newEmi : AppStrings.oldEmi,
                          c.vintage(vintage)),
                  ]),
                ]),
              ),
              const SizedBox(width: AppDimens.xs),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(Fmt.money(r.emi), style: context.t.amount),
                Text('${AppStrings.remaining} ${Fmt.money(r.closing)}',
                    style: context.t.caption),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

void _openEmiSheet(LoanView v, Instalment r) => AppOverlay.sheet(
    title: '${AppStrings.emiNumber(r.number)}, ${Fmt.monthYear(r.due)}',
    child: _EmiSheet(v, r));

class _EmiSheet extends StatefulWidget {
  const _EmiSheet(this.v, this.r);
  final LoanView v;
  final Instalment r;
  @override
  State<_EmiSheet> createState() => _EmiSheetState();
}

class _EmiSheetState extends State<_EmiSheet> {
  final _loans = Get.find<LoanController>();
  final _now = Get.find<FinanceStore>().now;
  late final _amount = TextEditingController(text: Fmt.input(widget.r.emi));
  late DateTime _on = widget.r.due.isAfter(_now) ? _now : widget.r.due;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final a = Fmt.parseMoney(_amount.text);
    if (a == null || a == 0) {
      setState(() => _error = AppStrings.errAmount);
      return;
    }
    Navigator.pop(context);
    await _loans.markPaid(widget.v.loan.id, widget.r.number,
        on: _on == widget.r.due ? null : _on, amount: a == widget.r.emi ? null : a);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final payable = r.status == EmiStatus.overdue || r.status == EmiStatus.pending;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Align(alignment: Alignment.centerLeft, child: Tag.status(context, r.status)),
      const SizedBox(height: AppDimens.sm),
      Fact(AppStrings.dueLabel, Fmt.day(r.due)),
      if (r.paidOn != null) Fact(AppStrings.paidOn, Fmt.day(r.paidOn!)),
      Fact(AppStrings.emi, Fmt.money(r.emi), strong: true),
      if (r.isPaid && r.amount != r.emi) Fact(AppStrings.amountPaid, Fmt.exact(r.amount)),
      Fact(AppStrings.interestShort, Fmt.exact(r.interest)),
      if (r.amount > 0) Fact(AppStrings.principalShort, Fmt.exact(r.principal)),
      Fact(AppStrings.roi, Fmt.rate(r.rate)),
      if (r.credits > 0) Fact(AppStrings.credits, Fmt.exact(r.credits)),
      Fact(AppStrings.opening, Fmt.exact(r.opening)),
      Fact(AppStrings.closing, Fmt.exact(r.closing), strong: true),
      const SizedBox(height: AppDimens.lg),
      if (payable) ...[
        AppField(
            label: AppStrings.amountPaid, controller: _amount, money: true,
            error: _error,
            onChanged: (_) => setState(() => _error = null)),
        AppDateField(
            label: AppStrings.paidOn,
            value: _on,
            first: widget.v.loan.startDate,
            last: _now,
            onChanged: (d) => setState(() => _on = d)),
        AppButton(label: AppStrings.markPaid, icon: Icons.check_rounded, onTap: _pay),
      ] else if (r.isPaid)
        AppButton(
            label: AppStrings.undoPaid,
            kind: ButtonKind.soft,
            onTap: () {
              Navigator.pop(context);
              _loans.undoPaid(widget.v.loan.id, r.number);
            }),
    ]);
  }
}

class _History extends StatelessWidget {
  const _History(this.v);
  final LoanView v;

  @override
  Widget build(BuildContext context) {
    final rows = v.schedule.rows;
    String change(DateTime d) {
      final before = rows.where((r) => !r.due.isAfter(d)).lastOrNull?.emi ?? rows.firstOrNull?.emi;
      final after = rows.firstWhereOrNull((r) => r.due.isAfter(d))?.emi;
      return before == null || after == null || before == after
          ? AppStrings.emiSame
          : AppStrings.emiMoved(Fmt.money(before), Fmt.money(after));
    }

    return Neu(
      child: Column(children: [
        ListRow(
            icon: AppIcons.loan(v.loan.category),
            title: '${AppStrings.roi} ${Fmt.rate(v.loan.rate)}',
            subtitle: '${AppStrings.originalRate}, ${Fmt.day(v.loan.startDate)}'),
        for (final e in v.events)
          ListRow(
            icon: switch (e.type) {
              LoanEventType.rateChange => Icons.percent_rounded,
              LoanEventType.prepayment => Icons.fast_forward_rounded,
              LoanEventType.correction => Icons.balance_rounded,
            },
            color: e.type == LoanEventType.rateChange ? context.c.newEmi : null,
            title: switch (e.type) {
              LoanEventType.rateChange => '${AppStrings.roi} ${Fmt.rate(e.rate)}',
              LoanEventType.prepayment => AppStrings.prepaidLine(Fmt.money(e.amount)),
              LoanEventType.correction => AppStrings.correctedLine(Fmt.money(e.amount)),
            },
            subtitle: e.type == LoanEventType.correction
                ? AppStrings.fromDate(Fmt.day(e.date))
                : '${AppStrings.fromDate(Fmt.day(e.date))}. ${change(e.date)}',
            trailing: AppIconButton(
                icon: Icons.delete_outline_rounded,
                label: AppStrings.delete,
                onTap: () => Get.find<LoanController>().deleteEvent(e)),
          ),
      ]),
    );
  }
}

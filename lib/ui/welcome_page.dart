import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/settings_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/sample.dart';
import 'entry_sheet.dart';
import 'loan_form_page.dart';
import 'settings_page.dart';
import 'welcome_art.dart';

enum _Start { loan, spending, restore }

/// Shown once, to someone with nothing in the app yet.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> with SingleTickerProviderStateMixin {
  static const _steps = 6;
  final _s = Get.find<SettingsController>();
  late final _morph = AnimationController(vsync: this, duration: AppDimens.morph);
  int _step = 0, _from = 0, _extra = Sample.extra, _ask = 0;
  _Start _start = _Start.loan;
  late SampleLoan _loan = SampleLoan(_extra);
  late List<Offset> _old = WelcomeShapes.loan(Sample.plain), _new = _shape(0);
  bool _begun = false;

  List<Offset> _shape(int i) => switch (i) {
        0 || 1 => WelcomeShapes.loan(_loan),
        2 => WelcomeShapes.arc(1 - Sample.left / Sample.income + 0.012, 0.988),
        3 => WelcomeShapes.shield,
        4 => WelcomeShapes.bubble,
        _ => WelcomeShapes.tick,
      };

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    _still ? _morph.value = 1 : _morph.forward();
  }

  @override
  void dispose() {
    _morph.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i < 0 || i >= _steps || i == _step) return;
    final k = AppDimens.morphCurve.transform(_morph.value);
    setState(() {
      _old = [for (final (n, o) in _old.indexed) Offset.lerp(o, _new[n], k)!];
      _from = _step;
      _step = i;
      _new = _shape(i);
    });
    _still ? _morph.value = 1 : _morph.forward(from: 0);
  }

  void _pay(double v) => setState(() {
        _extra = (v / Sample.extraStep).round() * Sample.extraStep;
        _loan = SampleLoan(_extra);
        _new = _shape(_step);
        _old = _new;
        _morph.value = 1;
      });

  Future<void> _finish() async {
    await _s.finishWelcome();
    // The home screen has to be there before anything opens on it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      switch (_start) {
        case _Start.loan:
          Get.to(() => const LoanFormPage());
        case _Start.spending:
          openEntrySheet(kind: EntryKind.income);
        case _Start.restore:
          openRestore();
      }
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _step == 0,
        onPopInvokedWithResult: (done, _) {
          if (!done) _go(_step - 1);
        },
        child: Scaffold(
          body: AppBackground(
            child: SafeArea(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() > 200) _go(_step + (v < 0 ? 1 : -1));
                },
                child: LayoutBuilder(builder: (context, box) {
                  final wide = (box.maxHeight * 0.4 * 360 / 310).clamp(0.0, box.maxWidth);
                  return Column(children: [
                    Padding(padding: AppDimens.page, child: _top(context)),
                    ExcludeSemantics(
                      child: SizedBox(
                        width: wide,
                        height: wide * 310 / 360,
                        child: Stack(children: [
                          AnimatedBuilder(
                            animation: _morph,
                            builder: (context, _) => CustomPaint(
                                size: Size.infinite,
                                painter: WelcomeArt(context.c, context.t,
                                    from: _old,
                                    to: _new,
                                    stepFrom: _from,
                                    step: _step,
                                    morph: AppDimens.morphCurve.transform(_morph.value),
                                    end: WelcomeShapes.endOf(_loan))),
                          ),
                          if (_step == 4)
                            Positioned.fill(
                              child: FittedBox(
                                child: SizedBox.fromSize(
                                  size: WelcomeShapes.size,
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                        WelcomeShapes.inside.left,
                                        WelcomeShapes.inside.top,
                                        WelcomeShapes.size.width - WelcomeShapes.inside.right,
                                        WelcomeShapes.size.height - WelcomeShapes.inside.bottom),
                                    child: _Typing(key: ValueKey(_ask), AppStrings.asks[_ask],
                                        still: _still),
                                  ),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: AppDimens.medium,
                        reverseDuration: AppDimens.fast,
                        switchInCurve: const Interval(0.3, 1, curve: AppDimens.curve),
                        layoutBuilder: (now, before) => Stack(
                            alignment: Alignment.topCenter, children: [...before, ?now]),
                        transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                                position: Tween(
                                        begin: Offset(_step >= _from ? 0.06 : -0.06, 0),
                                        end: Offset.zero)
                                    .animate(a),
                                child: child)),
                        child: SingleChildScrollView(
                          key: ValueKey(_step),
                          padding: AppDimens.sheetBody,
                          child: _pane(context),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppDimens.lg, AppDimens.xs, AppDimens.lg, AppDimens.lg),
                      child: _bottom(context),
                    ),
                  ]);
                }),
              ),
            ),
          ),
        ),
      );

  Widget _top(BuildContext context) => SizedBox(
        height: AppDimens.touch,
        child: Row(children: [
          Text(AppStrings.app, style: context.t.heading),
          const Spacer(),
          AppIconButton(
              icon: Icons.translate_rounded, label: AppStrings.language, onTap: pickLanguage),
          if (_step < _steps - 1)
            TextButton(
                onPressed: () => _go(_steps - 1),
                child: Text(AppStrings.skip,
                    style: context.t.strong.copyWith(color: context.c.inkSoft))),
        ]),
      );

  Widget _bottom(BuildContext context) => Row(children: [
        Semantics(
          label: AppStrings.stepOf(_step + 1, _steps),
          child: Row(children: [
            for (var i = 0; i < _steps; i++)
              AnimatedContainer(
                duration: AppDimens.medium,
                curve: AppDimens.curve,
                margin: const EdgeInsets.only(right: AppDimens.xxs + 2),
                width: i == _step ? AppDimens.lg : AppDimens.bullet,
                height: AppDimens.bullet,
                decoration: BoxDecoration(
                    color: i == _step
                        ? context.c.primary
                        : context.c.inkFaint.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppDimens.bullet)),
              ),
          ]),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: AppButton(
              label: _step == 0
                  ? AppStrings.getStarted
                  : _step < _steps - 1
                      ? AppStrings.goOn
                      : switch (_start) {
                          _Start.loan => AppStrings.startLoan,
                          _Start.spending => AppStrings.startIncome,
                          _Start.restore => AppStrings.startFile,
                        },
              onTap: () => _step < _steps - 1 ? _go(_step + 1) : _finish()),
        ),
      ]);

  Widget _pane(BuildContext context) {
    final soft = context.t.body.copyWith(color: context.c.inkSoft);
    const gap = SizedBox(height: AppDimens.xs), room = SizedBox(height: AppDimens.md);
    Widget title(String s) => Semantics(header: true, child: Text(s, style: context.t.title));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (_step) {
        0 => [
            title(AppStrings.welcomeLoan),
            gap,
            Text(AppStrings.welcomeLoanBody, style: soft),
          ],
        1 => [
            title(AppStrings.welcomeExtra),
            gap,
            Fact(AppStrings.extraEveryMonth, Fmt.money(_extra), strong: true),
            AppSlider(
                label: AppStrings.extraEveryMonth,
                value: _extra.toDouble(),
                max: Sample.mostExtra.toDouble(),
                text: Fmt.money(_extra),
                onChanged: _pay),
            gap,
            Neu(
              child: Column(children: [
                Fact(AppStrings.interestSaved, Fmt.money(_loan.saved),
                    color: context.c.income, strong: true),
                Fact(AppStrings.endsSooner, Fmt.months(_loan.sooner), strong: true),
              ]),
            ),
            gap,
            Text(
                AppStrings.sampleLoan(
                    Fmt.short(Sample.principal), Fmt.rate(Sample.rate), Sample.months ~/ 12),
                style: context.t.caption),
          ],
        2 => [
            title(AppStrings.welcomeSafe),
            gap,
            Text(AppStrings.welcomeSafeBody, style: soft),
            room,
            for (final (i, p) in Sample.parts.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.xxs),
                child: Row(children: [
                  Dot(context.c.chart[WelcomeArt.partColors[i]]),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(child: Text(AppStrings.sampleParts[i], style: soft)),
                  Text(Fmt.money(p), style: context.t.amount),
                ]),
              ),
          ],
        3 => [
            title(AppStrings.welcomePrivate),
            gap,
            for (final f in AppStrings.privateFacts)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.xxs),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.check_rounded, size: AppDimens.iconMd, color: context.c.income),
                  const SizedBox(width: AppDimens.xs),
                  Expanded(child: Text(f, style: context.t.body)),
                ]),
              ),
            gap,
            Neu(
              child: Obx(() => AppSwitchRow(
                  label: AppStrings.appLock,
                  hint: AppStrings.appLockHint,
                  value: _s.lockOn,
                  onChanged: _s.setLock)),
            ),
          ],
        4 => [
            title(AppStrings.welcomeChat),
            gap,
            Text(AppStrings.welcomeChatBody, style: soft),
            room,
            Wrap(spacing: AppDimens.xs, runSpacing: AppDimens.xs, children: [
              for (final (i, a) in AppStrings.asks.indexed)
                AppChoiceChip(
                    label: a.chip, selected: i == _ask, onTap: () => setState(() => _ask = i)),
            ]),
          ],
        _ => [
            title(AppStrings.welcomeStart),
            room,
            Neu(
              child: Column(children: [
                for (final (v, icon, name, hint) in [
                  (_Start.loan, Icons.account_balance_rounded, AppStrings.startLoan,
                      AppStrings.startLoanHint),
                  (_Start.spending, Icons.payments_rounded, AppStrings.startSpending,
                      AppStrings.startSpendingHint),
                  (_Start.restore, Icons.restore_rounded, AppStrings.restore,
                      AppStrings.startRestoreHint),
                ])
                  ListRow(
                    icon: icon,
                    title: name,
                    subtitle: hint,
                    selected: _start == v,
                    trailing: Icon(
                        _start == v
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: _start == v ? context.c.primary : context.c.inkFaint),
                    onTap: () => setState(() => _start = v),
                  ),
              ]),
            ),
          ],
      },
    );
  }
}

/// Types a message, then shows the card the app makes of it.
class _Typing extends StatefulWidget {
  const _Typing(this.ask, {super.key, required this.still});
  final ({String chip, String typed, String line, String amount}) ask;
  final bool still;
  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> {
  late int _n = widget.still ? widget.ask.typed.characters.length : 0;
  late bool _card = widget.still;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.still) return;
    _timer = Timer(AppDimens.morph, () {
      _timer = Timer.periodic(AppDimens.typing, (t) {
        if (_n < widget.ask.typed.characters.length) return setState(() => _n++);
        t.cancel();
        _timer = Timer(AppDimens.medium, () => setState(() => _card = true));
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${widget.ask.typed.characters.take(_n)}${_card ? '' : '|'}',
                  style: context.t.strong),
              const SizedBox(height: AppDimens.xs),
              AnimatedOpacity(
                duration: AppDimens.medium,
                opacity: _card ? 1 : 0,
                child: Neu(
                  padding: AppDimens.cardTight,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.ask.line, style: context.t.caption),
                    Text(widget.ask.amount, style: context.t.heading),
                  ]),
                ),
              ),
            ]),
      );
}

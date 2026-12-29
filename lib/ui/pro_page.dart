import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/prefs.dart';
import '../controllers/pro_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/pro_feature.dart';
import '../services/store_service.dart';

/// True when [f] can be used now. Otherwise shows what Pro is first.
Future<bool> allowPro(ProFeature f) async {
  final pro = ProController.to, store = Get.find<FinanceStore>();
  if (pro.allows(f, store)) return true;
  await Get.to(() => ProPage(f));
  return pro.allows(f, store);
}

class ProPage extends StatefulWidget {
  const ProPage([this.wanted, Key? key]) : super(key: key);

  /// What the user was trying to use.
  final ProFeature? wanted;
  @override
  State<ProPage> createState() => _ProPageState();
}

class _ProPageState extends State<ProPage> {
  static const _icons = [
    Icons.account_balance_rounded,
    Icons.event_repeat_rounded,
    Icons.compare_arrows_rounded,
    Icons.picture_as_pdf_rounded,
    Icons.credit_card_rounded,
    Icons.forum_rounded,
    Icons.balance_rounded,
    Icons.folder_rounded,
    Icons.receipt_rounded,
    Icons.groups_rounded,
  ];
  final _pro = ProController.to;
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _pro.loadPlans();
    if (widget.wanted != null) {
      _worker = once(_pro.owned, (_) {
        if (mounted && ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
      }, condition: () => _pro.isPro);
    }
  }

  @override
  void dispose() {
    _worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        final on = _pro.isPro, id = _pro.owned.value;
        final yours = widget.wanted == null;
        return AppPage(title: yours ? AppStrings.yourPlan : AppStrings.pro, children: [
          if (yours) ...[
            const _Current(),
            const SizedBox(height: AppDimens.lg),
          ],
          if (_pro.extraPlan.value != null) ...[
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.cancelOld, style: context.t.body),
                const SizedBox(height: AppDimens.sm),
                AppButton(label: AppStrings.cancelIt, onTap: _manage),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
          ],
          if (!yours) ...[
          Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(on ? AppStrings.proActive : AppStrings.proTitle, style: context.t.heading),
              const SizedBox(height: AppDimens.xxs),
              Text(
                  on
                      ? AppStrings.proActiveBody(id == AppConstants.proLifetime)
                      : AppStrings.proNeeded(widget.wanted!),
                  style: context.t.body.copyWith(color: context.c.inkSoft)),
            ]),
          ),
          ],
          SectionTitle(AppStrings.proIncludes),
          Neu(
            child: Column(children: [
              for (final (i, (title, body)) in AppStrings.proList.indexed)
                ListRow(icon: _icons[i], title: title, subtitle: body),
            ]),
          ),
          const SizedBox(height: AppDimens.lg),
          if (_pro.sells) ...[
            if (id != AppConstants.proLifetime) ...[
              if (on) ...[
                Text(AppStrings.changePlan, style: context.t.heading),
                const SizedBox(height: AppDimens.sm),
              ],
              ..._plans(context),
            ],
            if (on && id != AppConstants.proLifetime) ...[
              AppButton(label: AppStrings.manage, kind: ButtonKind.soft, onTap: _manage),
              const SizedBox(height: AppDimens.lg),
            ],
            Text(AppStrings.proFine, style: context.t.caption),
          ],
        ]);
      });

  static Future<bool> _manage() =>
      Get.find<SettingsController>().platform.manageSubscription();

  List<Widget> _plans(BuildContext context) => switch (_pro.state.value) {
        PlansState.loading => [
            Text(AppStrings.plansLoading, style: context.t.body),
          ],
        PlansState.unavailable => [
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.playUnreachable, style: context.t.body),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.tryAgain, kind: ButtonKind.soft, onTap: _pro.loadPlans),
              ]),
            ),
          ],
        PlansState.ready => [
            for (final p in _pro.choices)
              Padding(
                  padding: const EdgeInsets.only(bottom: AppDimens.md), child: _plan(context, p)),
            if (!_pro.isPro) Center(child: SectionLink(AppStrings.restoreBuy, onTap: _pro.restore)),
          ],
      };

  Widget _plan(BuildContext context, ProPlan p) => Neu(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(AppStrings.planName(p.id), style: context.t.strong)),
            Text(p.price, style: context.t.amount),
          ]),
          Text(
              _pro.isPro
                  ? switch (p.id) {
                      AppConstants.proYearly => AppStrings.toYearly,
                      AppConstants.proMonthly => AppStrings.toMonthly,
                      _ => AppStrings.toLifetime,
                    }
                  : AppStrings.planLine(p.id, p.price, p.trialDays),
              style: context.t.caption),
          const SizedBox(height: AppDimens.sm),
          AppButton(
              label: _pro.isPro
                  ? AppStrings.switchTo
                  : p.trialDays > 0 ? AppStrings.startTrial(p.trialDays) : AppStrings.buy,
              kind: p.id == AppConstants.proYearly ? ButtonKind.primary : ButtonKind.soft,
              busy: _pro.buying.value,
              onTap: () => _pro.buy(p)),
        ]),
      );
}

/// What the user has now, and how much of the free limits is used.
class _Current extends StatelessWidget {
  const _Current();

  @override
  Widget build(BuildContext context) => Obx(() {
        final pro = ProController.to, store = Get.find<FinanceStore>();
        store.version.value;
        final id = pro.owned.value;
        final (title, body) = !pro.sells
            ? (AppStrings.planOwn, AppStrings.planOwnBody)
            : id == null
                ? (AppStrings.planFree, AppStrings.planFreeBody)
                : (
                    '${AppStrings.pro}, ${AppStrings.planName(id)}',
                    id == AppConstants.proLifetime
                        ? AppStrings.planForGood
                        : switch (pro.renews.value) {
                            true => AppStrings.planRenews,
                            false => AppStrings.planEnds,
                            null => AppStrings.proActiveBody(false),
                          }
                  );
        String used(int n, int max) =>
            pro.isPro ? AppStrings.usedAll(n) : AppStrings.usedOf(n, max);
        return Glass(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: context.t.title),
            const SizedBox(height: AppDimens.xxs),
            Text(body, style: context.t.body.copyWith(color: context.c.inkSoft)),
            const SizedBox(height: AppDimens.md),
            Text(AppStrings.whatYouUse, style: context.t.label),
            Fact(AppStrings.activeLoansLabel, used(store.activeLoans.length, AppConstants.freeLoans)),
            Fact(AppStrings.cards, used(store.cards.length, AppConstants.freeCards)),
            Fact(AppStrings.papersLabel, used(store.papers.length, AppConstants.freePapers)),
            Fact(AppStrings.statementsLabel,
                used(store.statements.length, AppConstants.freeStatements)),
            Fact(AppStrings.aiToday, used(store.answersToday, AppConstants.freeAnswersADay)),
          ]),
        );
      });
}

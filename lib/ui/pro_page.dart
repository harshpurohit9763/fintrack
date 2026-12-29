import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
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
        final on = _pro.isPro;
        return AppPage(title: AppStrings.pro, children: [
          Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(on ? AppStrings.proActive : AppStrings.proTitle, style: context.t.heading),
              const SizedBox(height: AppDimens.xxs),
              Text(
                  on
                      ? AppStrings.proActiveBody(_pro.owned.value == AppConstants.proLifetime)
                      : widget.wanted == null
                          ? AppStrings.proBody
                          : AppStrings.proNeeded(widget.wanted!),
                  style: context.t.body.copyWith(color: context.c.inkSoft)),
            ]),
          ),
          const SectionTitle(AppStrings.proIncludes),
          Neu(
            child: Column(children: [
              for (final (i, (title, body)) in AppStrings.proList.indexed)
                ListRow(icon: _icons[i], title: title, subtitle: body),
            ]),
          ),
          const SizedBox(height: AppDimens.lg),
          if (!on) ..._plans(context),
          if (on && _pro.owned.value != AppConstants.proLifetime && _pro.sells)
            AppButton(
                label: AppStrings.manage,
                kind: ButtonKind.soft,
                onTap: Get.find<SettingsController>().platform.manageSubscription),
          const SizedBox(height: AppDimens.lg),
          Text(AppStrings.proFine, style: context.t.caption),
        ]);
      });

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
            for (final p in _pro.plans)
              Padding(
                  padding: const EdgeInsets.only(bottom: AppDimens.md), child: _plan(context, p)),
            Center(child: SectionLink(AppStrings.restoreBuy, onTap: _pro.restore)),
          ],
      };

  Widget _plan(BuildContext context, ProPlan p) => Neu(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(AppStrings.planName(p.id), style: context.t.strong)),
            Text(p.price, style: context.t.amount),
          ]),
          Text(AppStrings.planLine(p.id, p.price, p.trialDays), style: context.t.caption),
          const SizedBox(height: AppDimens.sm),
          AppButton(
              label: p.trialDays > 0 ? AppStrings.startTrial(p.trialDays) : AppStrings.buy,
              kind: p.id == AppConstants.proYearly ? ButtonKind.primary : ButtonKind.soft,
              busy: _pro.buying.value,
              onTap: () => _pro.buy(p)),
        ]),
      );
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/asset_controller.dart';
import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import 'assets_tab.dart';
import 'loan_page.dart';
import 'papers_page.dart';

class PropertyPage extends StatelessWidget {
  const PropertyPage(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>(), assets = Get.find<AssetController>();
    return Obx(() {
      store.version.value;
      final a = store.asset(id);
      if (a == null) return const AppPage(title: '', children: []);
      final v = store.property(a);
      final home = a.type == AssetType.property;
      final gap = v.emi - v.rentThisMonth;
      return AppPage(
        title: a.name,
        actions: [
          AppIconButton(
              icon: Icons.edit_rounded,
              label: AppStrings.editAsset,
              onTap: () => openAssetSheet(a)),
        ],
        children: [
          Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppStrings.yourShare, style: context.t.label),
              FittedBox(
                  child: Text(Fmt.money(v.share),
                      style: context.t.display
                          .copyWith(color: v.share < 0 ? context.c.overdue : null))),
              const SizedBox(height: AppDimens.sm),
              AppProgress(v.shareRatio),
              const SizedBox(height: AppDimens.sm),
              Fact(AppStrings.currentValue, Fmt.money(a.value)),
              Fact(AppStrings.loanOnIt, v.loans.isEmpty ? AppStrings.noLoan : Fmt.money(v.owed)),
            ]),
          ),
          if (v.loans.isNotEmpty) ...[
            SectionTitle(AppStrings.loans),
            Neu(
              child: Column(children: [
                for (final l in v.loans)
                  ListRow(
                    icon: AppIcons.loan(l.loan.category),
                    title: l.loan.name,
                    subtitle: l.loan.lender,
                    trailing:
                        Text(Fmt.money(l.schedule.outstanding), style: context.t.amount),
                    onTap: () => Get.to(() => LoanPage(l.loan.id)),
                  ),
                Fact(AppStrings.emiMonth, Fmt.money(v.emi)),
              ]),
            ),
          ],
          if (home) ...[
            SectionTitle(AppStrings.rentReceived),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Fact(AppStrings.rentMonth, Fmt.money(v.rentThisMonth)),
                if (v.emi > 0 && v.rentThisMonth > 0)
                  Fact(gap >= 0 ? AppStrings.afterRent : AppStrings.rentOver,
                      Fmt.money(gap.abs()),
                      strong: true),
                Fact(AppStrings.rentYear, Fmt.money(v.rentLastYear)),
                Fact(AppStrings.yieldLabel, Fmt.rate((v.rentYield * 1000).round() / 10)),
                if (store.unlinkedRent > 0) ...[
                  const SizedBox(height: AppDimens.sm),
                  Text(AppStrings.unlinkedRent(store.unlinkedRent), style: context.t.caption),
                  const SizedBox(height: AppDimens.xs),
                  AppButton(
                      label: AppStrings.linkRent,
                      kind: ButtonKind.soft,
                      onTap: () => store.repo.linkRent(store.rentCategory!.id, a.id)),
                ],
              ]),
            ),
          ],
          SectionTitle(AppStrings.projection),
          Neu(
            child: Column(children: [
              for (final y in assets.projection(a)) Fact(Fmt.monthYear(y.date), Fmt.money(y.value)),
            ]),
          ),
          const SizedBox(height: AppDimens.lg),
          Neu(
              child: PapersRow(
                  store.papers.where((p) => p.paper.assetId == a.id).toList(),
                  onTap: () => Get.to(() => PapersPage(assetId: a.id)))),
        ],
      );
    });
  }
}

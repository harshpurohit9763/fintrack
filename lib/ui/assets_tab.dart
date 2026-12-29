import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/asset_controller.dart';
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
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'papers_page.dart';
import 'property_page.dart';

class AssetsTab extends StatelessWidget {
  const AssetsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final a = Get.find<AssetController>();
    return Obx(() {
      a.store.version.value;
      final assets = a.store.assets;
      return TabPage(
        title: AppStrings.assets,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded,
              label: AppStrings.addAsset,
              primary: true,
              onTap: () => openAssetSheet()),
        ],
        children: [
          ...assets.isEmpty
            ? <Widget>[
                EmptyState(
                    icon: Icons.apartment_rounded,
                    title: AppStrings.noAssets,
                    body: AppStrings.noAssetsBody,
                    action: AppStrings.addAsset,
                    onAction: () => openAssetSheet()),
              ]
            : [
                Glass(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(AppStrings.worthNow, style: context.t.label),
                    FittedBox(
                        child:
                            Text(Fmt.money(a.store.totalAssets), style: context.t.display)),
                    Text(AppStrings.inYears(a.years.value, Fmt.money(a.projectedTotal)),
                        style: context.t.strong.copyWith(color: context.c.income)),
                    const SizedBox(height: AppDimens.md),
                    AppSegmented<int>(
                        options: AppConstants.projectionChoices,
                        value: a.years.value,
                        text: AppStrings.yearsLabel,
                        onChanged: (v) => a.years.value = v),
                  ]),
                ),
                const SizedBox(height: AppDimens.lg),
                for (final x in assets) _AssetCard(a, x),
              ],
          if (assets.isEmpty) const SizedBox(height: AppDimens.lg),
          Neu(child: PapersRow(a.store.papers, onTap: () => Get.to(() => const PapersPage()))),
        ],
      );
    });
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard(this.a, this.x);
  final AssetController a;
  final Asset x;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimens.lg),
        child: Neu(
          onTap: () => x.type == AssetType.property || x.loanId != null
              ? Get.to(() => PropertyPage(x.id))
              : openAssetSheet(x),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ListRow(
              icon: AppIcons.asset(x.type),
              title: x.name,
              subtitle:
                  '${AppStrings.assetType(x.type)}, ${AppStrings.changesBy(x.growth)}',
            ),
            FittedBox(child: Text(Fmt.money(x.value), style: context.t.title)),
            Text('${AppStrings.valuedOn} ${Fmt.day(x.valuedOn)}', style: context.t.caption),
            if (x.note.isNotEmpty) Text(x.note, style: context.t.caption),
            const SizedBox(height: AppDimens.sm),
            for (final y in a.projection(x))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppDimens.xxs),
                child: Row(children: [
                  Expanded(child: Text(Fmt.monthYear(y.date), style: context.t.label)),
                  Text(AppStrings.gain(y.gain),
                      style: context.t.caption.copyWith(color: y.gain < 0 ? context.c.spend : context.c.income)),
                  const SizedBox(width: AppDimens.sm),
                  Text(Fmt.money(y.value), style: context.t.amount),
                ]),
              ),
          ]),
        ),
      );
}

Future<void> openAssetSheet([Asset? editing, FormDraft? draft, VoidCallback? onSaved]) => AppOverlay.sheet(
      title: editing == null ? AppStrings.addAsset : AppStrings.editAsset,
      child: GetBuilder<AssetForm>(
        init: AssetForm(Get.find(), editing, draft),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppSelect<AssetType>(
                label: AppStrings.assetKind,
                value: f.type.value,
                options: AssetType.values,
                text: AppStrings.assetType,
                icon: AppIcons.asset,
                onChanged: (t) => f.type.value = t),
            AppField(
                label: AppStrings.assetName,
                controller: f.name,
                hint: AppStrings.assetNameHint,
                error: e['name']),
            AppField(
                label: AppStrings.currentValue,
                controller: f.value,
                money: true,
                error: e['value']),
            AppDateField(
                label: AppStrings.valuedOn,
                value: f.valuedOn.value,
                first: addMonths(f.store.now, -AppConstants.maxTenureMonths),
                last: f.store.now,
                onChanged: (d) => f.valuedOn.value = d),
            AppField(
                label: AppStrings.growth,
                controller: f.growth,
                decimal: true,
                suffix: AppStrings.perYear,
                error: e['growth']),
            if (f.canLink && f.linkable.isNotEmpty) ...[
              AppSelect<LoanView?>(
                  label: AppStrings.loanOnIt,
                  value: f.loan.value,
                  empty: AppStrings.noLoan,
                  options: f.linkable,
                  text: (l) => l!.loan.name,
                  hint: AppStrings.optional,
                  onChanged: (l) => f.loan.value = l),
              if (f.loan.value != null) ...[
                AppButton(
                    label: AppStrings.unlinkLoan,
                    kind: ButtonKind.soft,
                    onTap: () => f.loan.value = null),
                const SizedBox(height: AppDimens.md),
              ],
            ],
            AppField(label: AppStrings.note, controller: f.note, hint: AppStrings.optional),
            AppButton(
                label: AppStrings.save,
                onTap: () async {
                  if (!await f.save()) return;
                  Get.back();
                  onSaved?.call();
                }),
            if (editing != null) ...[
              const SizedBox(height: AppDimens.md),
              AppButton(
                  label: AppStrings.delete,
                  kind: ButtonKind.soft,
                  onTap: () async {
                    if (!await f.delete()) return;
                    Get.until((r) => r.isFirst);
                  }),
            ],
          ]);
        }),
      ),
    );

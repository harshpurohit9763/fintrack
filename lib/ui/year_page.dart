import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';

class YearPage extends StatefulWidget {
  const YearPage({super.key});
  @override
  State<YearPage> createState() => _YearPageState();
}

class _YearPageState extends State<YearPage> {
  final _store = Get.find<FinanceStore>();
  final _settings = Get.find<SettingsController>();
  int? _year;

  @override
  Widget build(BuildContext context) => Obx(() {
        _store.version.value;
        final years = _store.financialYears;
        final year = years.contains(_year) ? _year! : years.first;
        final y = _store.financialYear(year);
        return AppPage(
          title: AppStrings.yearSummary,
          bottom: AppButton(
              label: AppStrings.savePdf,
              icon: Icons.picture_as_pdf_rounded,
              busy: _settings.busy.value,
              onTap: () => _settings.exportYearPdf(y)),
          children: [
            AppSelect<int>(
                label: AppStrings.year,
                value: year,
                options: years,
                text: AppStrings.yearName,
                hint: AppStrings.yearSpan(year),
                onChanged: (v) => setState(() => _year = v)),
            Glass(
              child: Column(children: [
                Fact(AppStrings.interestPaidYear, Fmt.money(y.interest), strong: true),
                Fact(AppStrings.principalPaidYear, Fmt.money(y.principal), strong: true),
                Fact(AppStrings.rentReceived, Fmt.money(y.rentTotal), strong: true),
              ]),
            ),
            const SectionTitle(AppStrings.loansPaid),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (y.loans.isEmpty) Text(AppStrings.noneInYear, style: context.t.body),
                for (final l in y.loans) ...[
                  ListRow(
                      icon: AppIcons.loan(l.loan.loan.category),
                      title: l.loan.loan.name,
                      subtitle: l.loan.loan.lender),
                  Fact(AppStrings.interestPaidYear, Fmt.money(l.interest)),
                  Fact(AppStrings.principalPaidYear, Fmt.money(l.principal)),
                ],
              ]),
            ),
            const SectionTitle(AppStrings.rentReceived),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (y.rent.isEmpty) Text(AppStrings.noneInYear, style: context.t.body),
                for (final r in y.rent.entries) Fact(r.key, Fmt.money(r.value)),
              ]),
            ),
            const SectionTitle(AppStrings.money),
            Neu(
              child: Column(children: [
                Fact(AppStrings.income, Fmt.money(y.income)),
                Fact(AppStrings.spentOutside, Fmt.money(y.spend)),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
            Text(AppStrings.yearNote, style: context.t.caption),
          ],
        );
      });
}

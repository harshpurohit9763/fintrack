import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/pro_feature.dart';
import '../services/family_share.dart';
import 'pro_page.dart';

/// Everyone's totals side by side. Others arrive as files, never on their own.
class FamilyPage extends StatelessWidget {
  const FamilyPage({super.key});

  static void _share() =>
      AppOverlay.sheet<void>(title: AppStrings.shareMine, child: const _ShareForm());

  static Future<void> _add() async {
    if (!await allowPro(ProFeature.family)) return;
    final file = await Get.find<SettingsController>().pickBackup();
    if (file != null) {
      AppOverlay.sheet<void>(title: AppStrings.addFamily, child: _OpenForm(file));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final home = Household.of(store, me: AppStrings.me);
      final month = store.now.monthStart, last = addMonths(month, -1);
      return AppPage(title: AppStrings.family, children: [
        if (store.family.isEmpty)
          Neu(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppStrings.familyTitle, style: context.t.heading),
              const SizedBox(height: AppDimens.xs),
              Text(AppStrings.familyBody, style: context.t.body),
              const SizedBox(height: AppDimens.sm),
              Text(AppStrings.familyPrivate, style: context.t.caption),
            ]),
          )
        else ...[
          Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(AppStrings.homeWorth, style: context.t.label),
              FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(Fmt.money(home.worth), style: context.t.display)),
              const SizedBox(height: AppDimens.sm),
              Fact(AppStrings.homeOwned, Fmt.money(home.owned)),
              Fact(AppStrings.homeOwed, Fmt.money(home.debt)),
              Fact(AppStrings.homeEmis, Fmt.money(home.emis)),
            ]),
          ),
          for (final m in [month, last]) ...[
            SectionTitle(Fmt.month(m)),
            Neu(
              child: Column(children: [
                Fact(AppStrings.income, Fmt.money(home.month(m).$1)),
                Fact(AppStrings.homeOut, Fmt.money(home.month(m).$2)),
                Fact(AppStrings.homeSaved, Fmt.money(home.month(m).$1 - home.month(m).$2),
                    strong: true),
              ]),
            ),
          ],
          if (home.loans.isNotEmpty) ...[
            SectionTitle(AppStrings.loans),
            Neu(
              child: Column(children: [
                for (final (l, who) in home.loans)
                  ListRow(
                    icon: Icons.account_balance_rounded,
                    title: l.name,
                    subtitle: [
                      who.join(' + '),
                      if (l.due case final d?) AppStrings.nextIs(Fmt.day(d)),
                    ].join(', '),
                    trailing: Text(Fmt.money(l.left), style: context.t.amount),
                  ),
              ]),
            ),
            if (home.loans.any((l) => l.$2.length > 1)) ...[
              const SizedBox(height: AppDimens.xs),
              Text(AppStrings.jointOnce, style: context.t.caption),
            ],
          ],
          SectionTitle(AppStrings.familyMembers),
          Neu(
            child: Column(children: [
              for (final f in store.family)
                ListRow(
                  icon: Icons.person_rounded,
                  title: f.person,
                  subtitle: AppStrings.asOfFile(Fmt.day(f.madeOn)),
                  trailing: AppIconButton(
                      icon: Icons.delete_outline_rounded,
                      label: AppStrings.remove,
                      onTap: () async {
                        if (await AppOverlay.confirm(
                            title: AppStrings.removeFamily(f.person),
                            body: AppStrings.removeFamilyBody,
                            action: AppStrings.remove,
                            danger: true)) {
                          await store.repo.deleteFamily(f.source);
                        }
                      }),
                ),
            ]),
          ),
          const SizedBox(height: AppDimens.xs),
          Text(AppStrings.familyNewer, style: context.t.caption),
        ],
        const SizedBox(height: AppDimens.lg),
        AppButton(
            label: AppStrings.shareMine, icon: Icons.upload_file_rounded, onTap: _share),
        const SizedBox(height: AppDimens.sm),
        AppButton(
            label: AppStrings.addFamily,
            kind: ButtonKind.soft,
            icon: Icons.person_add_rounded,
            onTap: _add),
      ]);
    });
  }
}

class _ShareForm extends StatefulWidget {
  const _ShareForm();
  @override
  State<_ShareForm> createState() => _ShareFormState();
}

class _ShareFormState extends State<_ShareForm> {
  final _s = Get.find<SettingsController>();
  late final _name = TextEditingController(text: _s.store.settings['familyName'] ?? '');
  final _pass = TextEditingController();
  final _parts = FamilyPart.values.toSet();
  String? _errName, _errPass;

  @override
  void dispose() {
    _name.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() {
      _errName = _name.text.trim().isEmpty ? AppStrings.errFamilyName : null;
      _errPass = _pass.text.length < AppConstants.minPassphrase
          ? AppStrings.errPassphrase(AppConstants.minPassphrase)
          : null;
    });
    if (_errName != null || _errPass != null) return;
    if (await _s.shareFamily(_name.text.trim(), _parts, _pass.text) && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppField(
            label: AppStrings.yourName,
            controller: _name,
            error: _errName,
            onChanged: (_) => setState(() => _errName = null)),
        Text(AppStrings.whatToShare, style: context.t.label),
        const SizedBox(height: AppDimens.xs),
        for (final p in FamilyPart.values) ...[
          AppSwitchRow(
              label: AppStrings.familyPart(p),
              value: _parts.contains(p),
              onChanged: (on) => setState(() => on ? _parts.add(p) : _parts.remove(p))),
          const SizedBox(height: AppDimens.xs),
        ],
        AppField(
            label: AppStrings.familyPass,
            controller: _pass,
            obscure: true,
            hint: AppStrings.familyPassHint,
            error: _errPass,
            onChanged: (_) => setState(() => _errPass = null)),
        Obx(() => AppButton(
            label: AppStrings.saveFamilyFile,
            busy: _s.busy.value,
            onTap: _parts.isEmpty ? null : _go)),
      ]);
}

class _OpenForm extends StatefulWidget {
  const _OpenForm(this.file);
  final Uint8List file;
  @override
  State<_OpenForm> createState() => _OpenFormState();
}

class _OpenFormState extends State<_OpenForm> {
  final _s = Get.find<SettingsController>();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppField(
            label: AppStrings.familyPass,
            controller: _pass,
            obscure: true,
            hint: AppStrings.familyPassAsk),
        Obx(() => AppButton(
            label: AppStrings.addFamily,
            busy: _s.busy.value,
            onTap: () async {
              if (await _s.addFamily(widget.file, _pass.text) && context.mounted) {
                Navigator.pop(context);
              }
            })),
      ]);
}

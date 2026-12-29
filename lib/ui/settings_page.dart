import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/finance_store.dart';
import '../controllers/money_controller.dart';
import '../controllers/pro_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import 'about_page.dart';
import 'categories_page.dart';
import 'pro_page.dart';
import 'recurring_sheet.dart';
import 'shell.dart';
import 'split_page.dart';
import 'year_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsController>();
    final store = Get.find<FinanceStore>();
    final chat = Get.find<ChatController>();
    String hour(int h) => '${h.toString().padLeft(2, '0')}:00';
    return Obx(() {
      store.version.value;
      return AppPage(title: AppStrings.settings, children: [
        if (ProController.to.sells) ...[
          Neu(
            child: ListRow(
                icon: Icons.workspace_premium_rounded,
                title: AppStrings.pro,
                subtitle: ProController.to.isPro ? AppStrings.proActive : AppStrings.proTitle,
                onTap: () => Get.to(() => const ProPage())),
          ),
          const SizedBox(height: AppDimens.lg),
        ],
        Text(AppStrings.appearance, style: context.t.heading),
        const SizedBox(height: AppDimens.sm),
        AppSegmented<ThemeMode>(
            options: ThemeMode.values,
            value: s.themeMode,
            text: (m) => switch (m) {
                  ThemeMode.system => AppStrings.system,
                  ThemeMode.light => AppStrings.lightMode,
                  ThemeMode.dark => AppStrings.darkMode,
                },
            onChanged: s.setTheme),
        const SectionTitle(AppStrings.savings),
        Neu(
          child: Column(children: [
            ListRow(
              icon: Icons.savings_rounded,
              title: AppStrings.savingTarget,
              subtitle: store.savingTarget == null
                  ? AppStrings.notSet
                  : Fmt.money(store.savingTarget!),
              onTap: () => AppOverlay.sheet(
                  title: AppStrings.savingTarget, child: _TargetEditor(store.savingTarget)),
            ),
            ListRow(
              icon: Icons.pie_chart_rounded,
              title: AppStrings.splitTitle,
              subtitle: AppStrings.splitSettingsHint,
              onTap: () => Get.to(() => const SplitPage()),
            ),
            ListRow(
              icon: Icons.category_rounded,
              title: AppStrings.categories,
              onTap: () => Get.to(() => const CategoriesPage()),
            ),
          ]),
        ),
        if (store.recurrings.isNotEmpty) ...[
          const SectionTitle(AppStrings.repeating),
          Neu(
            child: Column(children: [
              for (final r in store.recurrings)
                ListRow(
                  icon: AppIcons.named(store.category(r.categoryId)?.icon ?? ''),
                  title: store.billName(r),
                  subtitle: '${Fmt.money(store.estimate(r))}, ${Fmt.day(r.nextDate)}',
                  onTap: () => openRecurringSheet(r),
                  trailing: AppIconButton(
                      icon: Icons.close_rounded,
                      label: AppStrings.stop,
                      onTap: () => Get.find<MoneyController>().stopRecurring(r)),
                ),
            ]),
          ),
        ],
        const SectionTitle(AppStrings.reminders),
        Neu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ListRow(
              icon: Icons.schedule_rounded,
              title: AppStrings.reminderTime,
              subtitle: hour(s.reminderHour),
              onTap: () async {
                final h = await AppOverlay.pick<int>(
                    title: AppStrings.reminderTime,
                    options: [for (var i = 6; i <= 22; i++) i],
                    label: hour,
                    selected: s.reminderHour);
                if (h != null) s.setReminderHour(h);
              },
            ),
            ListRow(
                icon: Icons.notifications_active_rounded,
                title: AppStrings.testReminder,
                onTap: s.testReminder),
            Text(AppStrings.batteryHint, style: context.t.caption),
          ]),
        ),
        const SectionTitle(AppStrings.privacy),
        Neu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppSwitchRow(
                label: AppStrings.appLock,
                hint: AppStrings.appLockHint,
                value: s.lockOn,
                onChanged: s.setLock),
            const SizedBox(height: AppDimens.sm),
            AppSwitchRow(
                label: AppStrings.hideScreen,
                hint: AppStrings.hideScreenHint,
                value: s.privateScreen,
                onChanged: s.setPrivateScreen),
            const SizedBox(height: AppDimens.sm),
            AppSwitchRow(
                label: AppStrings.widget,
                hint: AppStrings.widgetHint,
                value: s.widgetOn,
                onChanged: s.setWidget),
            const SizedBox(height: AppDimens.sm),
            Text(AppStrings.offline, style: context.t.caption),
          ]),
        ),
        const SectionTitle(AppStrings.data),
        Neu(
          child: Column(children: [
            ListRow(
                icon: Icons.lock_rounded,
                title: AppStrings.backup,
                subtitle: AppStrings.backupHint,
                onTap: () => AppOverlay.sheet(
                    title: AppStrings.backup, child: const _PassphraseForm())),
            ListRow(
                icon: Icons.restore_rounded,
                title: AppStrings.restore,
                onTap: () async {
                  final file = await s.pickBackup();
                  if (file != null) {
                    AppOverlay.sheet(
                        title: AppStrings.restore, child: _PassphraseForm(file: file));
                  }
                }),
            ListRow(
                icon: Icons.summarize_rounded,
                title: AppStrings.yearSummary,
                onTap: () => Get.to(() => const YearPage())),
            ListRow(
                icon: Icons.table_chart_rounded,
                title: AppStrings.exportCsv,
                subtitle: AppStrings.exportCsvHint,
                onTap: s.exportCsv),
            if (chat.state.value == AiState.missing)
              ListRow(
                  icon: Icons.memory_rounded,
                  title: AppStrings.addModel,
                  subtitle: AppStrings.modelMissingBody,
                  onTap: () {
                    Get.back();
                    Shell.tab.value = Shell.chatTab;
                    chat.importModel();
                  }),
            if (chat.state.value == AiState.idle)
              ListRow(
                  icon: Icons.memory_rounded,
                  title: AppStrings.aiModel,
                  subtitle: Fmt.modelName(chat.modelFile.value),
                  trailing: AppIconButton(
                      icon: Icons.delete_outline_rounded,
                      label: AppStrings.remove,
                      onTap: chat.removeModel)),
          ]),
        ),
        const SizedBox(height: AppDimens.lg),
        Neu(
          child: ListRow(
              icon: Icons.info_rounded,
              title: AppStrings.aboutApp,
              subtitle: AppStrings.privacyPolicy,
              onTap: () => Get.to(() => const AboutPage())),
        ),
      ]);
    });
  }
}

class _TargetEditor extends StatefulWidget {
  const _TargetEditor(this.value);
  final int? value;
  @override
  State<_TargetEditor> createState() => _TargetEditorState();
}

class _TargetEditorState extends State<_TargetEditor> {
  late final _c = TextEditingController(text: Fmt.input(widget.value));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppField(
            label: AppStrings.savingTarget, controller: _c, money: true, autofocus: true),
        AppButton(
            label: AppStrings.save,
            onTap: () {
              Get.find<SettingsController>().setSavingTarget(Fmt.parseMoney(_c.text));
              Navigator.pop(context);
            }),
      ]);
}

/// Makes a backup, or restores [file] when one is given.
class _PassphraseForm extends StatefulWidget {
  const _PassphraseForm({this.file});
  final Uint8List? file;
  @override
  State<_PassphraseForm> createState() => _PassphraseFormState();
}

class _PassphraseFormState extends State<_PassphraseForm> {
  final _s = Get.find<SettingsController>();
  final _one = TextEditingController();
  final _two = TextEditingController();
  String? _errOne, _errTwo;

  bool get _restoring => widget.file != null;

  @override
  void dispose() {
    _one.dispose();
    _two.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_restoring) {
      if (!await AppOverlay.confirm(
          title: AppStrings.restoreConfirm,
          body: AppStrings.restoreBody,
          action: AppStrings.replace,
          danger: true)) {
        return;
      }
      if (await _s.restoreBackup(widget.file!, _one.text) && mounted) Navigator.pop(context);
      return;
    }
    setState(() {
      _errOne = _one.text.length < AppConstants.minPassphrase
          ? AppStrings.errPassphrase(AppConstants.minPassphrase)
          : null;
      _errTwo = _one.text != _two.text ? AppStrings.errMismatch : null;
    });
    if (_errOne != null || _errTwo != null) return;
    await _s.exportBackup(_one.text);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppField(
            label: AppStrings.passphrase,
            controller: _one,
            obscure: true,
            error: _errOne,
            onChanged: (_) => setState(() => _errOne = null),
            hint: _restoring ? null : AppStrings.passphraseHint),
        if (!_restoring)
          AppField(
              label: AppStrings.passphraseAgain,
              controller: _two,
              obscure: true,
              error: _errTwo,
            onChanged: (_) => setState(() => _errTwo = null)),
        Obx(() => AppButton(
            label: _restoring ? AppStrings.restore : AppStrings.createBackup,
            busy: _s.busy.value,
            onTap: _go)),
      ]);
}

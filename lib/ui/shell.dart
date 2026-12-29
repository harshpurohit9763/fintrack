import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../services/reminder_plan.dart';
import 'assets_tab.dart';
import 'cards_page.dart';
import 'chat_tab.dart';
import 'entry_sheet.dart';
import 'expected_page.dart';
import 'home_tab.dart';
import 'iou_page.dart';
import 'loan_page.dart';
import 'loans_tab.dart';
import 'money_tab.dart';
import 'papers_page.dart';
import 'settings_page.dart';

/// Tells a tab whether the nav bar is over it. The page below a Scaffold
/// cannot see the keyboard by itself.
class NavRoom extends InheritedWidget {
  const NavRoom({super.key, required this.shown, required super.child});
  final bool shown;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NavRoom>()?.shown ?? true;

  @override
  bool updateShouldNotify(NavRoom old) => old.shown != shown;
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  static final tab = 0.obs;
  static const chatTab = 4;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _tabs = [HomeTab(), LoansTab(), MoneyTab(), AssetsTab(), ChatTab()];
  static List<(IconData, String)> get _nav => [
    (Icons.grid_view_rounded, AppStrings.home),
    (Icons.account_balance_rounded, AppStrings.loans),
    (Icons.swap_vert_rounded, AppStrings.money),
    (Icons.apartment_rounded, AppStrings.assets),
    (Icons.forum_rounded, AppStrings.chat),
  ];
  final _built = <int>{0};

  @override
  void initState() {
    super.initState();
    final settings = Get.find<SettingsController>();
    final reminders = settings.reminders;
    final store = Get.find<FinanceStore>();
    reminders.onOpen = (t) {
      switch (t.kind) {
        case ReminderKind.emi || ReminderKind.prepay:
          if (store.loan(t.id) != null) Get.to(() => LoanPage(t.id));
        case ReminderKind.card:
          if (store.card(t.id) != null) Get.to(() => CardPage(t.id));
        case ReminderKind.iou:
          Get.to(() => const IouPage());
        case ReminderKind.income:
          Get.to(() => const ExpectedPage());
        case ReminderKind.paper:
          Get.to(() => const PapersPage());
        case ReminderKind.backup:
          Get.to(() => const SettingsPage());
        case ReminderKind.bill:
          Get.until((r) => r.isFirst);
          Shell.tab.value = 0;
      }
    };
    Future<void> shortcut() async {
      final kind = await settings.platform.takeShortcut();
      if (kind == null) return;
      await settings.whenUnlocked();
      openEntrySheet(kind: EntryKind.values.byName(kind));
    }

    settings.platform.onShortcut = shortcut;
    WidgetsBinding.instance.addPostFrameCallback((_) => shortcut());
    store.ready.value
        ? reminders.openLaunchReminder()
        : once(store.ready, (_) => reminders.openLaunchReminder());
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        final i = Shell.tab.value;
        _built.add(i);
        final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
        return PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (did, _) {
            if (!did) Shell.tab.value = 0;
          },
          child: Scaffold(
            body: NavRoom(
              shown: !keyboard,
              child: AppBackground(
                child: Stack(children: [
                IndexedStack(index: i, sizing: StackFit.expand, children: [
                  for (final (n, t) in _tabs.indexed)
                    _built.contains(n) ? t : const SizedBox.shrink(),
                ]),
                if (!keyboard)
                  Positioned(
                    left: AppDimens.lg,
                    right: AppDimens.lg,
                    bottom: MediaQuery.paddingOf(context).bottom + AppDimens.sm,
                    child: Glass(
                      radius: AppDimens.rNav,
                      padding: const EdgeInsets.all(AppDimens.xxs),
                      child: SizedBox(
                        height: AppDimens.nav - AppDimens.xs,
                        child: Row(children: [
                          for (final (n, t) in _nav.indexed) Expanded(child: _item(n, t, n == i)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            )),
          ),
        );
      });

  Widget _item(int n, (IconData, String) t, bool on) => Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Shell.tab.value = n,
          child: AnimatedContainer(
            duration: AppDimens.fast,
            decoration: BoxDecoration(
                color: on ? context.c.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimens.rNav - AppDimens.xxs)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(t.$1,
                  size: AppDimens.iconMd, color: on ? context.c.onPrimary : context.c.inkSoft),
              Text(t.$2,
                  textScaler: TextScaler.noScaling,
                  style: context.t.caption
                      .copyWith(color: on ? context.c.onPrimary : context.c.inkSoft)),
            ]),
          ),
        ),
      );
}

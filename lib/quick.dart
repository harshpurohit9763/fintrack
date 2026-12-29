import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'controllers/card_controller.dart';
import 'controllers/finance_store.dart';
import 'controllers/money_controller.dart';
import 'controllers/prefs.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/app_strings.dart';
import 'core/lang.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/surfaces.dart';
import 'data/open_database.dart';
import 'data/repository.dart';
import 'services/lock_service.dart';
import 'services/outside_sync.dart';
import 'services/platform_service.dart';
import 'services/reminder_service.dart';
import 'ui/quick_sheet.dart';

/// Starts the pop-up form in its own window, without the rest of the app.
Future<void> runQuick() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final platform = PlatformService();
  try {
    final repo = Repository(await openAppDatabase());
    final store = Get.put(FinanceStore(repo), permanent: true);
    Get.put(MoneyController(store), permanent: true);
    Get.put(CardController(store), permanent: true);
    if (!store.ready.value) await store.ready.stream.first;
    await platform.setPrivateScreen(store.privateScreen);
    Glass.overHome = true;
    runApp(QuickApp(platform));
  } catch (e) {
    debugPrint('Quick add failed to start: $e');
    // The app itself explains what is wrong.
    await platform.openApp();
  }
}

class QuickApp extends StatefulWidget {
  const QuickApp(this.platform, {super.key});
  final PlatformService platform;
  @override
  State<QuickApp> createState() => _QuickAppState();
}

class _QuickAppState extends State<QuickApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final saved = await openQuickSheet(unlock: LockService().unlock);
    if (saved) {
      await widget.platform.undim();
      final store = Get.find<FinanceStore>();
      await Future.wait([
        syncOutside(store.repo, also: ReminderService().syncAll),
        Future<void>.delayed(AppConstants.quickToast),
      ]);
    }
    await widget.platform.close();
  }

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: AppStrings.quickAdd,
          debugShowCheckedModeBanner: false,
          locale: Lang.locale,
          supportedLocales: Lang.locales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: Get.find<FinanceStore>().themeMode,
        home: const SizedBox.expand(),
      );
}

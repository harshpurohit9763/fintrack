import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'controllers/finance_store.dart';
import 'controllers/prefs.dart';
import 'controllers/settings_controller.dart';
import 'core/constants/app_strings.dart';
import 'core/lang.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/controls.dart';
import 'core/widgets/display.dart';
import 'core/widgets/surfaces.dart';
import 'ui/shell.dart';
import 'ui/welcome_page.dart';

class FinTrackApp extends StatelessWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    return Obx(() => GetMaterialApp(
          title: AppStrings.app,
          debugShowCheckedModeBanner: false,
          locale: Lang.locale,
          supportedLocales: Lang.locales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          home: const _Home(),
          builder: (context, child) => _Gate(child: child!),
        ));
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  /// Deleting the last item must not bring the welcome back.
  bool _inside = false;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      if (!store.ready.value) return const SizedBox.shrink();
      _inside = _inside || !store.needsWelcome;
      return _inside ? const Shell() : const WelcomePage();
    });
  }
}

/// Covers the whole app, sheets included, until data is ready and unlocked.
class _Gate extends StatelessWidget {
  const _Gate({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    final settings = Get.find<SettingsController>();
    return Obx(() {
      final locked = settings.locked.value;
      final hidden = !store.ready.value || locked;
      return Stack(children: [
        ExcludeSemantics(excluding: hidden, child: Offstage(offstage: hidden, child: child)),
        if (hidden)
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: AppBackground(
                child: locked
                    ? Center(
                        child: Padding(
                          padding: AppDimens.page,
                          child: Glass(
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              const IconBadge(Icons.lock_rounded),
                              const SizedBox(height: AppDimens.md),
                              Text(AppStrings.lockedTitle, style: context.t.heading),
                              const SizedBox(height: AppDimens.lg),
                              AppButton(label: AppStrings.unlock, onTap: settings.unlock),
                            ]),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
      ]);
    });
  }
}

/// Shown where a widget fails to draw, in place of Flutter's grey box.
class BrokenPart extends StatelessWidget {
  const BrokenPart({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Padding(padding: AppDimens.card, child: Text(AppStrings.errorTitle)),
      );
}

class StartupFailedApp extends StatelessWidget {
  const StartupFailedApp({super.key, required this.keyMissing});

  /// The database is there but the key that opens it is not.
  final bool keyMissing;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: Scaffold(
          body: AppBackground(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: AppDimens.page,
                  child: EmptyState(
                      icon: Icons.lock_reset_rounded,
                      title: AppStrings.startupFailed,
                      body: keyMissing
                          ? AppStrings.startupNoKey
                          : AppStrings.startupFailedBody),
                ),
              ),
            ),
          ),
        ),
      );
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app.dart';
import 'controllers/asset_controller.dart';
import 'controllers/card_controller.dart';
import 'controllers/chat_controller.dart';
import 'controllers/finance_store.dart';
import 'controllers/iou_controller.dart';
import 'controllers/loan_controller.dart';
import 'controllers/money_controller.dart';
import 'controllers/pro_controller.dart';
import 'controllers/settings_controller.dart';
import 'core/lang.dart';
import 'data/database.dart';
import 'data/open_database.dart';
import 'data/repository.dart';
import 'quick.dart';
import 'services/ai_service.dart';
import 'services/backup_service.dart';
import 'services/finance_tools.dart';
import 'services/key_service.dart';
import 'services/lock_service.dart';
import 'services/platform_service.dart';
import 'services/reminder_service.dart';

/// Entry point of QuickActivity.
@pragma('vm:entry-point')
Future<void> quickMain() => runQuick();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kReleaseMode) ErrorWidget.builder = (_) => const BrokenPart();
  try {
    await registerServices(await openAppDatabase());
  } catch (e) {
    debugPrint('Startup failed: $e');
    await Lang.use(Lang.resolve(null));
    runApp(StartupFailedApp(keyMissing: e is KeyMissingException));
    return;
  }
  runApp(const FinTrackApp());
}

Future<void> registerServices(AppDatabase db) async {
  final platform = PlatformService();
  final reminders = ReminderService();
  await reminders.init();
  final repo = Repository(db);
  final store = Get.put(FinanceStore(repo), permanent: true);
  final settings = Get.put(
      SettingsController(store, platform, reminders, LockService(), BackupService(repo)),
      permanent: true);
  Get.put(LoanController(store), permanent: true);
  Get.put(MoneyController(store), permanent: true);
  Get.put(AssetController(store), permanent: true);
  Get.put(CardController(store), permanent: true);
  Get.put(IouController(store), permanent: true);
  Get.put(ProController(), permanent: true);
  Get.lazyPut(() => ChatController(AiService(FinanceTools(store)), platform, settings),
      fenix: true);
}

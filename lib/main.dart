import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'controllers/asset_controller.dart';
import 'controllers/chat_controller.dart';
import 'controllers/finance_store.dart';
import 'controllers/loan_controller.dart';
import 'controllers/money_controller.dart';
import 'controllers/settings_controller.dart';
import 'core/constants/app_constants.dart';
import 'data/database.dart';
import 'data/repository.dart';
import 'services/ai_service.dart';
import 'services/backup_service.dart';
import 'services/finance_tools.dart';
import 'services/key_service.dart';
import 'services/lock_service.dart';
import 'services/platform_service.dart';
import 'services/reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, AppConstants.dbFile));
    final key = await KeyService().databaseKey(databaseExists: file.existsSync());
    final db = AppDatabase.encrypted(file, key);
    await db.customSelect('SELECT 1').get();
    await registerServices(db);
  } catch (e) {
    debugPrint('Startup failed: $e');
    runApp(const StartupFailedApp());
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
  Get.lazyPut(() => ChatController(AiService(FinanceTools(store)), platform, settings),
      fenix: true);
}

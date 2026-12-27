import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_constants.dart';
import '../services/key_service.dart';
import 'database.dart';

/// Opens the one database of this phone, for the app and for reminder buttons.
Future<AppDatabase> openAppDatabase() async {
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, AppConstants.dbFile));
  final key = await KeyService().databaseKey(databaseExists: file.existsSync());
  final db = AppDatabase.encrypted(file, key);
  await db.customSelect('SELECT 1').get();
  return db;
}

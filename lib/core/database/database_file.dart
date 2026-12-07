import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// File name of the LifeOS database in the app documents directory.
const databaseFileName = 'lifeos.sqlite';

/// The LifeOS database file. It may not exist yet on first start.
Future<File> lifeosDatabaseFile() async {
  final folder = await getApplicationDocumentsDirectory();
  return File(p.join(folder.path, databaseFileName));
}

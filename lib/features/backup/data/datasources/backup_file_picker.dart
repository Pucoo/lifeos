import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// The system dialogs to save and open a backup file. Tests replace it.
abstract interface class BackupFilePicker {
  /// Shows a "save as" dialog for [bytes]. Returns false when cancelled.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Shows an "open file" dialog. Returns the file's bytes, or null when
  /// cancelled.
  Future<Uint8List?> open();
}

/// [BackupFilePicker] on top of the `file_picker` package (Storage Access
/// Framework on Android).
class SystemBackupFilePicker implements BackupFilePicker {
  const SystemBackupFilePicker();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/vnd.sqlite3',
    );
    return uri != null;
  }

  @override
  Future<Uint8List?> open() async {
    final file = await FilePicker.pickFile();
    return file?.readAsBytes();
  }
}

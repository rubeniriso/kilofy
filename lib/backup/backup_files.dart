import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';
import 'package:share_plus/share_plus.dart';

/// A JSON file chosen to restore a backup or import a routine.
class PickedBackup {
  const PickedBackup(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// A file in the weekly backup folder.
class FolderEntry {
  const FolderEntry(this.name, this.uri);

  final String name;
  final String uri;
}

/// The weekly folder can't be written. It must be chosen again.
class FolderLostException implements Exception {
  const FolderLostException([this.cause]);

  final Object? cause;
}

/// System file pickers, the share sheet and the weekly backup folder.
/// Tests pass a fake.
abstract class BackupFiles {
  /// Opens the system save dialog. Returns false when cancelled.
  Future<bool> saveAs(String name, Uint8List bytes);

  /// Opens the share sheet with the file.
  Future<void> share(String name, Uint8List bytes);

  /// Opens the system file picker for a JSON file: a backup or a routine
  /// template. Null when cancelled.
  Future<PickedBackup?> pickBackup();

  /// Asks for a folder the app may keep writing to. Null when cancelled.
  Future<FolderEntry?> pickFolder();

  /// Writes a file in [folderUri]. Throws [FolderLostException] when the
  /// folder is gone or its permission was taken away.
  Future<void> writeToFolder(String folderUri, String name, Uint8List bytes);

  Future<List<FolderEntry>> listFolder(String folderUri);

  Future<void> delete(FolderEntry entry);
}

const _mime = 'application/json';

/// Android uses the Storage Access Framework. Other platforms (the desktop
/// window) use plain files.
class PlatformBackupFiles implements BackupFiles {
  final _saf = SafUtil();
  final _stream = SafStream();

  @override
  Future<bool> saveAs(String name, Uint8List bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: _mime,
    );
    return uri != null;
  }

  @override
  Future<void> share(String name, Uint8List bytes) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, name: name, mimeType: _mime)],
        fileNameOverrides: [name],
      ),
    );
  }

  @override
  Future<PickedBackup?> pickBackup() async {
    if (Platform.isAndroid) {
      final file = await _saf.pickFile(
        mimeTypes: const [_mime, 'application/octet-stream', 'text/plain'],
      );
      if (file == null) {
        return null;
      }
      return PickedBackup(file.name, await _stream.readFileBytes(file.uri));
    }
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) {
      return null;
    }
    final file = files.first;
    return PickedBackup(file.name, await file.readAsBytes());
  }

  @override
  Future<FolderEntry?> pickFolder() async {
    if (Platform.isAndroid) {
      final folder = await _saf.pickDirectory(
        writePermission: true,
        persistablePermission: true,
      );
      return folder == null ? null : FolderEntry(folder.name, folder.uri);
    }
    final path = await FilePicker.getDirectoryPath();
    return path == null ? null : FolderEntry(path.split('/').last, path);
  }

  @override
  Future<void> writeToFolder(
    String folderUri,
    String name,
    Uint8List bytes,
  ) async {
    try {
      if (Platform.isAndroid) {
        final allowed = await _saf.hasPersistedPermission(
          folderUri,
          checkWrite: true,
        );
        if (!allowed) {
          throw const FolderLostException();
        }
        await _stream.writeFileBytes(
          folderUri,
          name,
          _mime,
          bytes,
          overwrite: true,
        );
        return;
      }
      await File('$folderUri/$name').writeAsBytes(bytes, flush: true);
    } on FolderLostException {
      rethrow;
    } on Object catch (error) {
      throw FolderLostException(error);
    }
  }

  @override
  Future<List<FolderEntry>> listFolder(String folderUri) async {
    if (Platform.isAndroid) {
      final files = await _saf.list(folderUri);
      return [
        for (final file in files)
          if (!file.isDir) FolderEntry(file.name, file.uri),
      ];
    }
    return [
      for (final entity in Directory(folderUri).listSync())
        if (entity is File)
          FolderEntry(entity.uri.pathSegments.last, entity.path),
    ];
  }

  @override
  Future<void> delete(FolderEntry entry) async {
    if (Platform.isAndroid) {
      await _saf.delete(entry.uri, false);
      return;
    }
    await File(entry.uri).delete();
  }
}

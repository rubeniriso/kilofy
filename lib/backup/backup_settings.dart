import 'package:flutter/foundation.dart';
import 'package:gym_app/backup/backup.dart';

/// The last backup and the weekly backup choice. Saved in preferences.json,
/// never inside a backup itself.
class BackupSettings extends ChangeNotifier {
  DateTime? _lastAt;
  String? _lastName;
  BackupSummary? _lastSummary;
  int _lastSessionId = 0;
  bool _weekly = false;
  String? _folderUri;
  String? _folderName;
  bool _folderLost = false;

  DateTime? get lastAt => _lastAt;
  String? get lastName => _lastName;
  BackupSummary? get lastSummary => _lastSummary;

  /// Highest session id in the last backup. Newer sessions need a backup.
  int get lastSessionId => _lastSessionId;
  bool get weekly => _weekly;
  String? get folderUri => _folderUri;
  String? get folderName => _folderName;

  /// The weekly folder can't be written any more and must be chosen again.
  bool get folderLost => _folderLost;

  void recordBackup({
    required DateTime at,
    required String name,
    required BackupSummary summary,
    required int sessionId,
  }) {
    _lastAt = at;
    _lastName = name;
    _lastSummary = summary;
    _lastSessionId = sessionId;
    notifyListeners();
  }

  void setWeekly(bool weekly) {
    if (_weekly == weekly) {
      return;
    }
    _weekly = weekly;
    notifyListeners();
  }

  void setFolder(String uri, String name) {
    _folderUri = uri;
    _folderName = name;
    _folderLost = false;
    notifyListeners();
  }

  void markFolderLost() {
    if (_folderLost) {
      return;
    }
    _folderLost = true;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
    'lastAt': _lastAt?.toIso8601String(),
    'lastName': _lastName,
    'lastSummary': _lastSummary?.toJson(),
    'lastSessionId': _lastSessionId,
    'weekly': _weekly,
    'folderUri': _folderUri,
    'folderName': _folderName,
    'folderLost': _folderLost,
  };

  void apply(Map<String, dynamic> data) {
    _lastAt = DateTime.tryParse('${data['lastAt']}');
    _lastName = data['lastName'] as String?;
    _lastSummary = BackupSummary.fromJson(data['lastSummary']);
    _lastSessionId = (data['lastSessionId'] as num?)?.toInt() ?? 0;
    _weekly = data['weekly'] == true;
    _folderUri = data['folderUri'] as String?;
    _folderName = data['folderName'] as String?;
    _folderLost = data['folderLost'] == true;
    notifyListeners();
  }
}

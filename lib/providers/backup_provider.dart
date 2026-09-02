import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class BackupProvider with ChangeNotifier {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveFileScope,
    ],
  );

  GoogleSignInAccount? _currentUser;
  bool _isBackingUp = false;
  bool get isBackingUp => _isBackingUp;
  GoogleSignInAccount? get currentUser => _currentUser;

  BackupProvider() {
    _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
      _currentUser = account;
      notifyListeners();
    });
    _googleSignIn.signInSilently();
  }

  Future<void> signIn() async {
    try {
      await _googleSignIn.signIn();
    } catch (e) {
      debugPrint("Error signing in: $e");
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.disconnect();
  }

  Future<void> backupDatabase({bool silent = false}) async {
    if (_currentUser == null) {
      if (silent) return;
      await signIn();
      if (_currentUser == null) return;
    }

    _isBackingUp = true;
    notifyListeners();

    try {
      // Checkpoint WAL first to flush all commits to transactions.db
      await DatabaseHelper.instance.checkpointWal();

      final authHeaders = await _currentUser!.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);
      final driveApi = drive.DriveApi(authenticateClient);

      // Get database file
      final dbPath = await getDatabasesPath();
      final dbFile = File(path.join(dbPath, 'transactions.db'));

      if (!dbFile.existsSync()) {
        throw Exception("Database file not found");
      }

      final now = DateTime.now();
      final timestamp = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}-${now.minute.toString().padLeft(2, '0')}-${now.second.toString().padLeft(2, '0')}";
      
      var driveFile = drive.File();
      driveFile.name = "monefy_backup_$timestamp.db";

      final media = drive.Media(dbFile.openRead(), dbFile.lengthSync());

      // Create new backup file
      await driveApi.files.create(driveFile, uploadMedia: media);

      debugPrint("Backup successful");
    } catch (e) {
      debugPrint("Backup failed: $e");
      if (!silent) rethrow;
    } finally {
      _isBackingUp = false;
      notifyListeners();
    }
  }

  Future<List<drive.File>> getAvailableBackups() async {
    if (_currentUser == null) {
      await signIn();
      if (_currentUser == null) return [];
    }
    
    try {
      final authHeaders = await _currentUser!.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);
      final driveApi = drive.DriveApi(authenticateClient);

      final q = "(name contains 'monefy_backup_' or name = 'transactions.db') and mimeType != 'application/vnd.google-apps.folder'";
      final fileList = await driveApi.files.list(
        q: q, 
        spaces: 'drive',
        orderBy: 'createdTime desc', // Sort by newest
      );

      return fileList.files ?? [];
    } catch (e) {
      debugPrint("Error fetching backups: $e");
      return [];
    }
  }

  Future<void> restoreDatabase(String fileId) async {
    if (_currentUser == null) {
      await signIn();
      if (_currentUser == null) {
        throw Exception('User not signed in to Google');
      }
    }

    _isBackingUp = true;
    notifyListeners();

    final dbPath = await getDatabasesPath();
    final dbFile = File(path.join(dbPath, 'transactions.db'));
    final tempFile = File(path.join(dbPath, 'transactions.db.tmp'));

    try {
      final authHeaders = await _currentUser!.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);
      final driveApi = drive.DriveApi(authenticateClient);

      final response = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      // Stream directly into a temporary file
      if (tempFile.existsSync()) {
        tempFile.deleteSync();
      }
      final sink = tempFile.openWrite();
      await sink.addStream(response.stream);
      await sink.flush();
      await sink.close();

      // Close the old database connection
      await DatabaseHelper.instance.resetDatabase();

      // Clean up auxiliary SQLite files to prevent database corruption
      for (final ext in ['-wal', '-shm', '-journal']) {
        final auxFile = File(path.join(dbPath, 'transactions.db$ext'));
        if (auxFile.existsSync()) {
          try {
            auxFile.deleteSync();
          } catch (delError) {
            debugPrint("Could not delete $ext file: $delError");
          }
        }
      }

      // Replace main database file atomically
      if (dbFile.existsSync()) {
        dbFile.deleteSync();
      }
      tempFile.renameSync(dbFile.path);

      // Verify and migrate the restored DB schema
      await DatabaseHelper.instance.ensureDatabaseIntegrity();

      debugPrint("Restore successful");
    } catch (e) {
      debugPrint("Restore failed: $e");
      if (tempFile.existsSync()) {
        try {
          tempFile.deleteSync();
        } catch (_) {}
      }
      rethrow;
    } finally {
      _isBackingUp = false;
      notifyListeners();
    }
  }
}

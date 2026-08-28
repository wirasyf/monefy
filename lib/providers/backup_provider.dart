import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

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

  Future<void> backupDatabase() async {
    if (_currentUser == null) {
      await signIn();
      if (_currentUser == null) return;
    }

    _isBackingUp = true;
    notifyListeners();

    try {
      final authHeaders = await _currentUser!.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);
      final driveApi = drive.DriveApi(authenticateClient);

      // Get database file
      final dbPath = await getDatabasesPath();
      final dbFile = File(path.join(dbPath, 'transactions.db'));

      if (!dbFile.existsSync()) {
        throw Exception("Database file not found");
      }

      // Check if backup already exists
      final q = "name = 'transactions.db' and mimeType != 'application/vnd.google-apps.folder'";
      final fileList = await driveApi.files.list(q: q, spaces: 'drive');

      var driveFile = drive.File();
      driveFile.name = "transactions.db";

      final media = drive.Media(dbFile.openRead(), dbFile.lengthSync());

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        // Update existing file
        final fileId = fileList.files!.first.id!;
        await driveApi.files.update(driveFile, fileId, uploadMedia: media);
      } else {
        // Create new file
        await driveApi.files.create(driveFile, uploadMedia: media);
      }

      debugPrint("Backup successful");
    } catch (e) {
      debugPrint("Backup failed: $e");
    } finally {
      _isBackingUp = false;
      notifyListeners();
    }
  }

  Future<void> restoreDatabase() async {
    if (_currentUser == null) {
      await signIn();
      if (_currentUser == null) return;
    }

    _isBackingUp = true;
    notifyListeners();

    try {
      final authHeaders = await _currentUser!.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);
      final driveApi = drive.DriveApi(authenticateClient);

      final q = "name = 'transactions.db' and mimeType != 'application/vnd.google-apps.folder'";
      final fileList = await driveApi.files.list(q: q, spaces: 'drive');

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        final fileId = fileList.files!.first.id!;
        
        final response = await driveApi.files.get(
          fileId,
          downloadOptions: drive.DownloadOptions.fullMedia,
        ) as drive.Media;

        final dbPath = await getDatabasesPath();
        final dbFile = File(path.join(dbPath, 'transactions.db'));
        
        List<int> dataStore = [];
        await for (var data in response.stream) {
          dataStore.insertAll(dataStore.length, data);
        }
        await dbFile.writeAsBytes(dataStore);
        debugPrint("Restore successful");
      } else {
        debugPrint("No backup found");
      }
    } catch (e) {
      debugPrint("Restore failed: $e");
    } finally {
      _isBackingUp = false;
      notifyListeners();
    }
  }
}

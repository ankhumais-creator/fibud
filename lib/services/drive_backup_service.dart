import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';

/// Service for backup/restore operations to Google Drive
class DriveBackupService {
  static const String _backupFileName = 'fibud_backup.json';
  static const String _appDataFolder = 'appDataFolder';
  
  final GoogleSignIn _googleSignIn;
  
  DriveBackupService(this._googleSignIn);
  
  /// Check if user is signed in with proper scopes
  Future<bool> hasRequiredScopes() async {
    final account = _googleSignIn.currentUser;
    if (account == null) return false;
    
    // Check if we have Drive scope
    final hasScope = await _googleSignIn.canAccessScopes([
      drive.DriveApi.driveAppdataScope,
    ]);
    
    return hasScope;
  }
  
  /// Request Drive access scopes
  Future<bool> requestDriveAccess() async {
    try {
      final granted = await _googleSignIn.requestScopes([
        drive.DriveApi.driveAppdataScope,
      ]);
      return granted;
    } catch (e) {
      debugPrint('Error requesting Drive access: $e');
      return false;
    }
  }
  
  /// Get authenticated Drive API client
  Future<drive.DriveApi?> _getDriveApi() async {
    try {
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) return null;
      return drive.DriveApi(httpClient);
    } catch (e) {
      debugPrint('Error getting Drive API: $e');
      return null;
    }
  }
  
  /// Backup data to Google Drive
  Future<BackupResult> backupToGoogleDrive(String jsonData) async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) {
        return BackupResult(success: false, message: 'Tidak dapat mengakses Google Drive');
      }
      
      // Check if backup file already exists
      final existingFileId = await _findBackupFile(driveApi);
      
      // Prepare file metadata
      final fileMetadata = drive.File()
        ..name = _backupFileName
        ..modifiedTime = DateTime.now();
      
      // Prepare file content
      final bytes = utf8.encode(jsonData);
      final media = drive.Media(Stream.value(bytes), bytes.length);
      
      drive.File result;
      if (existingFileId != null) {
        // Update existing file
        result = await driveApi.files.update(
          fileMetadata,
          existingFileId,
          uploadMedia: media,
        );
      } else {
        // Create new file in appDataFolder
        fileMetadata.parents = [_appDataFolder];
        result = await driveApi.files.create(
          fileMetadata,
          uploadMedia: media,
        );
      }
      
      return BackupResult(
        success: true, 
        message: 'Backup berhasil ke Google Drive',
        fileId: result.id,
        modifiedTime: result.modifiedTime,
      );
    } catch (e) {
      debugPrint('Backup error: $e');
      return BackupResult(success: false, message: 'Gagal backup: ${_getErrorMessage(e)}');
    }
  }
  
  /// Restore data from Google Drive
  Future<RestoreResult> restoreFromGoogleDrive() async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) {
        return RestoreResult(success: false, message: 'Tidak dapat mengakses Google Drive');
      }
      
      // Find backup file
      final fileId = await _findBackupFile(driveApi);
      if (fileId == null) {
        return RestoreResult(success: false, message: 'Tidak ada backup ditemukan di Google Drive');
      }
      
      // Download file content
      final response = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;
      
      final List<int> dataBytes = [];
      await for (var chunk in response.stream) {
        dataBytes.addAll(chunk);
      }
      
      final jsonData = utf8.decode(dataBytes);
      
      return RestoreResult(
        success: true,
        message: 'Data berhasil diunduh dari Google Drive',
        jsonData: jsonData,
      );
    } catch (e) {
      debugPrint('Restore error: $e');
      return RestoreResult(success: false, message: 'Gagal restore: ${_getErrorMessage(e)}');
    }
  }
  
  /// Get backup info from Google Drive
  Future<BackupInfo?> getBackupInfo() async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) return null;
      
      final fileId = await _findBackupFile(driveApi);
      if (fileId == null) return null;
      
      final file = await driveApi.files.get(
        fileId,
        $fields: 'id,name,modifiedTime,size',
      ) as drive.File;
      
      return BackupInfo(
        fileId: file.id!,
        modifiedTime: file.modifiedTime,
        size: int.tryParse(file.size ?? '0') ?? 0,
      );
    } catch (e) {
      debugPrint('Get backup info error: $e');
      return null;
    }
  }
  
  /// Find existing backup file in appDataFolder
  Future<String?> _findBackupFile(drive.DriveApi driveApi) async {
    try {
      final response = await driveApi.files.list(
        spaces: _appDataFolder,
        q: "name = '$_backupFileName'",
        $fields: 'files(id, name)',
      );
      
      if (response.files != null && response.files!.isNotEmpty) {
        return response.files!.first.id;
      }
      return null;
    } catch (e) {
      debugPrint('Find backup file error: $e');
      return null;
    }
  }
  
  String _getErrorMessage(dynamic error) {
    final msg = error.toString().toLowerCase();
    debugPrint('Drive API Error: $error');
    
    if (msg.contains('accessnotconfigured') || msg.contains('hasn\'t been used') || msg.contains('disabled')) {
      return 'Google Drive API belum diaktifkan. Aktifkan di Google Cloud Console.';
    } else if (msg.contains('insufficient') || msg.contains('403')) {
      return 'Izin akses tidak cukup. Coba logout dan login ulang.';
    } else if (msg.contains('network') || msg.contains('socketexception')) {
      return 'Masalah koneksi internet';
    } else if (msg.contains('quota')) {
      return 'Kuota Google Drive habis';
    } else if (msg.contains('unauthenticated') || msg.contains('401')) {
      return 'Sesi login habis. Silakan login ulang.';
    } else if (msg.contains('notfound') || msg.contains('404')) {
      return 'File tidak ditemukan';
    }
    // Show actual error for debugging
    return error.toString().length > 100 
        ? '${error.toString().substring(0, 100)}...' 
        : error.toString();
  }
}

/// Result class for backup operation
class BackupResult {
  final bool success;
  final String message;
  final String? fileId;
  final DateTime? modifiedTime;
  
  BackupResult({
    required this.success,
    required this.message,
    this.fileId,
    this.modifiedTime,
  });
}

/// Result class for restore operation
class RestoreResult {
  final bool success;
  final String message;
  final String? jsonData;
  
  RestoreResult({
    required this.success,
    required this.message,
    this.jsonData,
  });
}

/// Info about existing backup
class BackupInfo {
  final String fileId;
  final DateTime? modifiedTime;
  final int size;
  
  BackupInfo({
    required this.fileId,
    this.modifiedTime,
    this.size = 0,
  });
}

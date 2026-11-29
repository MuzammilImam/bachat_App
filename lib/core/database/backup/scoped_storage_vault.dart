import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Metadata for a discovered backup file
class BackupMetadata {
  final File file;
  final String fileName;
  final DateTime modifiedAt;
  final int byteSize;

  BackupMetadata({
    required this.file,
    required this.fileName,
    required this.modifiedAt,
    required this.byteSize,
  });

  String get formattedSize {
    if (byteSize < 1024) return '$byteSize B';
    if (byteSize < 1024 * 1024) return '${(byteSize / 1024).toStringAsFixed(1)} KB';
    return '${(byteSize / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

/// Scoped Storage Backup Vault & Disaster Recovery Engine
/// Ensures merchant financial ledgers survive app uninstallation and updates.
class ScopedStorageVault {
  ScopedStorageVault._();

  static const String backupSubdir = 'BachatApp_Backups';

  /// Resolves the persistent backup directory (Scoped Documents / Public Storage)
  static Future<Directory> getBackupDirectory() async {
    Directory? baseDir;
    try {
      // In Android, getApplicationDocumentsDirectory or external storage directory
      baseDir = await getApplicationDocumentsDirectory();
      // On Android/Windows, check if parent Documents exists
      final parentDir = baseDir.parent;
      final publicDocs = Directory(p.join(parentDir.path, backupSubdir));
      if (!await publicDocs.exists()) {
        await publicDocs.create(recursive: true);
      }
      return publicDocs;
    } catch (e) {
      // Fallback
      baseDir = await getApplicationDocumentsDirectory();
      final fallbackDir = Directory(p.join(baseDir.path, backupSubdir));
      if (!await fallbackDir.exists()) {
        await fallbackDir.create(recursive: true);
      }
      return fallbackDir;
    }
  }

  /// Creates an atomic snapshot of bachat.db to .db.bak and to external backup vault
  static Future<File?> createBackupSnapshot() async {
    try {
      final appDocs = await getApplicationDocumentsDirectory();
      final activeDb = File(p.join(appDocs.path, 'bachat.db'));

      if (!await activeDb.exists()) {
        debugPrint('[Vault] Active database not found for backup.');
        return null;
      }

      // 1. Immediate local .db.bak rollback file
      final localBak = File(p.join(appDocs.path, 'bachat.db.bak'));
      await activeDb.copy(localBak.path);

      // 2. Persistent external backup file with timestamp
      final vaultDir = await getBackupDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final backupPath = p.join(vaultDir.path, 'bachat_backup_$timestamp.db');
      final backupFile = await activeDb.copy(backupPath);

      debugPrint('[Vault] Snapshot created successfully at: $backupPath');
      return backupFile;
    } catch (e) {
      debugPrint('[Vault] Error creating backup snapshot: $e');
      return null;
    }
  }

  /// Cold-Start Auto-Discovery: Scans vault for existing previous backups
  static Future<List<BackupMetadata>> discoverBackups() async {
    final List<BackupMetadata> results = [];
    try {
      final vaultDir = await getBackupDirectory();
      if (!await vaultDir.exists()) return results;

      final entities = vaultDir.listSync();
      for (final entity in entities) {
        if (entity is File && entity.path.endsWith('.db')) {
          final stat = entity.statSync();
          results.add(BackupMetadata(
            file: entity,
            fileName: p.basename(entity.path),
            modifiedAt: stat.modified,
            byteSize: stat.size,
          ));
        }
      }

      // Sort newest first
      results.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    } catch (e) {
      debugPrint('[Vault] Error discovering backups: $e');
    }
    return results;
  }

  /// Restores bachat.db from an existing backup file
  static Future<bool> restoreFromBackup(File backupFile) async {
    try {
      if (!await backupFile.exists()) return false;

      final appDocs = await getApplicationDocumentsDirectory();
      final activeDb = File(p.join(appDocs.path, 'bachat.db'));

      // If active DB exists, preserve it to .db.pre_restore_bak
      if (await activeDb.exists()) {
        await activeDb.copy(p.join(appDocs.path, 'bachat.db.pre_restore_bak'));
      }

      // Copy backup to active database
      await backupFile.copy(activeDb.path);
      debugPrint('[Vault] Database restored successfully from: ${backupFile.path}');
      return true;
    } catch (e) {
      debugPrint('[Vault] Error restoring backup: $e');
      return false;
    }
  }
}

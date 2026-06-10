import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoCacheService {
  const ProfilePhotoCacheService._();

  static const String _preferencePrefix = 'profile_photo_path_';
  static final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static Future<String?> loadForUser(Map<String, dynamic>? user) async {
    final key = _preferenceKey(user);
    if (key == null) return null;

    final cachedPath = await _preferences.getString(key);
    if (cachedPath == null || cachedPath.isEmpty) return null;

    if (await File(cachedPath).exists()) return cachedPath;

    await _preferences.remove(key);
    return null;
  }

  static Future<String?> saveForUser(
    Map<String, dynamic>? user,
    String sourcePath,
  ) async {
    final key = _preferenceKey(user);
    final fileKey = _fileKey(user);
    if (key == null || fileKey == null) return null;

    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) return null;

      final supportDirectory = await getApplicationSupportDirectory();
      final photoDirectory = Directory(
        path.join(supportDirectory.path, 'profile_photos'),
      );
      await photoDirectory.create(recursive: true);

      final sourceExtension = path.extension(sourcePath).toLowerCase();
      final extension =
          const {'.jpg', '.jpeg', '.png', '.webp'}.contains(sourceExtension)
          ? sourceExtension
          : '.jpg';
      final previousCachedPath = await _preferences.getString(key);
      final version = DateTime.now().microsecondsSinceEpoch;
      final targetPath = path.join(
        photoDirectory.path,
        '${fileKey}_$version$extension',
      );

      if (!path.equals(path.absolute(sourcePath), path.absolute(targetPath))) {
        await sourceFile.copy(targetPath);
      }

      await _preferences.setString(key, targetPath);
      await _deletePreviousCache(
        previousCachedPath,
        photoDirectoryPath: photoDirectory.path,
        currentPath: targetPath,
      );
      return targetPath;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _deletePreviousCache(
    String? previousPath, {
    required String photoDirectoryPath,
    required String currentPath,
  }) async {
    if (previousPath == null ||
        previousPath.isEmpty ||
        path.equals(path.absolute(previousPath), path.absolute(currentPath)) ||
        !path.isWithin(
          path.absolute(photoDirectoryPath),
          path.absolute(previousPath),
        )) {
      return;
    }

    final previousFile = File(previousPath);
    if (await previousFile.exists()) {
      await previousFile.delete();
    }
  }

  static String? _preferenceKey(Map<String, dynamic>? user) {
    final identity = _userIdentity(user);
    return identity == null ? null : '$_preferencePrefix$identity';
  }

  static String? _fileKey(Map<String, dynamic>? user) {
    final identity = _userIdentity(user);
    return identity == null ? null : 'profile_$identity';
  }

  static String? _userIdentity(Map<String, dynamic>? user) {
    if (user == null) return null;

    for (final key in const ['id', 'email', 'username']) {
      final value = user[key]?.toString().trim().toLowerCase();
      if (value != null && value.isNotEmpty) {
        return value.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
      }
    }

    return null;
  }
}

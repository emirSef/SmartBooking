import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../data/profile_preferences.dart';
import 'profile_provider.dart';

final avatarPathProvider = StateNotifierProvider<AvatarNotifier, String?>((ref) {
  return AvatarNotifier(ref.watch(profilePreferencesProvider));
});

class AvatarNotifier extends StateNotifier<String?> {
  AvatarNotifier(this._preferences) : super(_resolveStoredPath(_preferences.avatarPath));

  final ProfilePreferences _preferences;
  final ImagePicker _picker = ImagePicker();

  static String? _resolveStoredPath(String? storedPath) {
    if (storedPath == null || storedPath.isEmpty) {
      return null;
    }

    final file = File(storedPath);
    return file.existsSync() ? storedPath : null;
  }

  Future<void> pickFromGallery() => _pick(ImageSource.gallery);

  Future<void> pickFromCamera() => _pick(ImageSource.camera);

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (picked == null) {
      return;
    }

    final directory = await getApplicationDocumentsDirectory();
    final target = File('${directory.path}/profile_avatar.jpg');

    await File(picked.path).copy(target.path);
    await _preferences.setAvatarPath(target.path);
    state = target.path;
  }

  Future<void> remove() async {
    final currentPath = state;
    if (currentPath != null) {
      final file = File(currentPath);
      if (file.existsSync()) {
        await file.delete();
      }
    }

    await _preferences.clearAvatarPath();
    state = null;
  }
}

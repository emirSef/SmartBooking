import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../features/profile/providers/avatar_provider.dart';

class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    required this.initial,
    required this.radius,
    this.onTap,
    this.showEditBadge = false,
  });

  final String initial;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditBadge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarPath = ref.watch(avatarPathProvider);
    final hasImage = avatarPath != null && File(avatarPath).existsSync();

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
      backgroundImage: hasImage ? FileImage(File(avatarPath)) : null,
      child: hasImage
          ? null
          : Text(
              initial,
              style: TextStyle(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.78,
              ),
            ),
    );

    if (!showEditBadge && onTap == null) {
      return avatar;
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          if (showEditBadge)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: radius * 0.72,
                height: radius * 0.72,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: radius * 0.38,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showAvatarPickerSheet(BuildContext context, WidgetRef ref) async {
  final hasAvatar = ref.read(avatarPathProvider) != null;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Change profile photo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await ref.read(avatarPathProvider.notifier).pickFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await ref.read(avatarPathProvider.notifier).pickFromCamera();
                },
              ),
              if (hasAvatar)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppTheme.danger),
                  title: const Text(
                    'Remove photo',
                    style: TextStyle(color: AppTheme.danger),
                  ),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await ref.read(avatarPathProvider.notifier).remove();
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

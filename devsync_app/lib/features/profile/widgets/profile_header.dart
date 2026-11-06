import 'dart:convert';
import 'dart:typed_data';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';


class ProfileHeader extends StatelessWidget {
  final String name;
  final String username;
  final String githubUsername;
  final String bio;
  final Uint8List? imageBytes;
  final String? dbPhotoBase64;
  final VoidCallback onImageTap;
  final bool isEditing;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.username,
    required this.githubUsername,
    required this.bio,
    this.imageBytes,
    this.dbPhotoBase64,
    required this.onImageTap,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    ImageProvider? backgroundImage;
    if (imageBytes != null) {
      backgroundImage = MemoryImage(imageBytes!);
    } else if (dbPhotoBase64 != null && dbPhotoBase64!.isNotEmpty) {
      try {
        Uint8List bytes = base64Decode(dbPhotoBase64!);
        backgroundImage = MemoryImage(bytes);
      } catch (e) {}
    }

    String initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'D';
    if (name.contains(' ')) {
      initials += name.split(' ')[1].substring(0, 1).toUpperCase();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Square Rounded Avatar
            GestureDetector(
              onTap: isEditing ? onImageTap : null,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 75,
                    height: 75,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: backgroundImage == null
                          ? LinearGradient(colors: [colors.primary, colors.secondary])
                          : null,
                      image: backgroundImage != null
                          ? DecorationImage(image: backgroundImage, fit: BoxFit.cover)
                          : null,
                    ),
                    child: backgroundImage == null
                        ? Center(
                            child: Text(
                              initials,
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                          )
                        : null,
                  ),
                  if (isEditing)
                    Positioned(
                      bottom: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: colors.elevated,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.border),
                        ),
                        child: Icon(Icons.edit, size: 14, color: colors.textMain),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colors.textMain)),
                  const SizedBox(height: 2),
                  Text('@$username', style: TextStyle(fontSize: 13, color: colors.textSecondary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      FaIcon(FontAwesomeIcons.github, size: 14, color: colors.textSecondary),
                      const SizedBox(width: 6),
                      Text(githubUsername, style: TextStyle(fontSize: 13, color: colors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Status Badge
                  Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: colors.success, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text('Open to collaborate', style: TextStyle(color: colors.success, fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          bio.isEmpty ? 'Flutter developer crafting useful, accessible mobile experiences.' : bio,
          style: TextStyle(fontSize: 14, color: colors.textSecondary, height: 1.5),
        ),
      ],
    );
  }
}
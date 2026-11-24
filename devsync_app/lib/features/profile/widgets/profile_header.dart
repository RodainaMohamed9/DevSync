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
  final String? photoUrl;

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
    this.photoUrl,
    required this.onImageTap,
    required this.isEditing,
  });

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'D';

    return parts
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
  }

  Widget _fallbackAvatar(DevSyncColors colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.primary, colors.secondary]),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _networkAvatar(DevSyncColors colors) {
    final url = photoUrl?.trim() ?? '';

    final uri = Uri.tryParse(url);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return _fallbackAvatar(colors);
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: 75,
      height: 75,
      errorBuilder: (_, _, _) => _fallbackAvatar(colors),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return _fallbackAvatar(colors);
      },
    );
  }

  Widget _buildAvatar(DevSyncColors colors) {
    Uint8List? bytes = imageBytes;

    if (bytes == null || bytes.isEmpty) {
      final encoded = dbPhotoBase64?.trim() ?? '';

      if (encoded.isNotEmpty) {
        try {
          bytes = base64Decode(encoded);
        } on FormatException {
          bytes = null;
        }
      }
    }

    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        width: 75,
        height: 75,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _networkAvatar(colors),
      );
    }

    return _networkAvatar(colors);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: isEditing ? onImageTap : null,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: 75,
                      height: 75,
                      child: _buildAvatar(colors),
                    ),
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
                        child: Icon(
                          Icons.edit,
                          size: 14,
                          color: colors.textMain,
                        ),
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
                  Text(
                    name.trim().isEmpty ? 'Developer' : name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.textMain,
                    ),
                  ),

                  if (username.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),

                    Text(
                      '@$username',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.github,
                        size: 14,
                        color: colors.textSecondary,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          githubUsername.trim().isEmpty
                              ? 'Not connected'
                              : githubUsername,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          bio.trim().isEmpty ? 'No bio added yet.' : bio,
          style: TextStyle(
            fontSize: 14,
            color: colors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

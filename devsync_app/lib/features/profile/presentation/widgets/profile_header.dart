import 'package:devsync/core/layout/responsive_layout.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String username;
  final String githubUsername;
  final String bio;
  final String? level;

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
    this.level,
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

  Widget _fallbackAvatar(DevSyncColors colors, double screenWidth) {
    return Container(
      decoration: BoxDecoration(color: colors.elevated),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: colors.primary,
          fontSize: screenWidth * 0.065,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _networkAvatar(DevSyncColors colors, double screenWidth) {
    final url = photoUrl?.trim() ?? '';

    final uri = Uri.tryParse(url);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return _fallbackAvatar(colors, screenWidth);
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: screenWidth * 0.18,
      height: screenWidth * 0.18,
      errorBuilder: (_, _, _) => _fallbackAvatar(colors, screenWidth),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return _fallbackAvatar(colors, screenWidth);
      },
    );
  }

  Widget _buildAvatar(DevSyncColors colors, double screenWidth) {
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
        width: screenWidth * 0.18,
        height: screenWidth * 0.18,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _networkAvatar(colors, screenWidth),
      );
    }

    return _networkAvatar(colors, screenWidth);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = ResponsiveLayout.metricsOf(context).width;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: isEditing ? onImageTap : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.primary),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          width: 60,
                          height: 60,
                          child: _buildAvatar(colors, screenWidth),
                        ),
                      ),
                    ),
                    if (isEditing)
                      Positioned(
                        bottom: -3,
                        right: -3,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colors.elevated,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.border),
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 16,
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
                        color: colors.textMain,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    if (username.trim().isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        '@$username${level == null ? '' : ' · $level'}',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (bio.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              bio,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 14,
                height: 1.55,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: 8),
          Row(
            children: [
              FaIcon(FontAwesomeIcons.github, size: 18, color: colors.textMain),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  githubUsername.trim().isEmpty
                      ? 'Not connected'
                      : githubUsername,
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                'GitHub',
                style: TextStyle(color: colors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

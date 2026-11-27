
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

  Widget _fallbackAvatar(
      DevSyncColors colors,
      double screenWidth,
      ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.secondary],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.065,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _networkAvatar(
      DevSyncColors colors,
      double screenWidth,
      ) {
    final url = photoUrl?.trim() ?? '';

    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty) {
      return _fallbackAvatar(colors, screenWidth);
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: screenWidth * 0.18,
      height: screenWidth * 0.18,
      errorBuilder: (_, _, _) =>
          _fallbackAvatar(colors, screenWidth),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return _fallbackAvatar(colors, screenWidth);
      },
    );
  }

  Widget _buildAvatar(
      DevSyncColors colors,
      double screenWidth,
      ) {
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
        errorBuilder: (_, _, _) =>
            _networkAvatar(colors, screenWidth),
      );
    }

    return _networkAvatar(colors, screenWidth);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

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
                    borderRadius: BorderRadius.circular(
                      screenWidth * 0.045,
                    ),
                    child: SizedBox(
                      width: screenWidth * 0.18,
                      height: screenWidth * 0.18,
                      child: _buildAvatar(colors, screenWidth),
                    ),
                  ),

                  if (isEditing)
                    Positioned(
                      bottom: -screenWidth * 0.01,
                      right: -screenWidth * 0.01,
                      child: Container(
                        padding: EdgeInsets.all(
                          screenWidth * 0.015,
                        ),
                        decoration: BoxDecoration(
                          color: colors.elevated,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.border,
                          ),
                        ),
                        child: Icon(
                          Icons.edit,
                          size: screenWidth * 0.035,
                          color: colors.textMain,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(width: screenWidth * 0.04),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.trim().isEmpty ? 'Developer' : name,
                    style: TextStyle(
                      fontSize: screenWidth * 0.055,
                      fontWeight: FontWeight.bold,
                      color: colors.textMain,
                    ),
                  ),

                  if (username.trim().isNotEmpty) ...[
                    SizedBox(height: screenHeight * 0.0025),

                    Text(
                      '@$username',
                      style: TextStyle(
                        fontSize: screenWidth * 0.0325,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],

                  SizedBox(height: screenHeight * 0.005),

                  Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.github,
                        size: screenWidth * 0.035,
                        color: colors.textSecondary,
                      ),

                      SizedBox(width: screenWidth * 0.015),

                      Expanded(
                        child: Text(
                          githubUsername.trim().isEmpty
                              ? 'Not connected'
                              : githubUsername,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: screenWidth * 0.0325,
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

        SizedBox(height: screenHeight * 0.02),

        Text(
          bio.trim().isEmpty ? 'No bio added yet.' : bio,
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            color: colors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

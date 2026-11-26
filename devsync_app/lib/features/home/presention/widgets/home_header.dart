import 'dart:convert';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  final Map<String, dynamic> userData;

  const HomeHeader({super.key, required this.userData});

  String get _firstName {
    final full = (userData['displayName'] ?? 'Developer').toString().trim();
    return full.isEmpty ? 'Developer' : full.split(RegExp(r'\s+')).first;
  }

  String get _initials {
    final parts = (userData['displayName'] ?? 'D')
        .toString()
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'D';
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }

  ImageProvider? get _profileImage {
    final base64Str = userData['photoBase64']?.toString() ?? '';
    if (base64Str.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(base64Str));
      } catch (_) {}
    }
    final url = Uri.tryParse(userData['photoUrl']?.toString() ?? '');
    if (url != null && url.scheme == 'https') {
      return NetworkImage(url.toString());
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final gradient = LinearGradient(
      colors: [colors.primary, colors.secondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final image = _profileImage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: gradient,
              ),
              child: const Icon(Icons.code, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 10),
            Text(
              'DevSync',
              style: TextStyle(
                color: colors.textMain,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GOOD EVENING',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$_firstName, let's find something\nworth building.",
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 25,
                      fontWeight: FontWeight.w400,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: gradient,
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: Text(
                          _initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (image != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image(
                            image: image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.background, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
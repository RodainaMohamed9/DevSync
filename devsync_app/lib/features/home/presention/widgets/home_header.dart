import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  final HomeUserModel user;

  const HomeHeader({
    super.key,
    required this.user,
  });

  String get _firstName {
    final fullName = user.displayName.trim();

    if (fullName.isEmpty) return 'Developer';

    return fullName.split(RegExp(r'\s+')).first;
  }

  String get _initials {
    final parts = user.displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'D';

    return parts
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  ImageProvider? get _profileImage {
    if (user.photoBytes != null) {
      return MemoryImage(user.photoBytes!);
    }

    final uri = Uri.tryParse(user.photoUrl);

    if (uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty) {
      return NetworkImage(uri.toString());
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final textScale = screenWidth / 390;

    final gradient = LinearGradient(
      colors: [
        colors.primary,
        colors.secondary,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final image = _profileImage;
    final avatarSize = screenWidth * 0.118;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: screenWidth * 0.077,
              height: screenWidth * 0.077,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
                gradient: gradient,
              ),
              child: Icon(
                Icons.code,
                color: Colors.white,
                size: screenWidth * 0.044,
              ),
            ),
            SizedBox(width: screenWidth * 0.025),
            Text(
              'DevSync',
              style: TextStyle(
                color: colors.textMain,
                fontSize: 17 * textScale,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: screenSize.height * 0.027),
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
                      fontSize: 11 * textScale,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.007),
                  Text(
                    "$_firstName, let's find something\nworth building.",
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 25 * textScale,
                      fontWeight: FontWeight.w400,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      screenWidth * 0.036,
                    ),
                    gradient: gradient,
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: Text(
                          _initials,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16 * textScale,
                          ),
                        ),
                      ),
                      if (image != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.036,
                          ),
                          child: Image(
                            image: image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: -screenWidth * 0.005,
                  right: -screenWidth * 0.005,
                  child: Container(
                    width: screenWidth * 0.031,
                    height: screenWidth * 0.031,
                    decoration: BoxDecoration(
                      color: colors.success,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.background,
                        width: screenWidth * 0.005,
                      ),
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
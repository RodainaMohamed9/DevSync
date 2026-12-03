import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:devsync/features/notifications/presentation/notification_bell.dart';

class HomeHeader extends StatelessWidget {
  final HomeUserModel user;

  final ValueChanged<bool>? onNotificationRequest;

  const HomeHeader({super.key, required this.user, this.onNotificationRequest});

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

    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  ImageProvider? get _profileImage {
    if (user.photoBytes != null) {
      return MemoryImage(user.photoBytes!);
    }

    final uri = Uri.tryParse(user.photoUrl);

    if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
      return NetworkImage(uri.toString());
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final image = _profileImage;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WORKSPACE / DEVSYNC',
                style: TextStyle(
                  color: c.primary,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hey, $_firstName',
                style: TextStyle(
                  color: c.textMain,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Build something meaningful.',
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
        if (onNotificationRequest != null)
          NotificationBell(onOpenRequests: onNotificationRequest!),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 25,
          backgroundColor: c.elevated,
          child: ClipOval(
            child: SizedBox.square(
              dimension: 50,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: Text(
                      _initials,
                      style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (image != null)
                    Image(
                      image: image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

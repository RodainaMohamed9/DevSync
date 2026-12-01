part of 'collaboration_activity_section.dart';

class _ActivityItem {
  final CollaborationRequest request;
  final bool isIncoming;

  const _ActivityItem({required this.request, required this.isIncoming});
}

class _ActivityRow extends StatelessWidget {
  final _ActivityItem item;
  final VoidCallback onTap;

  const _ActivityRow({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = ResponsiveLayout.metricsOf(context);
    final screenWidth = screenSize.width;

    final request = item.request;
    final status = request.status.toLowerCase();

    final displayName = item.isIncoming
        ? request.senderName
        : request.projectTitle;

    final badge = _getStatusStyle(status);

    final avatarColor = item.isIncoming
        ? const Color(0xFF0284C7)
        : const Color(0xFF4F46E5);

    final avatarBackground = item.isIncoming
        ? const Color(0xFF0EA5E9).withValues(alpha: 0.12)
        : const Color(0xFF6366F1).withValues(alpha: 0.12);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(screenWidth * 0.03),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: screenSize.height * 0.005),
        child: Row(
          children: [
            Container(
              width: screenWidth * 0.103,
              height: screenWidth * 0.103,
              decoration: BoxDecoration(
                color: avatarBackground,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
              alignment: Alignment.center,
              child: Text(
                _getInitials(displayName),
                style: TextStyle(
                  color: avatarColor,
                  fontSize: screenWidth * 0.033,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _buildTitle(request, item.isIncoming, status),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: screenWidth * 0.0345,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.004),
                  Text(
                    _buildSubtitle(request, item.isIncoming),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: screenWidth * 0.031,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: screenWidth * 0.02),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.026,
                vertical: screenSize.height * 0.006,
              ),
              decoration: BoxDecoration(
                color: badge.background,
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Text(
                badge.label,
                style: TextStyle(
                  color: badge.foreground,
                  fontSize: screenWidth * 0.028,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StatusStyle _getStatusStyle(String status) {
    if (status == 'accepted') {
      return _StatusStyle(
        label: 'Accepted',
        background: const Color(0xFF10B981).withValues(alpha: 0.12),
        foreground: const Color(0xFF059669),
      );
    }

    if (status == 'declined') {
      return _StatusStyle(
        label: 'Declined',
        background: const Color(0xFFEF4444).withValues(alpha: 0.12),
        foreground: const Color(0xFFDC2626),
      );
    }

    return _StatusStyle(
      label: 'Pending',
      background: const Color(0xFFF59E0B).withValues(alpha: 0.14),
      foreground: const Color(0xFFD97706),
    );
  }

  String _getInitials(String value) {
    final cleanValue = value.trim();

    if (cleanValue.isEmpty) return 'DV';

    final parts = cleanValue.split(RegExp(r'\s+'));

    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return cleanValue
        .substring(0, cleanValue.length >= 2 ? 2 : 1)
        .toUpperCase();
  }

  String _buildTitle(
    CollaborationRequest request,
    bool isIncoming,
    String status,
  ) {
    if (isIncoming) {
      final senderName = request.senderName.isNotEmpty
          ? request.senderName
          : 'Developer';

      if (status == 'accepted') {
        return 'You accepted $senderName\'s request';
      }

      if (status == 'declined') {
        return 'You declined $senderName\'s request';
      }

      return '$senderName wants to collaborate';
    }

    if (status == 'accepted') {
      return 'Your request was accepted';
    }

    if (status == 'declined') {
      return 'Your request was declined';
    }

    return 'Your request is waiting';
  }

  String _buildSubtitle(CollaborationRequest request, bool isIncoming) {
    final project = request.projectTitle.isNotEmpty
        ? request.projectTitle
        : 'Project';

    return '$project · ${_formatRelativeTime(request.createdAt, isIncoming)}';
  }

  String _formatRelativeTime(DateTime? date, bool isIncoming) {
    if (date == null) {
      return isIncoming ? 'Received recently' : 'Sent recently';
    }

    final difference = DateTime.now().difference(date);

    if (difference.inMinutes < 1) return 'Just now';

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }

    if (difference.inDays == 1) {
      return isIncoming ? 'Yesterday' : 'Sent yesterday';
    }

    return '${difference.inDays} days ago';
  }
}

class _StatusStyle {
  final String label;
  final Color background;
  final Color foreground;

  const _StatusStyle({
    required this.label,
    required this.background,
    required this.foreground,
  });
}

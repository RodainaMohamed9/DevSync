import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/requests/data/models/request_model.dart';
import 'package:devsync/features/requests/presention/cubit/requests_cubit.dart';
import 'package:devsync/features/requests/presention/cubit/requests_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CollaborationActivitySection extends StatelessWidget {
  final VoidCallback onViewRequestsPressed;

  const CollaborationActivitySection({
    super.key,
    required this.onViewRequestsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    const figmaBlue = Color(0xFF0284C7);

    return BlocProvider(
      create: (_) => RequestsCubit()..loadRequests(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Collaboration activity',
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
              GestureDetector(
                onTap: onViewRequestsPressed,
                child: const Text(
                  'View requests',
                  style: TextStyle(
                    color: figmaBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Live Requests List
          BlocBuilder<RequestsCubit, RequestsState>(
            builder: (context, state) {
              if (state is RequestsLoading || state is RequestsInitial) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    ),
                  ),
                );
              }

              if (state is RequestsLoaded) {
                final items = <_ActivityItem>[
                  ...state.incomingRequests.map(
                    (r) => _ActivityItem(request: r, isIncoming: true),
                  ),
                  ...state.sentRequests.map(
                    (r) => _ActivityItem(request: r, isIncoming: false),
                  ),
                ]..sort((a, b) {
                    final aDate = a.request.createdAt ?? DateTime(2000);
                    final bDate = b.request.createdAt ?? DateTime(2000);
                    return bDate.compareTo(aDate);
                  });

                if (items.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      'No collaboration activity yet.',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  );
                }

                final visibleItems = items.take(3).toList();

                return Column(
                  children: List.generate(visibleItems.length, (index) {
                    final item = visibleItems[index];
                    return Column(
                      children: [
                        _ActivityRow(
                          item: item,
                          onTap: onViewRequestsPressed,
                        ),
                        if (index < visibleItems.length - 1)
                          Divider(
                            color: colors.border.withValues(alpha: 0.6),
                            height: 24,
                          ),
                      ],
                    );
                  }),
                );
              }

              final errorText = state is RequestsError
                  ? state.message
                  : 'Unable to load recent activity.';

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  errorText,
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActivityItem {
  final CollaborationRequest request;
  final bool isIncoming;

  _ActivityItem({required this.request, required this.isIncoming});
}

class _ActivityRow extends StatelessWidget {
  final _ActivityItem item;
  final VoidCallback onTap;

  const _ActivityRow({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final req = item.request;
    final status = req.status.toLowerCase();

    final initials = _getInitials(
      item.isIncoming ? req.senderName : req.projectTitle,
    );
    final title = _buildTitle(req, item.isIncoming, status);
    final subtitle = _buildSubtitle(req, item.isIncoming);

    Color badgeBg;
    Color badgeText;
    String badgeLabel;

    if (status == 'accepted') {
      badgeBg = const Color(0xFF10B981).withValues(alpha: 0.12);
      badgeText = const Color(0xFF059669);
      badgeLabel = 'Accepted';
    } else if (status == 'declined') {
      badgeBg = const Color(0xFFEF4444).withValues(alpha: 0.12);
      badgeText = const Color(0xFFDC2626);
      badgeLabel = 'Declined';
    } else {
      badgeBg = const Color(0xFFF59E0B).withValues(alpha: 0.14);
      badgeText = const Color(0xFFD97706);
      badgeLabel = 'Pending';
    }

    final avatarBg = item.isIncoming
        ? const Color(0xFF0EA5E9).withValues(alpha: 0.12)
        : const Color(0xFF6366F1).withValues(alpha: 0.12);
    final avatarColor = item.isIncoming
        ? const Color(0xFF0284C7)
        : const Color(0xFF4F46E5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: avatarBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: TextStyle(
                  color: avatarColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badgeLabel,
                style: TextStyle(
                  color: badgeText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getInitials(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return 'DV';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _buildTitle(
    CollaborationRequest req,
    bool isIncoming,
    String status,
  ) {
    if (isIncoming) {
      final name = req.senderName.isNotEmpty ? req.senderName : 'Developer';
      if (status == 'accepted') return 'You accepted $name\'s request';
      if (status == 'declined') return 'You declined $name\'s request';
      return '$name wants to collaborate';
    } else {
      if (status == 'accepted') return 'Your request was accepted';
      if (status == 'declined') return 'Your request was declined';
      return 'Your request is waiting';
    }
  }

  String _buildSubtitle(CollaborationRequest req, bool isIncoming) {
    final project =
        req.projectTitle.isNotEmpty ? req.projectTitle : 'Project';
    final timeStr = _formatRelativeTime(req.createdAt, isIncoming);
    return '$project · $timeStr';
  }

  String _formatRelativeTime(DateTime? date, bool isIncoming) {
    if (date == null) return isIncoming ? 'Received recently' : 'Sent recently';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays == 1) return isIncoming ? 'Yesterday' : 'Sent yesterday';
    return '${diff.inDays} days ago';
  }
}
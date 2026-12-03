import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devsync/core/theme/app_theme.dart';

import '../../data/models/request_model.dart';
import '../cubit/requests_cubit.dart';

/// Card displaying a collaboration request and actions for pending incoming items.
class RequestCard extends StatelessWidget {
  final CollaborationRequest request;
  final bool incoming;
  final bool processing;

  const RequestCard({
    super.key,
    required this.request,
    required this.incoming,
    required this.processing,
  });

  Future<void> _confirm(BuildContext context, String status) async {
    final accepted = status == 'accepted';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(accepted ? 'Accept request?' : 'Decline request?'),
        content: Text(
          'This will ${accepted ? 'accept' : 'decline'} '
          'the collaboration request for '
          '${request.projectTitle}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(accepted ? 'Accept' : 'Decline'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await context.read<RequestsCubit>().updateRequestStatus(
      request.requestId,
      status,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final statusColor = switch (request.status) {
      'accepted' => colors.success,
      'declined' => colors.error,
      _ => colors.warning,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border.withValues(alpha: 0.85)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project title + status badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.projectTitle,
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  request.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (incoming) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 15,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'From: ${request.senderName}',
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
          if (request.createdAt != null) ...[
            const SizedBox(height: 8),
            Text(
              MaterialLocalizations.of(context)
                  .formatMediumDate(request.createdAt!.toLocal()),
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: processing
                  ? null
                  : () => AppRoutes.openCollaboration(context, request),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                request.status == 'accepted'
                    ? 'Open collaboration'
                    : 'View details',
              ),
            ),
          ),
          if (incoming && request.status == 'pending') ...[
            const SizedBox(height: 16),
            if (processing)
              const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _confirm(context, 'declined'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.textMain,
                        side: BorderSide(
                          color: colors.border.withValues(alpha: 0.9),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _confirm(context, 'accepted'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Theme.of(context)
                            .colorScheme
                            .onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

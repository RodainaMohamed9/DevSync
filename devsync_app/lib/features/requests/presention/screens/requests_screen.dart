
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';

import '../../data/models/request_model.dart';

import '../cubit/requests_cubit.dart';
import '../cubit/requests_state.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RequestsCubit()..loadRequests(),
      child: const _RequestsBody(),
    );
  }
}

class _RequestsBody extends StatelessWidget {
  const _RequestsBody();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<DevSyncColors>()!;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: const Text('Collaboration Requests'),
          actions: [
            IconButton(
              tooltip: 'Refresh requests',
              onPressed: context
                  .read<RequestsCubit>()
                  .loadRequests,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            indicatorColor: colors.primary,
            labelColor: colors.primary,
            tabs: const [
              Tab(text: 'Incoming'),
              Tab(text: 'Sent'),
            ],
          ),
        ),
        body: BlocConsumer<RequestsCubit, RequestsState>(
          listenWhen: (previous, current) =>
              current is RequestsLoaded &&
              current.operationMessage != null &&
              (previous is! RequestsLoaded ||
                  previous.operationMessage !=
                      current.operationMessage),
          listener: (context, state) {
            if (state is! RequestsLoaded) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.operationMessage!,
                ),
              ),
            );
          },
          builder: (context, state) {
            if (state is RequestsInitial ||
                state is RequestsLoading) {
              return Center(
                child: CircularProgressIndicator(
                  color: colors.primary,
                ),
              );
            }

            if (state is RequestsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: colors.error,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: context
                            .read<RequestsCubit>()
                            .loadRequests,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is RequestsLoaded) {
              return TabBarView(
                children: [
                  _RequestList(
                    requests: state.incomingRequests,
                    incoming: true,
                    state: state,
                  ),
                  _RequestList(
                    requests: state.sentRequests,
                    incoming: false,
                    state: state,
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  final List<CollaborationRequest> requests;
  final bool incoming;
  final RequestsLoaded state;

  const _RequestList({
    required this.requests,
    required this.incoming,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<DevSyncColors>()!;

    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.handshake_outlined,
              color: colors.textSecondary,
              size: 56,
            ),
            const SizedBox(height: 16),
            Text(
              incoming
                  ? 'No incoming requests.'
                  : 'No sent requests.',
              style: TextStyle(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];

        return _RequestCard(
          key: ValueKey(request.requestId),
          request: request,
          incoming: incoming,
          processing:
              state.isProcessing(request.requestId),
        );
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  final CollaborationRequest request;
  final bool incoming;
  final bool processing;

  const _RequestCard({
    super.key,
    required this.request,
    required this.incoming,
    required this.processing,
  });

  Future<void> _confirm(
    BuildContext context,
    String status,
  ) async {
    final accepted = status == 'accepted';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          accepted
              ? 'Accept request?'
              : 'Decline request?',
        ),
        content: Text(
          'This will ${accepted ? 'accept' : 'decline'} '
          'the collaboration request for '
          '${request.projectTitle}.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: Text(
              accepted ? 'Accept' : 'Decline',
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await context
        .read<RequestsCubit>()
        .updateRequestStatus(
          request.requestId,
          status,
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<DevSyncColors>()!;

    final statusColor = switch (request.status) {
      'accepted' => colors.success,
      'declined' => colors.error,
      _ => colors.warning,
    };

    return Card(
      color: colors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.projectTitle,
              style: TextStyle(
                color: colors.textMain,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (incoming) ...[
              const SizedBox(height: 6),
              Text(
                'From: ${request.senderName}',
                style: TextStyle(
                  color: colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              request.status.toUpperCase(),
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (request.createdAt != null) ...[
              const SizedBox(height: 8),
              Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(
                  request.createdAt!.toLocal(),
                ),
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
            if (incoming &&
                request.status == 'pending') ...[
              const SizedBox(height: 16),
              if (processing)
                const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _confirm(context, 'declined'),
                        child: const Text('Decline'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            _confirm(context, 'accepted'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.success,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Accept'),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

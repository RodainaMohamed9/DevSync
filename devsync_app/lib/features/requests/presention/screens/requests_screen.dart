import 'package:devsync/core/theme/app_colors.dart';
import 'package:devsync/features/requests/presention/cubit/requests_cubit.dart';
import 'package:devsync/features/requests/presention/cubit/requests_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RequestsCubit()..loadRequests(),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: Theme.of(context)
              .extension<DevSyncColors>()!
              .background,
          appBar: AppBar(
            title: const Text('Collaboration Requests'),
            bottom: TabBar(
              tabs: [
                Tab(text: 'Incoming'),
                Tab(text: 'Sent'),
              ],
              indicatorColor: Theme.of(context)
                  .extension<DevSyncColors>()!
                  .primary,
              labelColor: Theme.of(context).extension<DevSyncColors>()!.primary,
            ),
          ),
          body: BlocBuilder<RequestsCubit, RequestsState>(
            builder: (context, state) {
              if (state is RequestsLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context)
                        .extension<DevSyncColors>()!
                        .primary,
                  ),
                );
              }
              if (state is RequestsError) {
                return Center(
                  child: Text(
                    state.message,
                    style: const TextStyle(color: AppColors.error),
                  ),
                );
              }
              if (state is RequestsLoaded) {
                return TabBarView(
                  children: [
                    _buildRequestList(context, state.incomingRequests, true),
                    _buildRequestList(context, state.sentRequests, false),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRequestList(
    BuildContext context,
    List<dynamic> requests,
    bool isIncoming,
  ) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    if (requests.isEmpty) {
      return Center(
        child: Text(
          'No requests found.',
          style: TextStyle(color: colors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final req = requests[index];
        return Card(
          color: colors.surface,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              isIncoming ? req.senderName : req.projectTitle,
              style: TextStyle(color: colors.textMain),
            ),
            subtitle: Text(
              'Status: ${req.status.toUpperCase()}',
              style: TextStyle(
                color: req.status == 'accepted'
                    ? colors.success
                    : (req.status == 'declined'
                          ? colors.error
                          : colors.warning),
              ),
            ),
            trailing: isIncoming && req.status == 'pending'
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.check_circle, color: colors.success),
                        onPressed: () => context
                            .read<RequestsCubit>()
                            .updateRequestStatus(req.requestId, 'accepted'),
                      ),
                      IconButton(
                        icon: Icon(Icons.cancel, color: colors.error),
                        onPressed: () => context
                            .read<RequestsCubit>()
                            .updateRequestStatus(req.requestId, 'declined'),
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }
}

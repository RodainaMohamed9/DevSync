
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devsync/core/theme/app_theme.dart';
import '../../data/models/request_model.dart';
import '../cubit/requests_cubit.dart';
import '../cubit/requests_state.dart';
import '../widgets/request_card.dart';
import '../widgets/requests_header_tabs.dart';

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
  static const _accentBlue = Color(0xFF0284C7);

  const _RequestsBody();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Column(
            children: [
              const RequestsHeaderAndTabs(),
              Expanded(
                child: BlocConsumer<RequestsCubit, RequestsStates>(
                  listenWhen: (previous, current) {
                    return current is RequestsSuccessState &&
                        current.operationMessage != null &&
                        (previous is! RequestsSuccessState ||
                            previous.operationMessage !=
                                current.operationMessage);
                  },
                  listener: (context, state) {
                    if (state is RequestsSuccessState &&
                        state.operationMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.operationMessage!),
                          backgroundColor: state.operationFailed
                              ? colors.error
                              : null,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is RequestsInitialState ||
                        state is RequestsLoadingState) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: _accentBlue,
                        ),
                      );
                    }

                    if (state is RequestsErrorState) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 420,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: colors.border.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    color: colors.error,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    state.errorMessage,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: colors.textMain,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: context
                                        .read<RequestsCubit>()
                                        .loadRequests,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    if (state is RequestsSuccessState) {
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
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  static const _accentBlue = Color(0xFF0284C7);

  final List<CollaborationRequest> requests;
  final bool incoming;
  final RequestsSuccessState state;

  const _RequestList({
    required this.requests,
    required this.incoming,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    if (requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.85),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _accentBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.handshake_outlined,
                      color: _accentBlue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    incoming
                        ? 'No incoming requests yet'
                        : 'No sent requests yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textMain,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    incoming
                        ? 'When someone invites you to collaborate on a project, it will show up here.'
                        : 'Requests you send to join projects will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: RequestCard(
              key: ValueKey(request.requestId),
              request: request,
              incoming: incoming,
              processing: state.pendingOperations.contains(
                request.requestId,
              ),
            ),
          ),
        );
      },
    );
  }
}

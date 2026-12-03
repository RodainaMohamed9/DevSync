import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/requests/data/models/request_model.dart';
import 'package:devsync/features/requests/presention/cubit/requests_cubit.dart';
import 'package:devsync/features/requests/presention/cubit/requests_state.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'collaboration_activity_row.dart';

class CollaborationActivitySection extends StatelessWidget {
  final VoidCallback onViewRequestsPressed;

  const CollaborationActivitySection({
    super.key,
    required this.onViewRequestsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = ResponsiveLayout.metricsOf(context);
    final screenWidth = screenSize.width;

    return BlocProvider(
      create: (_) => RequestsCubit()..loadRequests(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Collaboration activity',
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: screenWidth * 0.051,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextButton(
                onPressed: onViewRequestsPressed,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'View requests',
                  style: TextStyle(
                    color: const Color(0xFF0284C7),
                    fontSize: screenWidth * 0.033,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenSize.height * 0.02),
          BlocBuilder<RequestsCubit, RequestsStates>(
            builder: (context, state) {
              if (state is RequestsInitialState ||
                  state is RequestsLoadingState) {
                return _buildLoading(context);
              }

              if (state is RequestsSuccessState) {
                return _buildActivityList(context, state);
              }

              if (state is RequestsErrorState) {
                return _buildMessage(context, state.errorMessage);
              }

              return _buildMessage(context, 'Unable to load recent activity.');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = ResponsiveLayout.metricsOf(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenSize.height * 0.02),
      child: Center(
        child: SizedBox(
          width: screenSize.width * 0.056,
          height: screenSize.width * 0.056,
          child: CircularProgressIndicator(
            strokeWidth: screenSize.width * 0.005,
            color: colors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildActivityList(BuildContext context, RequestsSuccessState state) {
    final items = [
      ...state.incomingRequests.map(
        (request) => _ActivityItem(request: request, isIncoming: true),
      ),
      ...state.sentRequests.map(
        (request) => _ActivityItem(request: request, isIncoming: false),
      ),
    ];

    items.sort((first, second) {
      final firstDate = first.request.createdAt ?? DateTime(2000);
      final secondDate = second.request.createdAt ?? DateTime(2000);

      return secondDate.compareTo(firstDate);
    });

    if (items.isEmpty) {
      return _buildMessage(context, 'No collaboration activity yet.');
    }

    final visibleItems = items.take(3).toList();

    return Column(
      children: List.generate(visibleItems.length, (index) {
        final item = visibleItems[index];

        return Column(
          children: [
            _ActivityRow(item: item, onTap: onViewRequestsPressed),
            if (index < visibleItems.length - 1)
              Divider(
                color: Theme.of(context)
                    .extension<DevSyncColors>()!
                    .border
                    .withValues(alpha: 0.6),
                height: ResponsiveLayout.metricsOf(context).height * 0.03,
              ),
          ],
        );
      }),
    );
  }

  Widget _buildMessage(BuildContext context, String message) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = ResponsiveLayout.metricsOf(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenSize.width * 0.041),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenSize.width * 0.041),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: colors.textSecondary,
          fontSize: screenSize.width * 0.033,
        ),
      ),
    );
  }
}

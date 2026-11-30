import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/home/presention/cubit/home_state.dart';
import 'package:devsync/features/home/presention/widgets/home_body.dart';
import 'package:devsync/features/home/presention/widgets/home_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onExplore, onMatches, onRequests;
  final ValueChanged<bool>? onNotificationRequest;
  const HomeScreen({
    super.key,
    this.onExplore,
    this.onMatches,
    this.onRequests,
    this.onNotificationRequest,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocProvider(
      create: (_) => HomeCubit()..loadUserData(),
      child: Scaffold(
        backgroundColor: colors.background,
        body: BlocBuilder<HomeCubit, HomeStates>(
          builder: (context, state) {
            if (state is HomeInitialState || state is HomeLoadingState) {
              return Center(
                child: CircularProgressIndicator(color: colors.primary),
              );
            }

            if (state is HomeEmptyState) {
              return HomeMessage(
                message: 'No profile data found.',
                onPressed: context.read<HomeCubit>().loadUserData,
              );
            }

            if (state is HomeErrorState) {
              return HomeMessage(
                message: state.errorMessage,
                onPressed: context.read<HomeCubit>().loadUserData,
              );
            }

            if (state is HomeSuccessState) {
              return HomeBody(
                user: state.user,
                onExplore: onExplore,
                onMatches: onMatches,
                onRequests: onRequests,
                onNotificationRequest: onNotificationRequest,
                matches: state.matches,
                bundle: state.bundle,
                matchingFailed: state.matchingFailed,
                developers: state.developers,
                developerFailed: state.developerFailed,
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

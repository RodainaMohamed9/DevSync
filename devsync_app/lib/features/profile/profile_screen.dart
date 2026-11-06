import 'package:devsync/features/profile/cubit/profile_cubit.dart';
import 'package:devsync/features/profile/cubit/profile_state.dart';
import 'package:devsync/features/profile/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocProvider(
      create: (context) => ProfileCubit()..loadProfile(),
      child: Scaffold(
        backgroundColor: colors.background,
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading || state is ProfileInitial) {
              return Center(
                child: CircularProgressIndicator(color: colors.primary),
              );
            }
            if (state is ProfileError) {
              return Center(
                child: Text(
                  state.message,
                  style: TextStyle(color: colors.error),
                ),
              );
            }
            if (state is ProfileLoaded) {
              return ProfileView(userData: state.userData);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

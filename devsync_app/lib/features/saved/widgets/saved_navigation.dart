import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/saved_projects_cubit.dart';

Future<T?> pushWithSavedProjects<T>(BuildContext context, Widget page) {
  final cubit = context.read<SavedProjectsCubit>();
  return Navigator.of(context).push<T>(
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: cubit, child: page),
    ),
  );
}

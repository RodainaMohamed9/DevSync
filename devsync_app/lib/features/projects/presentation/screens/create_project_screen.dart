import 'package:devsync/core/widgets/devsync_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/project_model.dart';
import '../../data/repositories/project_repository.dart';
import '../cubit/projects_cubit.dart';
import '../cubit/projects_state.dart';
import '../widgets/project_form_fields.dart';
import '../widgets/project_skills_selector.dart';

part 'project_form.dart';

class CreateProjectScreen extends StatelessWidget {
  final ProjectModel? project;

  const CreateProjectScreen({super.key, this.project});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectsCubit(),
      child: _ProjectForm(project: project),
    );
  }
}

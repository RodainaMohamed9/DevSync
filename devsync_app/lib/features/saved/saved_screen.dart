import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../recommendations/widgets/recommendation_card.dart';
import 'cubit/saved_projects_cubit.dart';
import 'cubit/saved_projects_state.dart';
class SavedScreen extends StatelessWidget {
 const SavedScreen({super.key});
 @override Widget build(BuildContext context) => Scaffold(
 appBar: AppBar(title: const Text('Saved Projects')),
 body: BlocBuilder<SavedProjectsCubit, SavedProjectsState>(builder: (context,state) {
 if (state.status == SavedProjectsStatus.failure) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(state.errorMessage ?? 'Unable to load saved projects.'), TextButton(onPressed: context.read<SavedProjectsCubit>().loadSavedProjects, child: const Text('Retry'))]));
 if (state.status != SavedProjectsStatus.success) return const Center(child: CircularProgressIndicator());
 return RefreshIndicator(onRefresh: context.read<SavedProjectsCubit>().loadSavedProjects, child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
 if (state.projects.isEmpty) const Center(child: Text('No saved projects yet.')),
 ...state.projects.map((item) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: RecommendationCard(key: ValueKey(item.id), project: item.project, projectData: item.project.toCardMap())))),
 ]));
 }));
}

import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import 'data/growth_repository.dart';
import 'data/roadmap_repository.dart';
import 'presentation/cubit/growth_cubit.dart';
import 'presentation/widgets/growth_roadmap.dart';

class LegacyGrowthScreen extends StatelessWidget {
  final List<String> skills;
  final VoidCallback? onHome;
  const LegacyGrowthScreen({super.key, required this.skills, this.onHome});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        GrowthCubit(GrowthRepository(), RoadmapRepository())..restore(),
    child: _GrowthView(skills: skills, onHome: onHome),
  );
}

class _GrowthView extends StatefulWidget {
  final List<String> skills;
  final VoidCallback? onHome;
  const _GrowthView({required this.skills, this.onHome});
  @override
  State<_GrowthView> createState() => _GrowthViewState();
}

class _GrowthViewState extends State<_GrowthView> {
  static const goals = [
    'Mobile Development',
    'Backend Development',
    'Frontend Development',
    'AI & Data Science',
    'Explore my potential',
  ];
  String goal = goals.last;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return Scaffold(
      backgroundColor: c.background,
      appBar: DevSyncAppBar(
        backgroundColor: c.background,
        title: const Text('Growth Studio'),
      ),
      body: BlocBuilder<GrowthCubit, GrowthState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (state.restoring) ...[
              const Center(child: CircularProgressIndicator()),
            ] else if (state.restoreFailed) ...[
              Text(state.error!),
              OutlinedButton(
                onPressed: context.read<GrowthCubit>().restore,
                child: const Text('Retry'),
              ),
            ] else if (state.plan != null) ...[
              GrowthRoadmap(
                plan: state.plan!,
                goal: state.goal,
                repository: context.read<GrowthCubit>().roadmaps,
                onHome: widget.onHome,
              ),
              const SizedBox(height: 20),
              if (widget.onHome != null)
                OutlinedButton.icon(
                  onPressed: widget.onHome,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Back to Home'),
                ),
              OutlinedButton(
                onPressed: () async {
                  final cubit = context.read<GrowthCubit>();
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Choose another goal?'),
                      content: const Text(
                        'Generating a new roadmap will replace your saved plan and progress.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Continue'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && !cubit.isClosed) cubit.reset();
                },
                child: const Text('Choose another goal'),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.border),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      color: c.primary,
                      size: 30,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Build your next version.',
                      style: TextStyle(
                        color: c.textMain,
                        fontSize: 27,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'A personal learning path powered by your skills and goals.',
                      style: TextStyle(color: c.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Choose your direction',
                style: TextStyle(
                  color: c.textMain,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in goals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: state.loading
                          ? null
                          : () {
                              setState(() {
                                goal = item;
                              });
                            },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: goal == item ? c.primary : c.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: TextStyle(color: c.textMain),
                              ),
                            ),
                            Icon(
                              goal == item
                                  ? Icons.check_circle_outline
                                  : Icons.circle_outlined,
                              color: goal == item ? c.primary : c.textSecondary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(state.error!, style: TextStyle(color: c.error)),
                ),
              if (widget.skills.isEmpty)
                Text(
                  'Add skills to your profile first.',
                  style: TextStyle(color: c.textSecondary),
                ),
              FilledButton.icon(
                onPressed: state.loading || widget.skills.isEmpty
                    ? null
                    : () => context.read<GrowthCubit>().generate(goal),
                icon: state.loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined),
                label: Text(
                  state.loading
                      ? 'Creating your roadmap...'
                      : 'Generate my roadmap',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

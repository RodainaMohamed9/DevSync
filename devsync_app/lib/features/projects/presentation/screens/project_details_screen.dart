import 'package:devsync/features/projects/presentation/widgets/live_project_guard.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';

import '../../../recommendations/models/recommendation_model.dart';

import 'package:devsync/features/requests/presention/widgets/send_request_button.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../saved/widgets/save_project_button.dart';
import '../../data/models/discovery_project.dart';
import '../widgets/project_details_header_match.dart';
import '../widgets/project_details_skills_steps.dart';
import '../widgets/project_readiness.dart';
import '../widgets/project_blueprint_card.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final DiscoveryProject project;
  final Recommendation? recommendation;

  const ProjectDetailsScreen({
    super.key,
    required this.project,
    this.recommendation,
  });

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  DiscoveryProject get project => widget.project;

  Future<void> _openRepo(BuildContext context) async {
    final uri = Uri.tryParse(project.repositoryUrl.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid repository URL.')));
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open repository.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (project.isExternal) return _buildDetails(context);
    return LiveProjectGuard(
      key: ValueKey(project.projectId),
      projectId: project.projectId,
      requireOpen: false,
      loading: Scaffold(
        appBar: DevSyncAppBar(title: const Text('Project details')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      unavailable: Scaffold(
        appBar: DevSyncAppBar(title: const Text('Project details')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This project has been deleted or is no longer available.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      child: _buildDetails(context),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      backgroundColor: c.background,
      appBar: DevSyncAppBar(
        title: const Text('Project details'),
        actions: [
          SaveProjectButton(project: project),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProjectDetailsHeaderSection(
                          project: project,
                          accentBlue: c.primary,
                        ),
                        const SizedBox(height: 22),
                        ProjectDetailsMatchCard(
                          project: project,
                          recommendation: widget.recommendation,
                          accentBlue: c.primary,
                        ),
                        const SizedBox(height: 24),
                        if (!project.isExternal)
                          ProjectReadiness(
                            requiredSkills: project.requiredSkills,
                          ),
                        const SizedBox(height: 18),
                        if (project.isExternal && project.hasRepository) ...[
                          ProjectBlueprintCard(
                            repositoryUrl: project.repositoryUrl,
                          ),
                          const SizedBox(height: 18),
                        ],
                        ProjectDetailsContributionSkills(
                          project: project,
                          recommendation: widget.recommendation,
                          accentPurple: c.primary,
                        ),
                        const SizedBox(height: 18),
                        ProjectDetailsStepsSection(
                          project: project,
                          accentBlue: c.primary,
                          accentPurple: c.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: c.background,
                border: Border(
                  top: BorderSide(color: c.border.withValues(alpha: 0.6)),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Row(
                    children: [
                      if (project.isExternal)
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: project.hasRepository
                                ? () => _openRepo(context)
                                : null,
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Explore Repository'),
                            style: FilledButton.styleFrom(
                              backgroundColor: c.primary,
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .onPrimary,
                              minimumSize: const Size(0, 52),
                            ),
                          ),
                        )
                      else ...[
                        SizedBox(
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: project.repositoryUrl.isEmpty
                                ? null
                                : () => _openRepo(context),
                            icon: const Icon(Icons.code, size: 18),
                            label: const Text(
                              'Repository',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: c.surface,
                              foregroundColor: c.textMain,
                              side: BorderSide(color: c.border),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SendRequestButton(
                            key: ValueKey(project.uniqueKey),
                            project: project,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

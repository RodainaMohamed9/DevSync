import '../../../recommendations/models/recommendation_model.dart';

import 'package:devsync/features/requests/presention/widgets/send_request_button.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../saved/widgets/save_project_button.dart';
import '../../data/models/discovery_project.dart';
import '../widgets/project_details_header_match.dart';
import '../widgets/project_details_skills_steps.dart';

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
  static const _figmaBlue = Color(0xFF0284C7);
  static const _figmaPurple = Color(0xFF635BFF);

  bool _isStepDone = false;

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

  Widget _buildTopActionBox({required DevSyncColors c, required Widget child}) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border.withValues(alpha: 0.7)),
      ),
      child: Center(child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar (Figma rounded square close & bookmark buttons)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTopActionBox(
                    c: c,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  _buildTopActionBox(
                    c: c,
                    child: SaveProjectButton(project: project),
                  ),
                ],
              ),
            ),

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
                          accentBlue: _figmaBlue,
                        ),
                        const SizedBox(height: 22),
                        ProjectDetailsMatchCard(
                          project: project,
                          recommendation: widget.recommendation,
                          accentBlue: _figmaBlue,
                        ),
                        const SizedBox(height: 24),
                        ProjectDetailsContributionSkills(
                          project: project,
                          recommendation: widget.recommendation,
                          accentPurple: _figmaPurple,
                        ),
                        const SizedBox(height: 18),
                        ProjectDetailsStepsSection(
                          project: project,
                          accentBlue: _figmaBlue,
                          accentPurple: _figmaPurple,
                          isStepDone: _isStepDone,
                          onToggleStep: () =>
                              setState(() => _isStepDone = !_isStepDone),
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
                              foregroundColor: Colors.white,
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

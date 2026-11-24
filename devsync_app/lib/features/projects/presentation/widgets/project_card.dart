
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/project_model.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final bool busy;

  final VoidCallback onEdit;
  final VoidCallback onChangeStatus;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onEdit,
    required this.onChangeStatus,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<DevSyncColors>()!;

    final isOpen = project.status == 'open';

    final statusColor =
        isOpen ? colors.success : colors.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  project.title,
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(8),
                ),
                child: Text(
                  project.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            project.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: project.requiredSkills
                .map(
                  (skill) => Chip(
                    label: Text(skill),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          Text(
            '${project.difficulty} · '
            '${project.contributionType}',
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                  ),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      busy ? null : onChangeStatus,
                  icon: Icon(
                    isOpen
                        ? Icons.lock_outline
                        : Icons.lock_open_outlined,
                    size: 18,
                  ),
                  label: Text(
                    isOpen ? 'Close' : 'Reopen',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

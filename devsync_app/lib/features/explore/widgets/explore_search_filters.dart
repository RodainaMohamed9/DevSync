import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../cubit/explore_cubit.dart';
import '../cubit/explore_state.dart';

class ExploreSearchFilters extends StatelessWidget {
  final ExploreState state;

  const ExploreSearchFilters({
    super.key,
    required this.state,
  });

  String _sourceLabel(ExploreSourceFilter source) {
    switch (source) {
      case ExploreSourceFilter.all:
        return 'All';
      case ExploreSourceFilter.devsync:
        return 'DevSync';
      case ExploreSourceFilter.github:
        return 'GitHub';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final cubit = context.read<ExploreCubit>();
    const accentBlue = Color(0xFF0284C7);

    final activeFiltersCount =
        (state.sourceFilter != ExploreSourceFilter.all ? 1 : 0) +
            (state.difficulty != null ? 1 : 0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rounded White Search Field
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.border.withValues(alpha: 0.8),
                  ),
                ),
                child: TextField(
                  onChanged: cubit.search,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.textMain,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                    hintText: 'Search projects, skills, languages...',
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Horizontal Filter Pills Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Clickable Filters Reset Pill
                    Tooltip(
                      message: activeFiltersCount > 0
                          ? 'Reset filters'
                          : 'Active filters',
                      child: InkWell(
                        onTap: activeFiltersCount > 0
                            ? () {
                                cubit.filterBySource(ExploreSourceFilter.all);
                                cubit.filterByDifficulty(null);
                              }
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: activeFiltersCount > 0
                                  ? accentBlue.withValues(alpha: 0.5)
                                  : colors.border.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size: 15,
                                color: activeFiltersCount > 0
                                    ? accentBlue
                                    : colors.textMain,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Filters',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: activeFiltersCount > 0
                                      ? accentBlue
                                      : colors.textMain,
                                ),
                              ),
                              if (activeFiltersCount > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: accentBlue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$activeFiltersCount',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Source Filter Pills
                    ...ExploreSourceFilter.values.map((source) {
                      final selected = state.sourceFilter == source;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () => cubit.filterBySource(source),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? accentBlue.withValues(alpha: 0.1)
                                  : colors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? accentBlue
                                    : colors.border.withValues(alpha: 0.8),
                              ),
                            ),
                            child: Text(
                              _sourceLabel(source),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: selected
                                    ? accentBlue
                                    : colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    // Difficulty Dropdown Pill
                    Container(
                      height: 35,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: state.difficulty != null
                            ? accentBlue.withValues(alpha: 0.1)
                            : colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: state.difficulty != null
                              ? accentBlue
                              : colors.border.withValues(alpha: 0.8),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: state.difficulty ?? 'All',
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: state.difficulty != null
                                ? accentBlue
                                : colors.textSecondary,
                          ),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: state.difficulty != null
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: state.difficulty != null
                                ? accentBlue
                                : colors.textSecondary,
                          ),
                          items: [
                            'All',
                            'Beginner',
                            'Intermediate',
                            'Advanced',
                            'Unknown',
                          ]
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(
                                    value == 'All' ? 'Level: All' : value,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => cubit.filterByDifficulty(
                            value == 'All' ? null : value,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Projects Count & Sort Label Row
              if (state.status == ExploreStatus.success)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: '${state.filteredProjects.length} projects ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: colors.textMain,
                            ),
                          ),
                          const TextSpan(text: 'based on your filters'),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Best match',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: accentBlue,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: accentBlue,
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
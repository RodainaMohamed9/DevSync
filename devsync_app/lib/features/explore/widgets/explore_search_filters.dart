import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../cubit/explore_cubit.dart';
import '../cubit/explore_state.dart';

class ExploreSearchFilters extends StatefulWidget {
  final ExploreSuccessState state;
  const ExploreSearchFilters({super.key, required this.state});

  @override
  State<ExploreSearchFilters> createState() => _ExploreSearchFiltersState();
}

class _ExploreSearchFiltersState extends State<ExploreSearchFilters> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.state.query,
  );

  @override
  void didUpdateWidget(covariant ExploreSearchFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.query != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.state.query,
        selection: TextSelection.collapsed(offset: widget.state.query.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final cubit = context.read<ExploreCubit>();
    final state = widget.state;
    final active =
        state.query.isNotEmpty ||
        state.sourceFilter != ExploreSourceFilter.all ||
        state.difficulty != null;
    const sources = {
      ExploreSourceFilter.all: 'All sources',
      ExploreSourceFilter.devsync: 'DevSync',
      ExploreSourceFilter.github: 'GitHub',
    };
    const levels = {
      'All': 'All levels',
      'Beginner': 'Beginner',
      'Intermediate': 'Intermediate',
      'Advanced': 'Advanced',
      'Unknown': 'Unknown',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                onChanged: cubit.search,
                style: TextStyle(fontSize: 14, color: c.textMain),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search projects',
                  hintStyle: TextStyle(fontSize: 14, color: c.textSecondary),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: c.textSecondary,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 44,
                  ),
                  suffixIcon: state.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => cubit.search(''),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final source = _FilterMenu<ExploreSourceFilter>(
                    label: sources[state.sourceFilter]!,
                    tooltip: 'Project source',
                    selected: state.sourceFilter != ExploreSourceFilter.all,
                    value: state.sourceFilter,
                    options: sources,
                    onSelected: cubit.filterBySource,
                  );
                  final level = _FilterMenu<String>(
                    label: levels[state.difficulty ?? 'All'] ?? 'All levels',
                    tooltip: 'Difficulty level',
                    selected: state.difficulty != null,
                    value: state.difficulty ?? 'All',
                    options: levels,
                    onSelected: (value) =>
                        cubit.filterByDifficulty(value == 'All' ? null : value),
                  );
                  // Keep the two filters together on ordinary phones. Only stack
                  // when a very narrow layout or large accessibility text needs it.
                  final minWidth =
                      244 * MediaQuery.textScalerOf(context).scale(1);
                  if (constraints.maxWidth < minWidth) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [source, const SizedBox(height: 6), level],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: source),
                      const SizedBox(width: 8),
                      Expanded(child: level),
                    ],
                  );
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${state.filteredProjects.length} projects',
                      style: TextStyle(color: c.textSecondary, fontSize: 12),
                    ),
                  ),
                  if (active)
                    TextButton(
                      onPressed: cubit.clearFilters,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 12),
                      ),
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

class _FilterMenu<T> extends StatelessWidget {
  final String label;
  final String tooltip;
  final bool selected;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;
  const _FilterMenu({
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.value,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return PopupMenuButton<T>(
      tooltip: tooltip,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (_) => options.entries
          .map(
            (entry) =>
                PopupMenuItem<T>(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: .08) : c.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: selected ? c.primary : c.textMain,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

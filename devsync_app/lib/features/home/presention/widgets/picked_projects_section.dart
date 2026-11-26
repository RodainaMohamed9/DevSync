import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';

class PickedProjectsSection extends StatefulWidget {
  final List<dynamic> matches;
  final dynamic bundle;
  final bool matchingFailed;
  final VoidCallback onSeeAllPressed;

  const PickedProjectsSection({
    super.key,
    required this.matches,
    required this.bundle,
    required this.matchingFailed,
    required this.onSeeAllPressed,
  });

  @override
  State<PickedProjectsSection> createState() => _PickedProjectsSectionState();
}

class _PickedProjectsSectionState extends State<PickedProjectsSection> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final items = widget.matches.take(5).toList();
    const figmaBlue = Color(0xFF0284C7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Header: FOR YOUR STACK + Picked for your skills + See all
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FOR YOUR STACK',
                    style: TextStyle(
                      color: figmaBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Picked for your skills',
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: widget.onSeeAllPressed,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'See all',
                style: TextStyle(
                  color: figmaBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (widget.matchingFailed)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Recommendations unavailable. Pull down to retry.',
              style: TextStyle(color: colors.textSecondary, fontSize: 13),
            ),
          )
        else if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'No recommendations found.',
              style: TextStyle(color: colors.textSecondary, fontSize: 13),
            ),
          )
        else ...[
          SizedBox(
            height: 335,
            child: PageView.builder(
              controller: _pageController,
              itemCount: items.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final match = items[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: RecommendationCard(
                      project: match.project,
                      result: widget.bundle?.result,
                      recommendation: match.recommendation,
                      projectData: match.project.toCardMap(),
                    ),
                  ),
                );
              },
            ),
          ),
          if (items.length > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(items.length, (index) {
                final isActive = index == _currentIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isActive ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isActive
                        ? colors.primary
                        : colors.textSecondary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ],
        ],
      ],
    );
  }
}
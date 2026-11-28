import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';

class PickedProjectsSection extends StatefulWidget {
  final List<MatchedProject> matches;
  final RecommendationBundle? bundle;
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
  State<PickedProjectsSection> createState() =>
      _PickedProjectsSectionState();
}

class _PickedProjectsSectionState extends State<PickedProjectsSection> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant PickedProjectsSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.matches.length != widget.matches.length) {
      _currentIndex = 0;

      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = MediaQuery.sizeOf(context);
    final textScale = screenSize.width / 390;
    final items = widget.matches.take(5).toList();

    final pageHeight = screenSize.height * 0.43;

    const sectionColor = Color(0xFF0284C7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FOR YOUR STACK',
                    style: TextStyle(
                      color: sectionColor,
                      fontSize: 10 * textScale,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.005),
                  Text(
                    'Picked for your skills',
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 20 * textScale,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: widget.onSeeAllPressed,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: screenSize.width * 0.015,
                  vertical: screenSize.height * 0.005,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'See all',
                style: TextStyle(
                  color: sectionColor,
                  fontSize: 13 * textScale,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: screenSize.height * 0.018),
        if (widget.matchingFailed)
          _buildMessage(
            context,
            'Recommendations unavailable. Pull down to retry.',
          )
        else if (items.isEmpty)
          _buildMessage(
            context,
            'No recommendations found.',
          )
        else ...[
            SizedBox(
              height: pageHeight,
              child: PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final match = items[index];

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenSize.width * 0.005,
                    ),
                    child: RecommendationCard(
                      project: match.project,
                      result: widget.bundle?.result,
                      recommendation: match.recommendation,
                      projectData: match.project.toCardMap(),
                    ),
                  );
                },
              ),
            ),
            if (items.length > 1) ...[
              SizedBox(height: screenSize.height * 0.01),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(items.length, (index) {
                  final isActive = index == _currentIndex;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: EdgeInsets.symmetric(
                      horizontal: screenSize.width * 0.008,
                    ),
                    width: isActive
                        ? screenSize.width * 0.046
                        : screenSize.width * 0.015,
                    height: screenSize.height * 0.007,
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

  Widget _buildMessage(BuildContext context, String message) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = MediaQuery.sizeOf(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenSize.width * 0.045),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenSize.width * 0.045),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: colors.textSecondary,
          fontSize: screenSize.width * 0.033,
        ),
      ),
    );
  }
}
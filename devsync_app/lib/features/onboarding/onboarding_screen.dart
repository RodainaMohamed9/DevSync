import 'package:devsync/core/widgets/devsync_logo.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import 'onboarding_art.dart';

class OnboardingScreen extends StatefulWidget {
  static const preferenceKey = 'devsync_intro_seen_v1';
  final Widget next;
  const OnboardingScreen({super.key, required this.next});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;
  bool _finishing = false;
  static const _titles = [
    'Find your people.',
    'Build something real.',
    'Grow with purpose.',
  ];
  static const _descriptions = [
    'Discover developers with shared and complementary skills.',
    'Find projects that fit your skills and collaborate with other developers.',
    'Explore personalized learning paths and build the skills you need next.',
  ];
  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await (await SharedPreferences.getInstance()).setBool(
        OnboardingScreen.preferenceKey,
        true,
      );
    } catch (_) {
      /* Continue even if local storage is unavailable. */
    }
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => widget.next));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      const DevSyncLogo(size: 34),
                      const SizedBox(width: 8),
                      const Text(
                        'DevSync',
                        style: TextStyle(
                          color: AppColors.lightTextMain,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _finishing ? null : _finish,
                        child: const Text(
                          'Skip',
                          style: TextStyle(color: AppColors.primaryVioletLight),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: 3,
                      onPageChanged: (value) => setState(() => _index = value),
                      itemBuilder: (_, i) => LayoutBuilder(
                        builder: (_, constraints) => SingleChildScrollView(
                          child: Column(
                            children: [
                              SizedBox(
                                height: (constraints.maxHeight * .58)
                                    .clamp(140.0, 320.0)
                                    .toDouble(),
                                child: Center(
                                  child: OnboardingArt(
                                    key: ValueKey(i),
                                    page: i,
                                    active: i == _index,
                                    reduced: reduced,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                [
                                  '01 / CONNECT',
                                  '02 / COLLABORATE',
                                  '03 / EVOLVE',
                                ][i],
                                style: const TextStyle(
                                  color: AppColors.primaryVioletLight,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _titles[i],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.lightTextMain,
                                  fontSize: 32,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _descriptions[i],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.lightTextSecondary,
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => AnimatedContainer(
                        duration: Duration(milliseconds: reduced ? 0 : 250),
                        margin: const EdgeInsets.all(4),
                        width: i == _index ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? AppColors.primaryVioletLight
                              : AppColors.lightBorder,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: _finishing
                          ? null
                          : () {
                              if (_index == 2) {
                                _finish();
                              } else if (reduced) {
                                _pages.jumpToPage(_index + 1);
                              } else {
                                _pages.nextPage(
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeInOutCubic,
                                );
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryVioletLight,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_index == 2 ? 'Get started' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

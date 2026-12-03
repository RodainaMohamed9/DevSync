import 'package:devsync/core/localization/tr_material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../onboarding/onboarding_screen.dart';
import 'sync_mark.dart';

class SplashScreen extends StatefulWidget {
  final Widget next;
  const SplashScreen({super.key, required this.next});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  bool _started = false;
  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start(MediaQuery.disableAnimationsOf(context));
  }

  Future<void> _start(bool reduced) async {
    final seen = _seen();
    try {
      if (reduced) {
        _motion.value = 1;
      } else {
        await _motion.forward().orCancel;
      }
    } on TickerCanceled {
      return;
    }
    final completed = await seen;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: Duration(milliseconds: reduced ? 0 : 350),
        pageBuilder: (_, _, _) =>
            completed ? widget.next : OnboardingScreen(next: widget.next),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<bool> _seen() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(
            OnboardingScreen.preferenceKey,
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: AnimatedBuilder(
          animation: _motion,
          builder: (_, _) {
            final reveal = Curves.easeOutCubic.transform(
              ((_motion.value - .48) / .35).clamp(0.0, 1.0).toDouble(),
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 210,
                  height: 210,
                  child: CustomPaint(
                    painter: SyncMark(
                      _motion.value,
                      primary: theme.colorScheme.primary,
                      secondary: theme.colorScheme.secondary,
                    ),
                  ),
                ),
                Opacity(
                  opacity: reveal,
                  child: Transform.translate(
                    offset: Offset(0, 18 * (1 - reveal)),
                    child: Text(
                      'DevSync',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -2,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Opacity(
                  opacity: reveal,
                  child: Text(
                    'Connect. Collaborate. Evolve.',
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

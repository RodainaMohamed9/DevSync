import 'package:devsync/core/localization/tr_material.dart';

import '../../features/splash/sync_mark.dart';
import '../theme/app_theme.dart';

/// Branded route header, shared by the main tabs and nested routes.
/// The existing Navigator, route actions and caller overrides are preserved.
class DevSyncAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DevSyncAppBar({
    super.key,
    this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.elevation,
    this.iconTheme,
    this.titleTextStyle,
  });

  final Widget? title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final double? elevation;
  final IconThemeData? iconTheme;
  final TextStyle? titleTextStyle;

  static const double _toolbarHeight = 64;
  static const double _routeTitleHeight = 38;
  static const double _dividerHeight = 1;

  @override
  Size get preferredSize => Size.fromHeight(
    _toolbarHeight + _dividerHeight + (title == null ? 0 : _routeTitleHeight),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.extension<DevSyncColors>();
    final foreground = c?.textMain ?? theme.colorScheme.onSurface;
    final border = c?.border ?? theme.colorScheme.outlineVariant;
    final showBack =
        automaticallyImplyLeading &&
        (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);

    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor:
          backgroundColor ?? c?.background ?? theme.scaffoldBackgroundColor,
      foregroundColor: foreground,
      elevation: elevation ?? 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      toolbarHeight: _toolbarHeight,
      leadingWidth: 48,
      titleSpacing: showBack ? 0 : 12,
      iconTheme: iconTheme ?? IconThemeData(color: foreground, size: 22),
      title: _BrandWordmark(
        foreground: foreground,
        primary: c?.primary ?? theme.colorScheme.primary,
        secondary: c?.secondary ?? theme.colorScheme.secondary,
      ),
      actions: actions == null || actions!.isEmpty
          ? null
          : [...actions!, const SizedBox(width: 8)],
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(
          _dividerHeight + (title == null ? 0 : _routeTitleHeight),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              SizedBox(
                height: _routeTitleHeight,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: DefaultTextStyle(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (titleTextStyle ??
                                    theme.textTheme.titleLarge ??
                                    const TextStyle())
                                .copyWith(
                                  color: foreground,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.5,
                                  height: 1.15,
                                ),
                        child: title!,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Divider(
                height: _dividerHeight,
                thickness: _dividerHeight,
                color: border,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandWordmark extends StatelessWidget {
  const _BrandWordmark({
    required this.foreground,
    required this.primary,
    required this.secondary,
  });

  final Color foreground;
  final Color primary;
  final Color secondary;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 48,
              child: CustomPaint(
                painter: SyncMark(1, primary: primary, secondary: secondary),
              ),
            ),
          ),
          const SizedBox(width: 2),
          Text(
            'DevSync',
            maxLines: 1,
            style:
                (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
                    .copyWith(
                      color: foreground,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.15,
                      height: 1.1,
                    ),
          ),
        ],
      ),
    );
  }
}

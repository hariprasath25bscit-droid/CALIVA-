import 'package:flutter/widgets.dart';

/// Entrance animation for list items: fades and slides up with a small
/// per-index stagger (capped so long lists don't crawl).
/// Meaningful, not decorative — signals that new content has arrived.
class AnimatedListItem extends StatelessWidget {
  const AnimatedListItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = Duration(milliseconds: 40 * index.clamp(0, 8));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        // Respect reduced-motion/accessibility: settle instantly if requested.
        final reduceMotion =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        final value = reduceMotion ? 1.0 : t;
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 16),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

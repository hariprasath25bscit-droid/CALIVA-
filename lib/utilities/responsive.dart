import 'package:flutter/widgets.dart';

/// Breakpoints for adapting layouts to different Android screen sizes
/// (compact phones, large phones / landscape, tablets & foldables).
abstract final class Breakpoints {
  /// >= 600dp: large phone landscape, small tablet, foldable unfolded.
  static const double expanded = 600;

  /// >= 840dp: full tablet width — two/three column content.
  static const double large = 840;

  /// Content is centred and capped so text lines stay readable on tablets.
  static const double maxContentWidth = 720;
}

/// Responsive helpers used across screens (no duplicated MediaQuery logic).
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isExpanded => screenWidth >= Breakpoints.expanded;
  bool get isLarge => screenWidth >= Breakpoints.large;

  /// Grid column count for card lists at the current width.
  int get cardColumns => isLarge ? 3 : (isExpanded ? 2 : 1);
}

/// Centres content with a max width — the standard page body wrapper.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Breakpoints.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}

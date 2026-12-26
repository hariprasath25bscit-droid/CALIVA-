import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Pulsing skeleton placeholder shown while plan data loads.
/// Preferable to a bare spinner: it previews the layout that is coming.
class SkeletonCardList extends StatefulWidget {
  const SkeletonCardList({super.key, this.count = 4});

  final int count;

  @override
  State<SkeletonCardList> createState() => _SkeletonCardListState();
}

class _SkeletonCardListState extends State<SkeletonCardList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: context.l10n.loadingPlanSemantics,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final opacity = reduceMotion ? 0.5 : 0.35 + 0.3 * _controller.value;
            Widget bar(double w, double h) => Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: scheme.onSurfaceVariant.withValues(alpha: opacity),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            );
            return ListView.separated(
              padding: AppSpacing.page,
              itemCount: widget.count,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                return Card(
                  child: Padding(
                    padding: AppSpacing.card,
                    child: Row(
                      children: [
                        bar(48, 48),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bar(180, 16),
                              const SizedBox(height: AppSpacing.sm),
                              bar(120, 12),
                              const SizedBox(height: AppSpacing.sm),
                              bar(90, 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Placeholder layout mirroring a report page while the first aggregation
/// runs, so content does not jump when data arrives.
class ReportSkeleton extends StatelessWidget {
  const ReportSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final Color tone = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget block(double height, {double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(color: tone, borderRadius: AppRadii.small),
    );
    return Semantics(
      liveRegion: true,
      label: 'Loading report',
      child: ExcludeSemantics(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          physics: const NeverScrollableScrollPhysics(),
          children: <Widget>[
            block(40),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.3,
              children: <Widget>[for (int i = 0; i < 4; i++) block(0)],
            ),
            const SizedBox(height: AppSpacing.lg),
            block(180),
            const SizedBox(height: AppSpacing.lg),
            for (int i = 0; i < 4; i++) ...<Widget>[
              block(72),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

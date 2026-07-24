import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Frames every report chart with a title, an optional trailing control, and
/// a fixed-height body so async chart swaps never shift the layout.
class ChartSection extends StatelessWidget {
  const ChartSection({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.height = 200,
    super.key,
  });

  final Widget child;
  final double height;
  final String? subtitle;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: theme.textTheme.titleMedium),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(subtitle!, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(height: height, width: double.infinity, child: child),
        ],
      ),
    );
  }
}

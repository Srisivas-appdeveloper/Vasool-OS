import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionEmptyState extends StatelessWidget {
  const CollectionEmptyState({
    this.title = 'No collections',
    this.message = 'There are no collections for this view.',
    super.key,
  });

  final String message;
  final String title;

  @override
  Widget build(BuildContext context) => AppEmptyState(
    icon: Icons.receipt_long_outlined,
    title: title,
    message: message,
  );
}

class CollectionNoResults extends StatelessWidget {
  const CollectionNoResults({required this.onClear, super.key});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => AppEmptyState(
    icon: Icons.search_off,
    title: 'No matching collections',
    message: 'Try another customer name or clear the filters.',
    actionLabel: 'Clear search',
    onAction: onClear,
  );
}

class CollectionLoadingSkeleton extends StatelessWidget {
  const CollectionLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: 'Loading collections',
    child: ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) => AppCard(
        child: SizedBox(
          height: 110,
          child: Row(
            children: <Widget>[
              const AppSkeletonLoader(
                height: 40,
                width: 40,
                borderRadius: AppRadii.pill,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const AppSkeletonLoader(height: 16, width: 160),
                    const SizedBox(height: AppSpacing.xs),
                    AppSkeletonLoader(
                      height: 12,
                      width: 100 + (index % 3) * 24,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

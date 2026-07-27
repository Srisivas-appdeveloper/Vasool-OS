import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/widgets/distance_chip.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionCustomerCard extends ConsumerWidget {
  const CollectionCustomerCard({
    required this.collection,
    required this.customer,
    required this.dueAmount,
    required this.remainingAmount,
    this.distanceMeters,
    this.onTap,
    this.onCollect,
    this.onSkip,
    super.key,
  });

  final Collection collection;
  final Customer customer;
  final double? distanceMeters;
  final String dueAmount;
  final VoidCallback? onCollect;
  final VoidCallback? onSkip;
  final VoidCallback? onTap;
  final String remainingAmount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final CollectionLocation location = customer.defaultLocation;

    final Color accentColor = switch (collection.status) {
      PaymentStatus.missed => AppColors.overdue,
      PaymentStatus.partial => AppColors.info,
      _ => AppColors.pending,
    };

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 4,
            height: 24,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: AppRadii.pill,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    CustomerAvatar(name: customer.fullName, photoPath: customer.photoPath),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            customer.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${customer.customerCode} · ${location.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (distanceMeters case final double meters)
                      DistanceChip(meters: meters),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _amount(context, strings.dueAmount, dueAmount, false),
                    ),
                    Expanded(
                      child: _amount(
                        context,
                        strings.remaining,
                        remainingAmount,
                        collection.hasOutstanding,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _call(context, ref, strings),
                        icon: const Icon(Icons.call_outlined, size: 18),
                        label: Text(strings.callCustomer),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _whatsApp(context, ref, strings),
                        icon: const Icon(Icons.chat_outlined, size: 18),
                        label: Text(strings.whatsappCustomer),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _navigate(context, ref, strings),
                        icon: const Icon(Icons.directions_outlined, size: 18),
                        label: Text(strings.navigateToCustomer),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onCollect,
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: Text(strings.quickCollect),
                      ),
                    ),
                  ],
                ),
                if (onSkip != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onSkip,
                      child: Text(strings.skipCollection),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _amount(BuildContext context, String label, String value, bool emphasize) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: emphasize ? AppColors.overdue : theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Future<void> _call(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
  ) async {
    final launcher = ref.read(externalAppLauncherProvider);
    final bool ok = await launcher.launch(
      launcher.buildTelUri(customer.mobileNumber),
    );
    if (!ok && context.mounted) {
      showAppSnackBar(context, message: strings.couldNotOpenDialer, isError: true);
    }
  }

  Future<void> _whatsApp(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
  ) async {
    final launcher = ref.read(externalAppLauncherProvider);
    final bool ok = await launcher.launch(
      launcher.buildWhatsAppUri(customer.mobileNumber),
      webFallback: launcher.buildWhatsAppWebFallbackUri(customer.mobileNumber),
    );
    if (!ok && context.mounted) {
      showAppSnackBar(
        context,
        message: strings.couldNotOpenWhatsApp,
        isError: true,
      );
    }
  }

  Future<void> _navigate(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
  ) async {
    final List<CollectionLocation> locations = customer.collectionLocations;
    CollectionLocation? target = customer.defaultLocation;
    if (locations.length > 1) {
      target = await showModalBottomSheet<CollectionLocation>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final CollectionLocation location in locations)
                ListTile(
                  leading: Icon(_iconFor(location.type)),
                  title: Text(location.label),
                  subtitle: Text(location.address),
                  onTap: () => Navigator.of(context).pop(location),
                ),
            ],
          ),
        ),
      );
    }
    if (target == null || !context.mounted) {
      return;
    }
    final launcher = ref.read(externalAppLauncherProvider);
    final bool ok = await launcher.launch(
      launcher.buildMapsUri(target),
      webFallback: launcher.buildMapsWebFallbackUri(target),
    );
    if (!ok && context.mounted) {
      showAppSnackBar(context, message: strings.couldNotOpenMaps, isError: true);
    }
  }

  IconData _iconFor(CollectionLocationType type) => switch (type) {
    CollectionLocationType.shop => Icons.storefront_outlined,
    CollectionLocationType.home => Icons.home_outlined,
    CollectionLocationType.office => Icons.business_outlined,
    CollectionLocationType.market => Icons.storefront_outlined,
    CollectionLocationType.other => Icons.place_outlined,
  };
}

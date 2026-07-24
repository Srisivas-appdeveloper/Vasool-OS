import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/tokens/app_tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.action,
    this.subtitle,
    super.key,
  });

  final Widget? action;
  final String? subtitle;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxs),
              Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
      ?action,
    ],
  );
}

class AppStatCard extends StatelessWidget {
  const AppStatCard({
    required this.label,
    required this.value,
    this.icon,
    this.semanticLabel,
    this.trend,
    super.key,
  });

  final IconData? icon;
  final String label;
  final String? semanticLabel;
  final String? trend;
  final String value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel ?? '$label: $value',
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) Icon(icon),
          if (icon != null) const SizedBox(height: AppSpacing.sm),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          if (trend != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(trend!, style: Theme.of(context).textTheme.labelMedium),
          ],
        ],
      ),
    ),
  );
}

class AppCustomerCard extends StatelessWidget {
  const AppCustomerCard({
    required this.name,
    required this.subtitle,
    this.onTap,
    this.status,
    this.trailing,
    super.key,
  });

  final String name;
  final VoidCallback? onTap;
  final String? status;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text(name.characters.firstOrNull ?? '?')),
      title: Text(name),
      subtitle: Text(status == null ? subtitle : '$subtitle\n$status'),
      trailing: trailing,
      isThreeLine: status != null,
    ),
  );
}

class AppCollectionCard extends StatelessWidget {
  const AppCollectionCard({
    required this.title,
    required this.amount,
    required this.status,
    this.onTap,
    this.subtitle,
    super.key,
  });

  final String amount;
  final VoidCallback? onTap;
  final String status;
  final String? subtitle;
  final String title;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle ?? status),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(amount, style: Theme.of(context).textTheme.titleMedium),
          if (subtitle != null) Text(status),
        ],
      ),
    ),
  );
}

class AppReportCard extends StatelessWidget {
  const AppReportCard({
    required this.title,
    required this.description,
    this.icon = Icons.analytics_outlined,
    this.onTap,
    super.key,
  });

  final String description;
  final IconData icon;
  final VoidCallback? onTap;
  final String title;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(description),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';
import 'package:vasool_os/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class NotificationCenterPage extends ConsumerStatefulWidget {
  const NotificationCenterPage({super.key});

  @override
  ConsumerState<NotificationCenterPage> createState() =>
      _NotificationCenterPageState();
}

class _NotificationCenterPageState
    extends ConsumerState<NotificationCenterPage> {
  final TextEditingController _searchController = TextEditingController();
  NotificationCategory? _selectedCategory;
  String _searchQuery = '';
  List<AppNotification> _notifications = <AppNotification>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadNotifications());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    final repo = ref.read(notificationRepositoryProvider);
    final items = await repo.getNotifications(
      category: _selectedCategory,
      search: _searchQuery,
    );
    if (mounted) {
      setState(() {
        _notifications = items;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final unreadAsync = ref.watch(unreadNotificationCountProvider);
    final int unreadCount = unreadAsync.asData?.value ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Text(l10n.notifications),
            if (unreadCount > 0) ...<Widget>[
              const SizedBox(width: 8),
              Badge(
                label: Text('$unreadCount'),
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ],
          ],
        ),
        actions: <Widget>[
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: l10n.clearAll,
              onPressed: () async {
                await ref.read(notificationRepositoryProvider).markAllAsRead();
                ref.read(appInvalidatorProvider).invalidateNotifications();
                await _loadNotifications();
              },
            ),
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: l10n.clearAll,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.clearAllNotifications),
                    content: Text(
                        l10n.clearAllNotifications),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.error),
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(l10n.clearAll),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(notificationRepositoryProvider).clearAll();
                  await _loadNotifications();
                }
              },
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          unawaited(_loadNotifications());
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
                unawaited(_loadNotifications());
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: <Widget>[
                FilterChip(
                  label: Text(l10n.all),
                  selected: _selectedCategory == null,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = null);
                      unawaited(_loadNotifications());
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.business),
                  avatar: const Icon(Icons.business_center, size: 16),
                  selected: _selectedCategory == NotificationCategory.business,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory =
                          selected ? NotificationCategory.business : null;
                    });
                    unawaited(_loadNotifications());
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.system),
                  avatar: const Icon(Icons.system_update, size: 16),
                  selected: _selectedCategory == NotificationCategory.system,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory =
                          selected ? NotificationCategory.system : null;
                    });
                    unawaited(_loadNotifications());
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.security),
                  avatar: const Icon(Icons.security, size: 16),
                  selected: _selectedCategory == NotificationCategory.security,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory =
                          selected ? NotificationCategory.security : null;
                    });
                    unawaited(_loadNotifications());
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(Icons.notifications_off_outlined,
                                size: 64, color: theme.disabledColor),
                            const SizedBox(height: 16),
                            Text(
                              l10n.noData,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: theme.disabledColor),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _notifications.length,
                        itemBuilder: (context, index) {
                          final item = _notifications[index];
                          return Dismissible(
                            key: Key(item.id),
                            background: Container(
                              color: theme.colorScheme.error,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: Icon(
                                Icons.delete,
                                color: theme.colorScheme.onError,
                              ),
                            ),
                            onDismissed: (_) async {
                              await ref
                                  .read(notificationRepositoryProvider)
                                  .deleteNotification(item.id);
                            },
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _categoryColor(item.category)
                                    .withValues(alpha: 0.1),
                                child: Icon(
                                  _categoryIcon(item.category),
                                  color: _categoryColor(item.category),
                                ),
                              ),
                              title: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: item.isRead
                                            ? FontWeight.normal
                                            : FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.info,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Text(item.body),
                              trailing: Text(
                                '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}',
                                style: theme.textTheme.bodySmall,
                              ),
                              onTap: () async {
                                await ref
                                    .read(notificationRepositoryProvider)
                                    .markAsRead(item.id);
                                final route = ref
                                    .read(notificationHandlerProvider)
                                    .resolveDeepLinkRoute(item);
                                if (context.mounted) {
                                  context.go(route);
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(NotificationCategory category) => switch (category) {
        NotificationCategory.business => Icons.business_center,
        NotificationCategory.system => Icons.info_outline,
        NotificationCategory.security => Icons.security,
      };

  Color _categoryColor(NotificationCategory category) => switch (category) {
        NotificationCategory.business => AppColors.info,
        NotificationCategory.system => AppColors.pending,
        NotificationCategory.security => AppColors.overdue,
      };
}

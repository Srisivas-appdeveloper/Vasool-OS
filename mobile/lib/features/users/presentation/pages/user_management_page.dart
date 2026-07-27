import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/presentation/controllers/business_user_list_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class UserManagementPage extends ConsumerStatefulWidget {
  const UserManagementPage({super.key});

  @override
  ConsumerState<UserManagementPage> createState() =>
      _UserManagementPageState();
}

class _UserManagementPageState extends ConsumerState<UserManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<BusinessUserListState> usersAsync = ref.watch(
      businessUserListControllerProvider,
    );

    return Scaffold(
      appBar: VasoolAppBar(title: strings.userManagement),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.settingsUserAdd),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(strings.addUser),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: AppTextField(
                controller: _searchController,
                label: strings.searchUsers,
                prefixIcon: const Icon(Icons.search),
                onChanged: (String value) => ref
                    .read(businessUserListControllerProvider.notifier)
                    .search(value),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _RoleFilterChips(
                selected: usersAsync.value?.query.filter.roles ??
                    const <UserRole>{},
                onChanged: (Set<UserRole> roles) => ref
                    .read(businessUserListControllerProvider.notifier)
                    .applyFilter(
                      (usersAsync.value?.query.filter ??
                              const BusinessUserFilter())
                          .copyWith(roles: roles),
                    ),
                strings: strings,
              ),
            ),
            Expanded(
              child: usersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (Object error, StackTrace stackTrace) => Center(
                  child: Text(strings.unexpectedError),
                ),
                data: (BusinessUserListState state) => _UserListBody(
                  state: state,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleFilterChips extends StatelessWidget {
  const _RoleFilterChips({
    required this.selected,
    required this.onChanged,
    required this.strings,
  });

  final ValueChanged<Set<UserRole>> onChanged;
  final Set<UserRole> selected;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Wrap(
      spacing: AppSpacing.xs,
      children: UserRole.values.map((UserRole role) {
        final bool isSelected = selected.contains(role);
        return FilterChip(
          label: Text(_roleLabel(role, strings)),
          selected: isSelected,
          onSelected: (bool value) {
            final Set<UserRole> next = <UserRole>{...selected};
            if (value) {
              next.add(role);
            } else {
              next.remove(role);
            }
            onChanged(next);
          },
        );
      }).toList(growable: false),
    ),
  );
}

class _UserListBody extends ConsumerWidget {
  const _UserListBody({required this.state});

  final BusinessUserListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    if (state.items.isEmpty) {
      return Center(
        child: Text(
          state.hasSearch || state.query.filter.isActive
              ? strings.noResultsFound
              : strings.noUsersYet,
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: ref.read(businessUserListControllerProvider.notifier).refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          96,
        ),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          if (index == state.items.length) {
            return _LoadMore(loading: state.isLoadingMore);
          }
          final BusinessUser user = state.items[index];
          return _UserCard(user: user);
        },
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final BusinessUser user;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return AppCard(
      onTap: () => context.push(AppRoutes.settingsUserEdit(user.id)),
      child: Row(
        children: <Widget>[
            CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                user.fullName.isEmpty ? '?' : user.fullName[0].toUpperCase(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(user.fullName, style: theme.textTheme.titleSmall),
                  Text(
                    '@${user.username}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Chip(label: Text(_roleLabel(user.role, strings))),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  user.isActive ? strings.active : strings.inactive,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: user.isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
    );
  }
}

class _LoadMore extends ConsumerWidget {
  const _LoadMore({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: loading
          ? const CircularProgressIndicator()
          : TextButton(
              onPressed: ref
                  .read(businessUserListControllerProvider.notifier)
                  .loadMore,
              child: Text(AppLocalizations.of(context).loadMore),
            ),
    ),
  );
}

String _roleLabel(UserRole role, AppLocalizations strings) => switch (role) {
  UserRole.superAdmin => strings.roleSuperAdmin,
  UserRole.partner => strings.rolePartner,
  UserRole.manager => strings.roleManager,
  UserRole.collector => strings.roleCollector,
};

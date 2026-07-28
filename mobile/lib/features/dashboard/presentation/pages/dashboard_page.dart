import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/authentication/presentation/widgets/logout_button.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:vasool_os/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/business_kpi_cards.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/collection_analytics_chart.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/dashboard_summary_cards.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/pending_collections_section.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/quick_actions_grid.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/recent_activity_section.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/sync_status_banner.dart';
import 'package:vasool_os/features/dashboard/presentation/widgets/today_collections_section.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dashboardAsync = ref.watch(dashboardControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard),
        actions: const [LogoutButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(dashboardControllerProvider.notifier).refreshDashboard(),
        child: dashboardAsync.when(
          loading: () => _LoadingShimmer(),
          error: (e, _) => _ErrorView(
            message: l10n.unexpectedError,
            onRetry: () => ref
                .read(dashboardControllerProvider.notifier)
                .refreshDashboard(),
          ),
          data: (data) => _DashboardBody(
            data: data,
            searchTerm: _searchTerm,
            searchController: _searchController,
            onSearchChanged: (v) => setState(() => _searchTerm = v),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.data,
    required this.searchTerm,
    required this.searchController,
    required this.onSearchChanged,
  });

  final DashboardData data;
  final String searchTerm;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search bar
                TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchCustomerOrCollectionId,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchTerm.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.sm),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    isDense: true,
                  ),
                  onChanged: onSearchChanged,
                  onSubmitted: (v) {
                    if (v.trim().isNotEmpty) {
                      context.push(
                        '${AppRoutes.customerSearch}?q=${Uri.encodeComponent(v.trim())}',
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),

                // Sync status
                const SyncStatusBanner(),
                const SizedBox(height: AppSpacing.md),

                // Summary cards
                DashboardSummaryCards(
                  todayCollected: data.summary.todayCollected,
                  todayPending: data.summary.todayPending,
                  totalCustomers: data.summary.totalActiveCustomers,
                  outstandingAmount: data.summary.outstandingAmount,
                  collectionsThisMonth: data.summary.collectionsThisMonth,
                  successRate: data.summary.successRatePercentage,
                  activeLoans: data.summary.activeLoansCount,
                  completedLoans: data.summary.completedLoansCount,
                  onTapCard: (cardType) {
                    switch (cardType) {
                      case 'today':
                        context.push(AppRoutes.collections);
                      case 'pending':
                        context.push(AppRoutes.pendingCollections);
                      case 'customers':
                        context.push(AppRoutes.customers);
                      case 'outstanding':
                        context.push(AppRoutes.reportsOutstanding);
                      case 'monthly':
                        context.push(AppRoutes.reportsMonthly);
                      case 'active_loans':
                        context.push('${AppRoutes.customers}?status=active');
                      case 'completed_loans':
                        context.push('${AppRoutes.customers}?status=completed');
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Quick actions
                const QuickActionsGrid(),
                const SizedBox(height: AppSpacing.md),

                // Today's Collections
                TodayCollectionsSection(
                  collections: data.todayCollections,
                ),
                const SizedBox(height: AppSpacing.md),

                // Pending Collections
                if (data.pendingCollections.isNotEmpty) ...[
                  PendingCollectionsSection(
                    collections: data.pendingCollections,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Analytics chart
                CollectionAnalyticsChart(
                  trendPoints: data.dailyTrendPoints,
                  statusBreakdown: data.paymentStatusBreakdown,
                ),
                const SizedBox(height: AppSpacing.md),

                // Business KPIs
                BusinessKpiCards(kpis: data.kpis),
                const SizedBox(height: AppSpacing.md),

                // Recent Activity
                if (data.recentActivities.isNotEmpty) ...[
                  RecentActivitySection(activities: data.recentActivities),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Loading Shimmer ────────────────────────────────────────────────────────

class _LoadingShimmer extends StatefulWidget {
  @override
  State<_LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<_LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _shimmerBox(height: 44),
                const SizedBox(height: AppSpacing.sm),
                _shimmerBox(height: 44),
                const SizedBox(height: AppSpacing.md),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.xs,
                  crossAxisSpacing: AppSpacing.xs,
                  childAspectRatio: 1.6,
                  children: List.generate(8, (_) => _shimmerBox(height: 80)),
                ),
                const SizedBox(height: AppSpacing.md),
                _shimmerBox(height: 120),
                const SizedBox(height: AppSpacing.md),
                _shimmerBox(height: 200),
              ],
            ),
          ),
        );
      },
    );

  }

  Widget _shimmerBox({required double height}) => Container(
        height: height,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
                alpha: _animation.value,
              ),
          borderRadius: BorderRadius.circular(AppSpacing.xs),
        ),
      );
}

// ─── Error View ─────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

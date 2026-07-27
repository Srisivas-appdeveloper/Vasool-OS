import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_calendar_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_list_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionCalendarPage extends ConsumerWidget {
  const CollectionCalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime selected = ref.watch(collectionCalendarDateProvider);
    return Column(
      children: <Widget>[
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: CalendarDatePicker(
                initialDate: selected,
                firstDate: DateTime.utc(2020),
                lastDate: DateTime.utc(2100),
                onDateChanged: (DateTime date) {
                  ref
                      .read(collectionCalendarDateProvider.notifier)
                      .select(date);
                  ref.invalidate(
                    collectionListControllerProvider(
                      CollectionListKind.calendar,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Expanded(
          child: CollectionListPage(
            kind: CollectionListKind.calendar,
            title: AppLocalizations.of(context).collectionCalendar,
          ),
        ),
      ],
    );
  }
}

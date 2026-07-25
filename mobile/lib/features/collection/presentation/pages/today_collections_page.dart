import 'package:flutter/widgets.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_list_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class TodayCollectionsPage extends StatelessWidget {
  const TodayCollectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return CollectionListPage(
      kind: CollectionListKind.today,
      title: strings.todayCollections,
      showNavigationActions: true,
    );
  }
}

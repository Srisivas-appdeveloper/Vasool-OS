import 'package:flutter/widgets.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_list_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class PendingCollectionsPage extends StatelessWidget {
  const PendingCollectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return CollectionListPage(
      kind: CollectionListKind.pending,
      title: strings.pendingCollections,
    );
  }
}

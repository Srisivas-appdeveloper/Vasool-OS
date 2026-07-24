import 'package:flutter/widgets.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_list_page.dart';

class OfflineQueuePage extends StatelessWidget {
  const OfflineQueuePage({super.key});

  @override
  Widget build(BuildContext context) => const CollectionListPage(
    kind: CollectionListKind.offline,
    title: 'Offline queue',
  );
}

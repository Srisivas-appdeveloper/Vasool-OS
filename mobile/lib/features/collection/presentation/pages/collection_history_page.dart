import 'package:flutter/widgets.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_list_page.dart';

class CollectionHistoryPage extends StatelessWidget {
  const CollectionHistoryPage({super.key});

  @override
  Widget build(BuildContext context) => const CollectionListPage(
    kind: CollectionListKind.history,
    title: 'Collection history',
  );
}

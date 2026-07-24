import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';

final class EnsureScheduledCollections {
  const EnsureScheduledCollections(this._repository);

  final CollectionRepository _repository;

  Future<void> call(DateTime date) => _repository.ensureScheduledForDate(date);
}

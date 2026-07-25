import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';

void main() {
  group('ConflictResolver Strategies', () {
    late ConflictContext context;
    final now = DateTime.now().toUtc();

    setUp(() {
      context = ConflictContext(
        entityType: 'customer',
        entityId: 'cust_101',
        localPayload: const <String, Object?>{'name': 'Local Name', 'phone': '9876543210'},
        serverPayload: const <String, Object?>{'name': 'Server Name', 'phone': '9999999999'},
        localTimestamp: now.subtract(const Duration(minutes: 5)),
        serverTimestamp: now,
      );
    });

    test('ServerWinsStrategy always picks server payload', () {
      const strategy = ServerWinsStrategy();
      final result = strategy.resolve(context);
      expect(result.strategyUsed, equals(ConflictStrategy.serverWins));
      expect(result.resolvedPayload['name'], equals('Server Name'));
    });

    test('LocalWinsStrategy always picks local payload', () {
      const strategy = LocalWinsStrategy();
      final result = strategy.resolve(context);
      expect(result.strategyUsed, equals(ConflictStrategy.localWins));
      expect(result.resolvedPayload['name'], equals('Local Name'));
    });

    test('TimestampBasedStrategy picks newer timestamp', () {
      const strategy = TimestampBasedStrategy();

      // Server is newer
      final result1 = strategy.resolve(context);
      expect(result1.resolvedPayload['name'], equals('Server Name'));

      // Local is newer
      final localNewerContext = ConflictContext(
        entityType: 'customer',
        entityId: 'cust_101',
        localPayload: const <String, Object?>{'name': 'Newer Local'},
        serverPayload: const <String, Object?>{'name': 'Older Server'},
        localTimestamp: now,
        serverTimestamp: now.subtract(const Duration(minutes: 10)),
      );
      final result2 = strategy.resolve(localNewerContext);
      expect(result2.resolvedPayload['name'], equals('Newer Local'));
    });

    test('DefaultConflictResolver delegates according to entityType map', () {
      final resolver = DefaultConflictResolver(
        defaultStrategy: const ServerWinsStrategy(),
        entityResolvers: <String, ConflictResolver>{
          'customer': const LocalWinsStrategy(),
        },
      );

      final customerResult = resolver.resolve(context);
      expect(customerResult.strategyUsed, equals(ConflictStrategy.localWins));

      final collectionContext = ConflictContext(
        entityType: 'collection',
        entityId: 'col_1',
        localPayload: const <String, Object?>{'paid': 100},
        serverPayload: const <String, Object?>{'paid': 200},
        localTimestamp: now,
        serverTimestamp: now,
      );
      final collectionResult = resolver.resolve(collectionContext);
      expect(collectionResult.strategyUsed, equals(ConflictStrategy.serverWins));
    });
  });
}

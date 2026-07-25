// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

enum ConflictStrategy {
  serverWins,
  localWins,
  timestampBased,
  manualMerge,
}

class ConflictContext extends Equatable {
  const ConflictContext({
    required this.entityType,
    required this.entityId,
    required this.localPayload,
    required this.serverPayload,
    required this.localTimestamp,
    required this.serverTimestamp,
  });

  final String entityType;
  final String entityId;
  final Map<String, Object?> localPayload;
  final Map<String, Object?> serverPayload;
  final DateTime localTimestamp;
  final DateTime serverTimestamp;

  @override
  List<Object?> get props => <Object?>[
        entityType,
        entityId,
        localPayload,
        serverPayload,
        localTimestamp,
        serverTimestamp,
      ];
}

class ConflictResolutionResult extends Equatable {
  const ConflictResolutionResult({
    required this.resolvedPayload,
    required this.strategyUsed,
    required this.resolvedAt,
  });

  final Map<String, Object?> resolvedPayload;
  final ConflictStrategy strategyUsed;
  final DateTime resolvedAt;

  @override
  List<Object?> get props => <Object?>[
        resolvedPayload,
        strategyUsed,
        resolvedAt,
      ];
}

abstract interface class ConflictResolver {
  ConflictResolutionResult resolve(ConflictContext context);
}

final class ServerWinsStrategy implements ConflictResolver {
  const ServerWinsStrategy();

  @override
  ConflictResolutionResult resolve(ConflictContext context) =>
      ConflictResolutionResult(
        resolvedPayload: Map<String, Object?>.from(context.serverPayload),
        strategyUsed: ConflictStrategy.serverWins,
        resolvedAt: DateTime.now().toUtc(),
      );
}

final class LocalWinsStrategy implements ConflictResolver {
  const LocalWinsStrategy();

  @override
  ConflictResolutionResult resolve(ConflictContext context) =>
      ConflictResolutionResult(
        resolvedPayload: Map<String, Object?>.from(context.localPayload),
        strategyUsed: ConflictStrategy.localWins,
        resolvedAt: DateTime.now().toUtc(),
      );
}

final class TimestampBasedStrategy implements ConflictResolver {
  const TimestampBasedStrategy();

  @override
  ConflictResolutionResult resolve(ConflictContext context) {
    final bool serverIsNewer =
        context.serverTimestamp.isAfter(context.localTimestamp);
    final Map<String, Object?> selected = serverIsNewer
        ? context.serverPayload
        : context.localPayload;
    return ConflictResolutionResult(
      resolvedPayload: Map<String, Object?>.from(selected),
      strategyUsed: ConflictStrategy.timestampBased,
      resolvedAt: DateTime.now().toUtc(),
    );
  }
}

final class ManualMergeStrategy implements ConflictResolver {
  const ManualMergeStrategy({
    Map<String, Object?> Function(ConflictContext context)? customMerger,
  }) : _customMerger = customMerger;

  final Map<String, Object?> Function(ConflictContext context)? _customMerger;

  @override
  ConflictResolutionResult resolve(ConflictContext context) {
    final Map<String, Object?> Function(ConflictContext context)? merger = _customMerger;
    if (merger != null) {
      final Map<String, Object?> merged = merger(context);
      return ConflictResolutionResult(
        resolvedPayload: merged,
        strategyUsed: ConflictStrategy.manualMerge,
        resolvedAt: DateTime.now().toUtc(),
      );
    }
    // Default fallback merge: start with server payload and overlay non-null local fields
    final Map<String, Object?> merged = Map<String, Object?>.from(context.serverPayload);
    context.localPayload.forEach((key, value) {
      if (value != null) {
        merged[key] = value;
      }
    });
    return ConflictResolutionResult(
      resolvedPayload: merged,
      strategyUsed: ConflictStrategy.manualMerge,
      resolvedAt: DateTime.now().toUtc(),
    );
  }
}

final class DefaultConflictResolver implements ConflictResolver {
  const DefaultConflictResolver({
    this.defaultStrategy = const TimestampBasedStrategy(),
    Map<String, ConflictResolver>? entityResolvers,
  }) : _entityResolvers = entityResolvers ?? const <String, ConflictResolver>{};

  final ConflictResolver defaultStrategy;
  final Map<String, ConflictResolver> _entityResolvers;

  @override
  ConflictResolutionResult resolve(ConflictContext context) {
    final ConflictResolver resolver =
        _entityResolvers[context.entityType] ?? defaultStrategy;
    return resolver.resolve(context);
  }
}

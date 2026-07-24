import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/app.dart';
import 'package:vasool_os/bootstrap.dart';
import 'package:vasool_os/core/providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppDependencies dependencies = await AppBootstrap.initialize();

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(dependencies.config),
        appLoggerProvider.overrideWithValue(dependencies.logger),
        apiClientProvider.overrideWithValue(dependencies.apiClient),
        tokenRefreshHandlerProvider.overrideWithValue(
          dependencies.tokenRefreshHandler,
        ),
        sessionInvalidationHandlerProvider.overrideWithValue(
          dependencies.sessionInvalidationHandler,
        ),
        appPreferencesProvider.overrideWithValue(dependencies.preferences),
        localDatabaseProvider.overrideWithValue(dependencies.localDatabase),
        pendingChangesQueueProvider.overrideWithValue(
          dependencies.pendingChangesQueue,
        ),
        secureStorageProvider.overrideWithValue(dependencies.secureStorage),
        sessionManagerProvider.overrideWithValue(dependencies.sessionManager),
      ],
      child: const VasoolApp(),
    ),
  );
}

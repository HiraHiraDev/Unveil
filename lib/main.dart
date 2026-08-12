import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/database.dart';
import 'providers/repositories.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = UnveilDatabase();

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const UnveilApp(),
    ),
  );
}

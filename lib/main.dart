import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/utils/platform_utils.dart';

import 'core/models/user_model.dart';
import 'core/models/mission_model.dart';
import 'core/models/achievement_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive with path_provider
  final appDocumentDir = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(appDocumentDir.path);
  
  // Register Hive adapters here
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(MissionModelAdapter());
  Hive.registerAdapter(AchievementModelAdapter());

  PlatformUtils.configureSystemUI();

  runApp(
    const ProviderScope(
      child: AwakeningApp(),
    ),
  );
}

class AwakeningApp extends ConsumerWidget {
  const AwakeningApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Awakening',
      
      // Force dark mode only
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

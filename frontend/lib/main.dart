import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'router.dart';
import 'state/providers.dart';
import 'theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-load persisted session so providers are ready before first frame.
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getString('flashboard_user_id');
  final userName = prefs.getString('flashboard_user_name') ?? '';

  runApp(ProviderScope(
    overrides: [
      userNameProvider.overrideWith((ref) => userName),
      if (userId != null) userIdProvider.overrideWith((ref) => userId),
    ],
    child: const FlashBoardApp(),
  ));
}

class FlashBoardApp extends StatelessWidget {
  const FlashBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FlashBoard',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: appRouter,
    );
  }
}

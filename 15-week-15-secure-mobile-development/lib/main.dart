import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/presentation/pages/home_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/chat_screen.dart';
import 'messaging/push_service.dart';
import 'monitoring.dart';
import 'pages/announcement_page.dart';
import 'pages/debug_page.dart';
import 'routes.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Catatan: jalankan `flutterfire configure` secara manual lalu teruskan
  // `options: DefaultFirebaseOptions.currentPlatform` untuk proyek Firebase aktif.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AppMonitoring.initializeErrorHandlers();

  final container = ProviderContainer();
  await container.read(authStateProvider.future).catchError((_) => false);

  final router = buildRouter(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: MyApp(router: router),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    // 1. Setup handler (background, local notif, permission, foreground, terminated)
    final initialRoute = await initializeMessageHandlers(
      onRoute: (route) => router.go(route),
    );

    await initFcmToken(
      onToken: (token) async {
        if (kDebugMode) {
          debugPrint('[FCM] Token: ${maskToken(token)}');
        }
      },
    );

    if (initialRoute != null) router.go(initialRoute);
  });
}

GoRouter buildRouter(ProviderContainer container) {
  final refresh = ValueNotifier<int>(0);
  container.listen<AsyncValue<bool>>(
    authStateProvider,
    (_, _) => refresh.value++,
  );

  return GoRouter(
    refreshListenable: refresh,
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final loggedIn = container.read(authStateProvider).value ?? false;
      final goingLogin = state.matchedLocation == AppRoutes.login;
      if (!loggedIn && !goingLogin) return AppRoutes.login;
      if (loggedIn && goingLogin) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
      GoRoute(path: AppRoutes.chat, builder: (_, _) => const ChatScreen()),
      GoRoute(path: AppRoutes.debug, builder: (_, _) => const DebugPage()),
      GoRoute(
        path: '${AppRoutes.pengumuman}/:id',
        builder: (_, s) => AnnouncementPage(id: s.pathParameters['id'] ?? ''),
      ),
    ],
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.router});
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Campus Notify',
      routerConfig: router,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    );
  }
}

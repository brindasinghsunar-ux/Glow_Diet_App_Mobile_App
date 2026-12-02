import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/session.dart';
import 'services/api_client.dart';
import 'services/glow_api.dart';
import 'services/token_store.dart';
import 'theme/app_theme.dart';
import 'screens/authentication/auth_flow.dart';
import 'screens/onboarding/setup_flow.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<Session>(
      create: (_) {
        final store = TokenStore();
        final client = ApiClient();
        final api = GlowApi(client);
        final session = Session(api, store);
        session.boot();
        return session;
      },
      child: MaterialApp(
        title: 'Glow Diet',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        scrollBehavior: const GlowScrollBehavior(),
        home: const AppRouter(),
      ),
    );
  }
}

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<Session>(
      builder: (context, session, child) {
        if (session.booting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading Glow Diet...'),
                ],
              ),
            ),
          );
        }
        if (session.bootError != null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(session.bootError!),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => session.boot(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        if (session.user == null) {
          return const AuthFlow();
        }
        if (!session.user!.onboardingComplete) {
          return const SetupFlow();
        }
        return const MainShell();
      },
    );
  }
}

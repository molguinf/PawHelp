import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/pawhelp_theme.dart';
import '../features/auth/auth_page.dart';
import '../features/auth/auth_repository.dart';
import '../features/home/home_page.dart';

class PawHelpApp extends StatefulWidget {
  const PawHelpApp({super.key, this.auth});

  final AuthRepository? auth;

  @override
  State<PawHelpApp> createState() => _PawHelpAppState();
}

class _PawHelpAppState extends State<PawHelpApp> {
  late final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomePage(
          onAccount: widget.auth == null ? null : () => context.push('/cuenta'),
        ),
        routes: [
          if (widget.auth case final auth?)
            GoRoute(
              path: 'cuenta',
              builder: (context, state) => AuthPage(repository: auth),
            ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PawHelp',
      debugShowCheckedModeBanner: false,
      theme: pawHelpTheme,
      routerConfig: _router,
    );
  }
}

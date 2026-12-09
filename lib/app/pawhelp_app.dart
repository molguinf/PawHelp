import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/paw_mark.dart';
import '../core/theme/pawhelp_theme.dart';
import 'pawhelp_frame.dart';
import '../features/auth/auth_page.dart';
import '../features/auth/auth_repository.dart';
import '../features/cases/case_detail.dart';
import '../features/cases/case_editor.dart';
import '../features/cases/case_feed.dart';
import '../features/cases/case_map.dart';
import '../features/cases/case_repository.dart';
import '../features/cases/help_case.dart';
import '../features/collaboration/collaboration_pages.dart';
import '../features/collaboration/collaboration_repository.dart';
import '../features/home/about_page.dart';
import '../features/home/home_page.dart';
import '../features/profile/account_page.dart';
import '../features/profile/profile_page.dart';
import '../features/profile/profile_repository.dart';
import '../features/saved/saved_cases.dart';
import '../features/saved/user_cases_page.dart';

class PawHelpApp extends StatefulWidget {
  const PawHelpApp({super.key, this.auth, this.database});
  final AuthRepository? auth;
  final FirebaseFirestore? database;

  @override
  State<PawHelpApp> createState() => _PawHelpAppState();
}

class _PawHelpAppState extends State<PawHelpApp> {
  late final _cases = CaseRepository(widget.database!);
  late final _profile = ProfileRepository(widget.database!);
  late final _collaborations = CollaborationRepository(widget.database!);
  SavedCases? _local;
  SavedCases get _saved => _local ??= SavedCases();
  bool get _connected => widget.database != null && widget.auth != null;

  Widget _guard(Widget Function(User) page) => _SessionPage(
    repository: widget.auth!,
    requireUser: true,
    page: (user) => page(user!),
  );

  late final GoRouter _router = GoRouter(
    routes: [
      ShellRoute(
        builder: (_, state, child) => _connected
            ? PawHelpFrame(
                router: _router,
                session: widget.auth!.session,
                collaborations: _collaborations,
                profiles: _profile,
                location: state.uri.path,
                signOut: widget.auth!.signOut,
                child: child,
              )
            : child,
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => HomePage(
              showHeader: !_connected,
              onAbout: _connected ? () => context.go('/sobre') : null,
              onCity: _connected
                  ? (city) => context.go(
                      Uri(
                        path: '/casos',
                        queryParameters: {'ciudad': city},
                      ).toString(),
                    )
                  : null,
              onAccount: widget.auth == null
                  ? null
                  : () => context.go('/cuenta'),
              onExplore: _connected ? () => context.go('/casos') : null,
              onMap: _connected ? () => context.go('/mapa') : null,
              onPublish: _connected ? () => context.go('/casos/nuevo') : null,
              cases: _connected ? _cases.watchCases() : null,
              onCategory: _connected
                  ? (category) => context.go(
                      Uri(
                        path: '/casos',
                        queryParameters: {'tipo': category},
                      ).toString(),
                    )
                  : null,
              onSearch: _connected
                  ? (query, city) => context.go(
                      Uri(
                        path: '/casos',
                        queryParameters: {
                          if (query.isNotEmpty) 'q': query,
                          'ciudad': ?city,
                        },
                      ).toString(),
                    )
                  : null,
            ),
            routes: [
              if (widget.auth case final auth?)
                GoRoute(
                  path: 'cuenta',
                  builder: (context, state) => AuthPage(
                    repository: auth,
                    returnAfterSignIn: state.extra == true,
                    startWithRegister:
                        state.uri.queryParameters['modo'] == 'registro',
                    signedIn: _connected
                        ? (user) => AccountPage(
                            key: ValueKey(user.uid),
                            user: user,
                            profiles: _profile,
                            cases: _cases,
                            collaborations: _collaborations,
                            signOut: auth.signOut,
                          )
                        : null,
                    accountLinks: _connected
                        ? const [
                            ('Editar perfil', '/perfil'),
                            ('Mis casos', '/mis-casos'),
                            ('Colaboraciones', '/actividad'),
                            ('Notificaciones', '/avisos'),
                          ]
                        : const [],
                  ),
                ),
              if (_connected) ...[
                GoRoute(path: 'sobre', builder: (_, _) => const AboutPage()),
                GoRoute(
                  path: 'perfil',
                  builder: (_, _) => _guard(
                    (user) => ProfilePage(
                      key: ValueKey(user.uid),
                      uid: user.uid,
                      repository: _profile,
                    ),
                  ),
                ),
                GoRoute(
                  path: 'mapa',
                  builder: (_, state) => CaseMap(
                    key: ValueKey(state.uri.queryParameters['caso']),
                    repository: _cases,
                    focusedCaseId: state.uri.queryParameters['caso'],
                  ),
                ),
                GoRoute(
                  path: 'mis-casos',
                  builder: (_, _) => _guard(
                    (user) => UserCasesPage(
                      key: ValueKey(user.uid),
                      repository: _cases,
                      uid: user.uid,
                    ),
                  ),
                  routes: [
                    GoRoute(
                      path: ':caseId',
                      builder: (_, state) => _guard(
                        (user) => CaseDetail(
                          key: ValueKey((
                            user.uid,
                            state.pathParameters['caseId'],
                          )),
                          id: state.pathParameters['caseId']!,
                          uid: user.uid,
                          repository: _cases,
                          collaborations: _collaborations,
                          manage: true,
                        ),
                      ),
                      routes: [
                        GoRoute(
                          path: 'editar',
                          builder: (_, state) => _guard(
                            (user) => _OwnerEditor(
                              key: ValueKey((
                                user.uid,
                                state.pathParameters['caseId'],
                              )),
                              user: user,
                              id: state.pathParameters['caseId']!,
                              repository: _cases,
                              saved: _saved,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                GoRoute(
                  path: 'avisos',
                  builder: (_, _) => _guard(
                    (user) => ActivityPage(
                      key: ValueKey(user.uid),
                      repository: _collaborations,
                      uid: user.uid,
                      notifications: true,
                    ),
                  ),
                ),
                GoRoute(
                  path: 'actividad',
                  builder: (_, _) => _guard(
                    (user) => ActivityPage(
                      key: ValueKey(user.uid),
                      repository: _collaborations,
                      uid: user.uid,
                    ),
                  ),
                  routes: [
                    GoRoute(
                      path: ':offerId',
                      builder: (_, state) => _guard(
                        (user) => ConversationPage(
                          key: ValueKey((
                            user.uid,
                            state.pathParameters['offerId'],
                          )),
                          repository: _collaborations,
                          uid: user.uid,
                          id: state.pathParameters['offerId']!,
                        ),
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'casos',
                  builder: (_, state) => CaseFeed(
                    key: ValueKey((
                      state.uri.queryParameters['q'],
                      state.uri.queryParameters['tipo'],
                      state.uri.queryParameters['ciudad'],
                    )),
                    repository: _cases,
                    initialQuery: state.uri.queryParameters['q'] ?? '',
                    initialCategory: state.uri.queryParameters['tipo'],
                    initialCity: state.uri.queryParameters['ciudad'],
                  ),
                  routes: [
                    GoRoute(
                      path: 'nuevo',
                      builder: (_, _) => _guard(
                        (user) => CaseEditor(
                          key: ValueKey(user.uid),
                          repository: _cases,
                          user: user,
                          saved: _saved,
                        ),
                      ),
                    ),
                    GoRoute(
                      path: ':caseId',
                      builder: (_, state) => _SessionPage(
                        repository: widget.auth!,
                        page: (user) => CaseDetail(
                          key: ValueKey((
                            user?.uid,
                            state.pathParameters['caseId'],
                          )),
                          id: state.pathParameters['caseId']!,
                          uid: user?.uid,
                          repository: _cases,
                          collaborations: _collaborations,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _local?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'PawHelp',
    debugShowCheckedModeBanner: false,
    theme: pawHelpTheme,
    routerConfig: _router,
  );
}

class _SessionPage extends StatefulWidget {
  const _SessionPage({
    required this.repository,
    required this.page,
    this.requireUser = false,
  });
  final AuthRepository repository;
  final Widget Function(User?) page;
  final bool requireUser;

  @override
  State<_SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<_SessionPage> {
  late final _stream = widget.repository.session;

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Scaffold(
          body: Center(child: Text('No pudimos comprobar tu sesión.')),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (widget.requireUser && user == null) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PawMark(size: 60),
                    const SizedBox(height: 18),
                    Text(
                      'Ingresa para continuar',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Necesitas una cuenta para publicar casos, ver tus mensajes y recibir avisos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => context.push('/cuenta', extra: true),
                        child: const Text('Iniciar sesión'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () =>
                            context.push('/cuenta?modo=registro', extra: true),
                        child: const Text('Crear cuenta'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
      return widget.page(user);
    },
  );
}

class _OwnerEditor extends StatefulWidget {
  const _OwnerEditor({
    super.key,
    required this.user,
    required this.id,
    required this.repository,
    required this.saved,
  });
  final User user;
  final String id;
  final CaseRepository repository;
  final SavedCases saved;

  @override
  State<_OwnerEditor> createState() => _OwnerEditorState();
}

class _OwnerEditorState extends State<_OwnerEditor> {
  late final _case = widget.repository.watchCase(widget.id);

  @override
  Widget build(BuildContext context) => StreamBuilder<HelpCase?>(
    stream: _case,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final item = snapshot.data;
      if (item == null || item.ownerId != widget.user.uid) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(
            child: Text('No tienes acceso a esta publicación.'),
          ),
        );
      }
      return CaseEditor(
        repository: widget.repository,
        user: widget.user,
        saved: widget.saved,
        original: item,
      );
    },
  );
}

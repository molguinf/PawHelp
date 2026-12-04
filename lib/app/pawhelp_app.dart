import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/pawhelp_theme.dart';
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
import '../features/home/home_page.dart';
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

  late final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomePage(
          onAccount: widget.auth == null ? null : () => context.push('/cuenta'),
          onExplore: _connected ? () => context.push('/casos') : null,
          onMap: _connected ? () => context.push('/mapa') : null,
        ),
        routes: [
          if (widget.auth case final auth?)
            GoRoute(
              path: 'cuenta',
              builder: (context, state) => AuthPage(
                repository: auth,
                accountLinks: _connected
                    ? const [
                        ('Editar perfil', '/perfil'),
                        ('Mis publicaciones', '/mis-casos'),
                        ('Colaboraciones', '/actividad'),
                        ('Notificaciones', '/avisos'),
                        ('Favoritos', '/favoritos'),
                      ]
                    : const [],
              ),
            ),
          if (_connected) ...[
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
              builder: (_, _) => CaseMap(repository: _cases),
            ),
            GoRoute(
              path: 'favoritos',
              builder: (_, _) => _guard(
                (user) => UserCasesPage(
                  key: ValueKey(user.uid),
                  repository: _cases,
                  saved: _saved,
                  uid: user.uid,
                  favorites: true,
                ),
              ),
            ),
            GoRoute(
              path: 'mis-casos',
              builder: (_, _) => _guard(
                (user) => UserCasesPage(
                  key: ValueKey(user.uid),
                  repository: _cases,
                  saved: _saved,
                  uid: user.uid,
                ),
              ),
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
              builder: (_, _) => CaseFeed(repository: _cases),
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
                      saved: _saved,
                      collaborations: _collaborations,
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
          ],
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
          appBar: AppBar(title: const Text('Inicia sesión')),
          body: Center(
            child: FilledButton(
              onPressed: () => context.push('/cuenta'),
              child: const Text('Ir a Mi cuenta'),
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

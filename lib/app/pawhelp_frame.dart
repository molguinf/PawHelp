import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/paw_mark.dart';
import '../core/theme/pawhelp_theme.dart';
import '../features/collaboration/collaboration_repository.dart';
import '../features/profile/profile_repository.dart';

/// Ancho a partir del cual se usa la navegación de escritorio.
const desktopBreakpoint = 880.0;

class PawHelpFrame extends StatefulWidget {
  const PawHelpFrame({
    super.key,
    required this.router,
    required this.session,
    required this.collaborations,
    required this.profiles,
    required this.location,
    required this.signOut,
    required this.child,
  });

  final GoRouter router;
  final Future<void> Function() signOut;
  final Stream<User?> session;
  final CollaborationRepository collaborations;
  final ProfileRepository profiles;
  final String location;
  final Widget child;

  @override
  State<PawHelpFrame> createState() => _PawHelpFrameState();
}

enum _Tab { home, cases, publish, messages, account }

class _PawHelpFrameState extends State<PawHelpFrame> {
  late final _session = widget.session;

  _Tab? get _tab {
    final path = widget.location;
    if (path == '/') return _Tab.home;
    if (path == '/casos/nuevo') return _Tab.publish;
    if (path.startsWith('/casos') || path.startsWith('/mapa')) {
      return _Tab.cases;
    }
    if (path.startsWith('/actividad')) return _Tab.messages;
    if (path.startsWith('/cuenta') ||
        path.startsWith('/perfil') ||
        path.startsWith('/mis-casos') ||
        path.startsWith('/avisos')) {
      return _Tab.account;
    }
    return null;
  }

  /// Pantallas de tarea (chat, formularios) ocultan la barra inferior.
  bool get _focused {
    final path = widget.location;
    return RegExp(r'^/actividad/.+').hasMatch(path) ||
        path == '/casos/nuevo' ||
        path.endsWith('/editar');
  }

  void _go(String path) => widget.router.go(path);

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= desktopBreakpoint;
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return StreamBuilder<User?>(
      stream: _session,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final header = desktop
            ? _DesktopHeader(
                user: user,
                tab: _tab,
                go: _go,
                collaborations: widget.collaborations,
                profiles: widget.profiles,
                signOut: widget.signOut,
              )
            : _MobileHeader(
                user: user,
                go: _go,
                collaborations: widget.collaborations,
              );
        return Scaffold(
          backgroundColor: cream,
          body: SafeArea(
            bottom: desktop,
            child: Column(
              children: [
                header,
                const Divider(height: 1),
                Expanded(child: widget.child),
              ],
            ),
          ),
          bottomNavigationBar: desktop || typing || _focused
              ? null
              : _BottomNav(tab: _tab, go: _go),
        );
      },
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.onTap, this.compact = false});
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'PawHelp, ir al inicio',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PawMark(size: compact ? 30 : 34),
            const SizedBox(width: 8),
            Text(
              'PawHelp',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w900,
                fontSize: compact ? 21 : 23,
                letterSpacing: -.4,
                color: forest,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader({
    required this.user,
    required this.tab,
    required this.go,
    required this.collaborations,
    required this.profiles,
    required this.signOut,
  });
  final User? user;
  final _Tab? tab;
  final ValueChanged<String> go;
  final CollaborationRepository collaborations;
  final ProfileRepository profiles;
  final Future<void> Function() signOut;

  @override
  Widget build(BuildContext context) {
    final user = this.user;
    return ColoredBox(
      color: paper,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: contentWidth + 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Row(
              children: [
                _Brand(onTap: () => go('/')),
                const SizedBox(width: 28),
                _NavLink(
                  label: 'Inicio',
                  active: tab == _Tab.home,
                  onTap: () => go('/'),
                ),
                _NavLink(
                  label: 'Casos',
                  active: tab == _Tab.cases,
                  onTap: () => go('/casos'),
                ),
                _NavLink(label: 'Mapa', onTap: () => go('/mapa')),
                _NavLink(label: 'Cómo funciona', onTap: () => go('/sobre')),
                const Spacer(),
                if (user == null) ...[
                  TextButton(
                    onPressed: () => go('/cuenta'),
                    child: const Text('Iniciar sesión'),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                    onPressed: () => go('/cuenta?modo=registro'),
                    child: const Text('Crear cuenta'),
                  ),
                ] else ...[
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: terracotta,
                      foregroundColor: forestDeep,
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () => go('/casos/nuevo'),
                    icon: const Icon(Icons.add, size: 19),
                    label: const Text('Publicar caso'),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: 'Mensajes',
                    onPressed: () => go('/actividad'),
                    icon: Icon(
                      tab == _Tab.messages
                          ? Icons.chat_bubble
                          : Icons.chat_bubble_outline,
                      size: 22,
                    ),
                  ),
                  InboxButton(
                    key: ValueKey(user.uid),
                    repository: collaborations,
                    uid: user.uid,
                    open: () => go('/avisos'),
                  ),
                  const SizedBox(width: 4),
                  _AccountMenu(
                    user: user,
                    profiles: profiles,
                    go: go,
                    signOut: signOut,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap, this.active = false});
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: TextButton(
      style: TextButton.styleFrom(
        foregroundColor: active ? forest : muted,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      onPressed: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2.5,
            width: active ? 22 : 0,
            decoration: BoxDecoration(
              color: terracotta,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AccountMenu extends StatefulWidget {
  const _AccountMenu({
    required this.user,
    required this.profiles,
    required this.go,
    required this.signOut,
  });
  final User user;
  final Future<void> Function() signOut;
  final ProfileRepository profiles;
  final ValueChanged<String> go;

  @override
  State<_AccountMenu> createState() => _AccountMenuState();
}

class _AccountMenuState extends State<_AccountMenu> {
  late final _profile = widget.profiles.watch(widget.user.uid);

  @override
  Widget build(BuildContext context) => StreamBuilder<Profile>(
    stream: _profile,
    builder: (context, snapshot) {
      final email = widget.user.email ?? '';
      final name = snapshot.data?.name ?? '';
      final shown = name.isEmpty ? email : name;
      return PopupMenuButton<String>(
        tooltip: 'Mi cuenta',
        offset: const Offset(0, 52),
        onSelected: (path) async {
          if (path == 'salir') {
            await widget.signOut();
            widget.go('/');
          } else {
            widget.go(path);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shown,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: forest,
                  ),
                ),
                if (name.isNotEmpty)
                  Text(email, style: const TextStyle(fontSize: 12, color: muted)),
              ],
            ),
          ),
          const PopupMenuDivider(),
          _item('/cuenta', Icons.person_outline, 'Mi cuenta'),
          _item('/mis-casos', Icons.folder_open_outlined, 'Mis casos'),
          _item('/actividad', Icons.handshake_outlined, 'Colaboraciones'),
          _item('/avisos', Icons.notifications_none, 'Notificaciones'),
          _item('/perfil', Icons.settings_outlined, 'Editar perfil'),
          const PopupMenuDivider(),
          _item('salir', Icons.logout, 'Cerrar sesión'),
        ],
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: UserAvatar(label: shown, radius: 18),
        ),
      );
    },
  );

  PopupMenuItem<String> _item(String value, IconData icon, String label) =>
      PopupMenuItem(
        value: value,
        child: Row(
          children: [
            Icon(icon, size: 20, color: muted),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      );
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader({
    required this.user,
    required this.go,
    required this.collaborations,
  });
  final User? user;
  final ValueChanged<String> go;
  final CollaborationRepository collaborations;

  @override
  Widget build(BuildContext context) {
    final user = this.user;
    return ColoredBox(
      color: paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
        child: Row(
          children: [
            _Brand(compact: true, onTap: () => go('/')),
            const Spacer(),
            IconButton(
              tooltip: 'Mapa',
              onPressed: () => go('/mapa'),
              icon: const Icon(Icons.map_outlined),
            ),
            if (user == null)
              TextButton(
                onPressed: () => go('/cuenta'),
                child: const Text('Ingresar'),
              )
            else
              InboxButton(
                key: ValueKey(user.uid),
                repository: collaborations,
                uid: user.uid,
                open: () => go('/avisos'),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.tab, required this.go});
  final _Tab? tab;
  final ValueChanged<String> go;

  static const _paths = ['/', '/casos', '/casos/nuevo', '/actividad', '/cuenta'];

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: pawLine)),
    ),
    child: NavigationBar(
      selectedIndex: tab?.index ?? 0,
      // Sin pestaña activa (p. ej. Cómo funciona) no se resalta ninguna.
      indicatorColor: tab == null ? Colors.transparent : sage,
      onDestinationSelected: (index) => go(_paths[index]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.search),
          selectedIcon: Icon(Icons.manage_search),
          label: 'Casos',
        ),
        NavigationDestination(
          icon: _PublishIcon(),
          label: 'Publicar',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: 'Mensajes',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Cuenta',
        ),
      ],
    ),
  );
}

class _PublishIcon extends StatelessWidget {
  const _PublishIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 30,
    decoration: BoxDecoration(
      color: terracotta,
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Icon(Icons.add, color: forestDeep, size: 22),
  );
}

/// Avatar circular con iniciales.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.label, this.radius = 20});
  final String label;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: deepGreen,
    foregroundColor: Colors.white,
    child: Text(
      initialsOf(label),
      style: TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
        fontSize: radius * .8,
      ),
    ),
  );
}

class InboxButton extends StatefulWidget {
  const InboxButton({
    super.key,
    required this.repository,
    required this.uid,
    required this.open,
  });
  final CollaborationRepository repository;
  final String uid;
  final VoidCallback open;

  @override
  State<InboxButton> createState() => _InboxButtonState();
}

class _InboxButtonState extends State<InboxButton> {
  late final _events = widget.repository.inbox(widget.uid);

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _events,
    builder: (context, snapshot) {
      final unread =
          snapshot.data?.docs
              .where((event) => event.data()['readAt'] == null)
              .length ??
          0;
      return IconButton(
        tooltip: unread == 0
            ? 'Notificaciones'
            : 'Notificaciones: $unread sin leer',
        onPressed: widget.open,
        icon: Badge(
          isLabelVisible: unread > 0,
          label: Text(unread > 99 ? '99+' : '$unread'),
          child: const Icon(Icons.notifications_none_rounded, size: 25),
        ),
      );
    },
  );
}

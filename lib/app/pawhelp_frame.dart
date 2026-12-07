import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/paw_mark.dart';
import '../core/theme/pawhelp_theme.dart';
import '../features/collaboration/collaboration_repository.dart';

class PawHelpFrame extends StatefulWidget {
  const PawHelpFrame({
    super.key,
    required this.router,
    required this.session,
    required this.collaborations,
    required this.child,
  });

  final GoRouter router;
  final Stream<User?> session;
  final CollaborationRepository collaborations;
  final Widget child;

  @override
  State<PawHelpFrame> createState() => _PawHelpFrameState();
}

class _PawHelpFrameState extends State<PawHelpFrame> {
  late final _session = widget.session;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 680;
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Material(
      color: paper,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 30,
                vertical: 6,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => widget.router.go('/'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PawMark(size: 30),
                            if (!compact) ...[
                              const SizedBox(width: 6),
                              Text(
                                'PawHelp',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    TextButton(
                      onPressed: () => widget.router.go('/casos'),
                      child: const Text('Casos'),
                    ),
                    TextButton(
                      onPressed: () => widget.router.go('/mapa'),
                      child: const Text('Mapa'),
                    ),
                  ],
                  StreamBuilder<User?>(
                    stream: _session,
                    builder: (context, snapshot) {
                      final user = snapshot.data;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (compact)
                            IconButton(
                              tooltip: 'Casos',
                              icon: const Icon(Icons.search),
                              onPressed: () => widget.router.go('/casos'),
                            ),
                          if (compact)
                            IconButton(
                              tooltip: 'Colaboraciones',
                              icon: const Icon(Icons.chat_bubble_outline),
                              onPressed: () => widget.router.go('/actividad'),
                            )
                          else
                            TextButton.icon(
                              onPressed: () => widget.router.go('/actividad'),
                              icon: const Icon(
                                Icons.chat_bubble_outline,
                                size: 18,
                              ),
                              label: const Text('Colaboraciones'),
                            ),
                          if (user == null)
                            IconButton(
                              tooltip: 'Notificaciones',
                              icon: const Icon(Icons.notifications_outlined),
                              onPressed: () => widget.router.go('/avisos'),
                            )
                          else
                            _InboxButton(
                              key: ValueKey(user.uid),
                              repository: widget.collaborations,
                              uid: user.uid,
                              open: () => widget.router.go('/avisos'),
                            ),
                          IconButton(
                            tooltip: 'Mi cuenta',
                            icon: const Icon(Icons.person_outline),
                            onPressed: () => widget.router.go('/cuenta'),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: pawLine),
            Expanded(child: widget.child),
            if (!typing) ...[
              const Divider(height: 1, color: pawLine),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 30,
                  vertical: 2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        compact
                            ? 'PawHelp · Bolivia'
                            : 'PawHelp · Ayuda animal en Bolivia',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => widget.router.go('/casos'),
                      child: const Text('Explorar casos'),
                    ),
                    TextButton(
                      onPressed: () => widget.router.go('/mapa'),
                      child: const Text('Mapa'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InboxButton extends StatefulWidget {
  const _InboxButton({
    super.key,
    required this.repository,
    required this.uid,
    required this.open,
  });
  final CollaborationRepository repository;
  final String uid;
  final VoidCallback open;

  @override
  State<_InboxButton> createState() => _InboxButtonState();
}

class _InboxButtonState extends State<_InboxButton> {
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
          child: const Icon(Icons.notifications_outlined),
        ),
      );
    },
  );
}

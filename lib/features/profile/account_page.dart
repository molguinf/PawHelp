import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pawhelp_frame.dart';
import '../../core/theme/pawhelp_theme.dart';
import '../cases/case_repository.dart';
import '../collaboration/collaboration_repository.dart';
import 'profile_repository.dart';

/// Centro de la cuenta: resumen del perfil, accesos y cierre de sesión.
class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.user,
    required this.profiles,
    required this.cases,
    required this.collaborations,
    required this.signOut,
  });
  final User user;
  final ProfileRepository profiles;
  final CaseRepository cases;
  final CollaborationRepository collaborations;
  final Future<void> Function() signOut;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late final _profile = widget.profiles.watch(widget.user.uid);
  late final _owned = widget.cases.watchOwnedCases(widget.user.uid);
  late final _offers = widget.collaborations.forUser(widget.user.uid);
  late final _inbox = widget.collaborations.inbox(widget.user.uid);
  bool _leaving = false;

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Podrás volver a ingresar con tu correo y contraseña cuando quieras.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _leaving = true);
    try {
      await widget.signOut();
    } finally {
      if (mounted) setState(() => _leaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          wide ? 32 : 16,
          wide ? 36 : 18,
          wide ? 32 : 16,
          40,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, wide),
                  const SizedBox(height: 16),
                  _summary(),
                  const SizedBox(height: 24),
                  const _GroupTitle('Mi actividad'),
                  _Menu(
                    items: [
                      (
                        Icons.folder_open_outlined,
                        'Mis casos',
                        'Publicaciones que creaste y su estado',
                        '/mis-casos',
                      ),
                      (
                        Icons.handshake_outlined,
                        'Colaboraciones',
                        'Ayudas que ofreciste o recibiste, con su chat',
                        '/actividad',
                      ),
                      (
                        Icons.notifications_none,
                        'Notificaciones',
                        'Ofrecimientos, respuestas y mensajes nuevos',
                        '/avisos',
                      ),
                      (
                        Icons.add_circle_outline,
                        'Publicar un caso',
                        'Cuenta qué necesita un animal cerca de ti',
                        '/casos/nuevo',
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _GroupTitle('Cuenta'),
                  _Menu(
                    items: [
                      (
                        Icons.badge_outlined,
                        'Datos personales',
                        'Nombre visible, ciudad y teléfono privado',
                        '/perfil',
                      ),
                      (
                        Icons.shield_outlined,
                        'Seguridad y confianza',
                        'Consejos para coordinar ayuda de forma segura',
                        '/sobre',
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: terracottaDark,
                      side: const BorderSide(color: Color(0xFFE8CDBA)),
                    ),
                    onPressed: _leaving ? null : _signOut,
                    icon: const Icon(Icons.logout, size: 19),
                    label: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, bool wide) => StreamBuilder<Profile>(
    stream: _profile,
    builder: (context, snapshot) {
      final profile = snapshot.data;
      final email = widget.user.email ?? '';
      final name = profile?.name ?? '';
      final incomplete = profile != null && (name.isEmpty || profile.city.isEmpty);
      final avatar = UserAvatar(
        label: name.isEmpty ? email : name,
        radius: wide ? 38 : 32,
      );
      final info = Column(
        crossAxisAlignment: wide
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Text(
            name.isEmpty ? 'Tu cuenta' : name,
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 3),
          Text(email, style: const TextStyle(color: muted)),
          if (profile != null && profile.city.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: deepGreen),
                const SizedBox(width: 3),
                Text(
                  profile.city,
                  style: const TextStyle(
                    color: deepGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
      final edit = OutlinedButton.icon(
        onPressed: () => context.push('/perfil'),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Editar perfil'),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(wide ? 26 : 20),
              child: wide
                  ? Row(
                      children: [
                        avatar,
                        const SizedBox(width: 20),
                        Expanded(child: info),
                        edit,
                      ],
                    )
                  : Column(
                      children: [
                        avatar,
                        const SizedBox(height: 12),
                        info,
                        const SizedBox(height: 14),
                        edit,
                      ],
                    ),
            ),
          ),
          if (incomplete) ...[
            const SizedBox(height: 12),
            Material(
              color: peach,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => context.push('/perfil'),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: terracottaDark),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Completa tu nombre y ciudad para que la comunidad sepa con quién coordina.',
                        ),
                      ),
                      Icon(Icons.chevron_right, color: terracottaDark),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );

  Widget _summary() {
    Widget stat(Stream<int> count, String label, IconData icon, String path) =>
        Expanded(
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push(path),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                child: Column(
                  children: [
                    Icon(icon, color: deepGreen),
                    const SizedBox(height: 6),
                    StreamBuilder<int>(
                      stream: count,
                      builder: (context, snapshot) => Text(
                        snapshot.hasData ? '${snapshot.data}' : '–',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w900,
                          fontSize: 24,
                          color: forest,
                        ),
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Row(
      children: [
        stat(
          _owned.map((items) => items.length),
          'Casos publicados',
          Icons.folder_open_outlined,
          '/mis-casos',
        ),
        const SizedBox(width: 10),
        stat(
          _offers.map((snapshot) => snapshot.docs.length),
          'Colaboraciones',
          Icons.handshake_outlined,
          '/actividad',
        ),
        const SizedBox(width: 10),
        stat(
          _inbox.map(
            (snapshot) => snapshot.docs
                .where((doc) => doc.data()['readAt'] == null)
                .length,
          ),
          'Avisos sin leer',
          Icons.notifications_none,
          '/avisos',
        ),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: muted,
        fontWeight: FontWeight.w700,
        fontSize: 12,
        letterSpacing: 1.1,
      ),
    ),
  );
}

class _Menu extends StatelessWidget {
  const _Menu({required this.items});
  final List<(IconData, String, String, String)> items;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (index, (icon, title, subtitle, path)) in items.indexed) ...[
          if (index > 0) const Divider(indent: 68),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: sage,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: deepGreen, size: 21),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(subtitle, style: const TextStyle(color: muted)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(path),
          ),
        ],
      ],
    ),
  );
}

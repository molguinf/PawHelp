import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pawhelp_theme.dart';
import 'collaboration_repository.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

/// Texto, detalle, icono y colores de cada tipo de aviso.
({String title, String body, IconData icon, Color tint, Color color}) _kind(
  Object? kind,
) => switch (kind) {
  'message' => (
    title: 'Nuevo mensaje',
    body: 'Te escribieron en una coordinación.',
    icon: Icons.chat_bubble_outline,
    tint: sage,
    color: deepGreen,
  ),
  'interested' => (
    title: 'Alguien quiere ayudar',
    body: 'Una persona abrió un chat sobre tu caso.',
    icon: Icons.waving_hand_outlined,
    tint: peach,
    color: terracottaDark,
  ),
  'offered' => (
    title: 'Nuevo ofrecimiento de ayuda',
    body: 'Revisa la propuesta y decide si la aceptas.',
    icon: Icons.volunteer_activism_outlined,
    tint: peach,
    color: terracottaDark,
  ),
  'accepted' => (
    title: 'Aceptaron tu ofrecimiento',
    body: 'Coordina los detalles por el chat.',
    icon: Icons.check_circle_outline,
    tint: sage,
    color: deepGreen,
  ),
  'rejected' => (
    title: 'Ofrecimiento no aceptado',
    body: 'Gracias por ofrecerte. Hay más casos que necesitan ayuda.',
    icon: Icons.do_not_disturb_on_outlined,
    tint: const Color(0xFFECEDE8),
    color: muted,
  ),
  'confirmed' => (
    title: 'Ayuda confirmada',
    body: 'La persona responsable confirmó que recibió tu ayuda.',
    icon: Icons.favorite_border,
    tint: sage,
    color: deepGreen,
  ),
  _ => (
    title: 'Actividad',
    body: 'Hay novedades en una coordinación.',
    icon: Icons.notifications_none,
    tint: sage,
    color: deepGreen,
  ),
};

class ActivityPage extends StatefulWidget {
  const ActivityPage({
    super.key,
    required this.repository,
    required this.uid,
    this.notifications = false,
  });
  final CollaborationRepository repository;
  final String uid;
  final bool notifications;

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

enum _Role { all, owner, helper }

class _ActivityPageState extends State<ActivityPage> {
  late final _stream = widget.notifications
      ? widget.repository.inbox(widget.uid)
      : widget.repository.forUser(widget.uid);
  _Role _role = _Role.all;

  void _markRead(String id) => unawaited(
    widget.repository.markRead(widget.uid, id).catchError((Object _) {}),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs.toList() ?? <_Doc>[];
        final unread = widget.notifications
            ? docs.where((doc) => doc.data()['readAt'] == null).toList()
            : <_Doc>[];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: _heading(context, unread),
                  ),
                ),
                if (snapshot.hasError)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text('No pudimos cargar la actividad.'),
                    ),
                  )
                else if (!snapshot.hasData)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ..._content(context, docs),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _heading(BuildContext context, List<_Doc> unread) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              widget.notifications ? 'Notificaciones' : 'Colaboraciones',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          if (unread.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                for (final doc in unread) {
                  _markRead(doc.id);
                }
              },
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('Marcar todo como leído'),
            ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        widget.notifications
            ? 'Avisos sobre tus casos y las ayudas que ofreciste.'
            : 'Tus conversaciones para coordinar ayuda.',
        style: const TextStyle(color: muted),
      ),
      if (!widget.notifications) ...[
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final (role, label) in const [
              (_Role.all, 'Todas'),
              (_Role.owner, 'Sobre mis casos'),
              (_Role.helper, 'Ayudas que ofrecí'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _role == role,
                onSelected: (_) => setState(() => _role = role),
              ),
          ],
        ),
      ],
    ],
  );

  List<Widget> _content(BuildContext context, List<_Doc> docs) {
    if (!widget.notifications) {
      docs = docs
          .where(
            (doc) => switch (_role) {
              _Role.all => true,
              _Role.owner => doc.data()['ownerId'] == widget.uid,
              _Role.helper => doc.data()['helperId'] == widget.uid,
            },
          )
          .toList()
        ..sort(
          (a, b) => (b.data()['updatedAt'] as Timestamp? ?? Timestamp(0, 0))
              .compareTo(
                a.data()['updatedAt'] as Timestamp? ?? Timestamp(0, 0),
              ),
        );
    }
    if (docs.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Empty(notifications: widget.notifications),
        ),
      ];
    }
    if (!widget.notifications) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          sliver: SliverList.separated(
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) =>
                _ConversationTile(doc: docs[index], uid: widget.uid),
          ),
        ),
      ];
    }
    final fresh = docs.where((doc) => doc.data()['readAt'] == null).toList();
    final old = docs.where((doc) => doc.data()['readAt'] != null).toList();
    Widget group(String title, List<_Doc> items) => SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                title.toUpperCase(),
                style: const TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (index, doc) in items.indexed) ...[
                    if (index > 0) const Divider(indent: 72),
                    _NotificationTile(
                      doc: doc,
                      onOpen: () {
                        if (doc.data()['readAt'] == null) _markRead(doc.id);
                        context.go('/actividad/${doc.data()['offerId']}');
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return [
      if (fresh.isNotEmpty) group('Nuevas', fresh),
      if (old.isNotEmpty) group('Anteriores', old),
      const SliverToBoxAdapter(child: SizedBox(height: 32)),
    ];
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.doc, required this.onOpen});
  final _Doc doc;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final kind = _kind(data['kind']);
    final unread = data['readAt'] == null;
    return Material(
      color: unread ? const Color(0xFFF7FAF4) : Colors.white,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: kind.tint,
                child: Icon(kind.icon, color: kind.color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kind.title,
                      style: TextStyle(
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                        color: forest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(kind.body, style: const TextStyle(color: muted)),
                    const SizedBox(height: 4),
                    Text(
                      relativeTime((data['createdAt'] as Timestamp?)?.toDate()),
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (unread)
                const Padding(
                  padding: EdgeInsets.only(top: 6, left: 8),
                  child: Icon(Icons.circle, size: 10, color: terracottaDark),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.doc, required this.uid});
  final _Doc doc;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final status = OfferStatus.values.byName(data['status'] as String);
    final owner = data['ownerId'] == uid;
    final last = data['eventKind'] == 'message'
        ? (data['eventBy'] == uid ? 'Enviaste un mensaje' : 'Nuevo mensaje')
        : status.label;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/actividad/${doc.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: owner ? peach : sage,
                child: Icon(
                  owner ? Icons.pets : Icons.volunteer_activism_outlined,
                  color: owner ? terracottaDark : deepGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      owner ? 'TU CASO' : 'OFRECISTE AYUDA',
                      style: TextStyle(
                        color: owner ? terracottaDark : deepGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data['caseTitle'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    relativeTime((data['updatedAt'] as Timestamp?)?.toDate()),
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  OfferStatusChip(status: status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OfferStatusChip extends StatelessWidget {
  const OfferStatusChip({super.key, required this.status});
  final OfferStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      OfferStatus.interested => (const Color(0xFFECEDE8), muted),
      OfferStatus.offered => (peach, terracottaDark),
      OfferStatus.accepted || OfferStatus.confirmed => (sage, deepGreen),
      OfferStatus.rejected => (const Color(0xFFECEDE8), muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status == OfferStatus.interested ? 'Consulta' : status.label,
        style: TextStyle(
          color: foreground,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.notifications});
  final bool notifications;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(color: sage, shape: BoxShape.circle),
            child: Icon(
              notifications
                  ? Icons.notifications_none_rounded
                  : Icons.forum_outlined,
              size: 34,
              color: deepGreen,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            notifications ? 'Estás al día' : 'Aún no tienes colaboraciones',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            notifications
                ? 'Aquí verás ofrecimientos, respuestas y mensajes nuevos.'
                : 'Cuando ofrezcas ayuda o alguien responda a tus casos, la conversación aparecerá aquí.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => context.go('/casos'),
            child: const Text('Explorar casos'),
          ),
        ],
      ),
    ),
  );
}

class ConversationPage extends StatefulWidget {
  const ConversationPage({
    super.key,
    required this.repository,
    required this.uid,
    required this.id,
  });
  final CollaborationRepository repository;
  final String uid, id;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  late final _offer = widget.repository.offer(widget.id);
  late final _conversation = _offer.snapshots();
  late final _messages = _offer
      .collection('messages')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots();
  final _message = TextEditingController();
  bool _busy = false;

  Future<void> _submit(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos guardar el cambio.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _send(DocumentSnapshot<Map<String, dynamic>> doc) {
    final text = _message.text.trim();
    if (text.isEmpty) return;
    _submit(() async {
      await widget.repository.send(doc, widget.uid, text);
      if (mounted) _message.clear();
    });
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: paper,
      leading: IconButton(
        tooltip: 'Volver',
        icon: const Icon(Icons.arrow_back),
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/actividad'),
      ),
      title: const Text('Coordinación'),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
    ),
    body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _conversation,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('No puedes abrir esta conversación.'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final doc = snapshot.data!;
        final data = doc.data();
        if (data == null) {
          return const Center(child: Text('Conversación no disponible.'));
        }
        final status = OfferStatus.values.byName(data['status'] as String);
        final owner = data['ownerId'] == widget.uid;
        final guide = switch (status) {
          OfferStatus.interested =>
            owner
                ? 'Alguien quiere saber más sobre tu caso. Responde sus dudas por aquí.'
                : 'Pregunta lo que necesites. Cuando estés listo, ofrece tu ayuda.',
          OfferStatus.offered =>
            owner
                ? 'Revisa el ofrecimiento y decide si puedes aceptarlo.'
                : 'Tu ofrecimiento fue enviado. Espera la respuesta o escribe para dar más detalles.',
          OfferStatus.accepted =>
            owner
                ? 'Acuerden los detalles. Confirma la ayuda cuando la hayas recibido.'
                : 'Aceptaron tu ofrecimiento. Coordina los detalles por aquí.',
          OfferStatus.rejected =>
            'El ofrecimiento no fue aceptado. Puedes consultar la conversación.',
          OfferStatus.confirmed =>
            'La persona que publicó el caso confirmó que recibió la ayuda. ¡Gracias!',
        };
        final actions = <Widget>[
          if (owner && status == OfferStatus.offered) ...[
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _submit(
                      () => widget.repository.change(
                        doc,
                        widget.uid,
                        OfferStatus.accepted,
                      ),
                    ),
              child: const Text('Aceptar ayuda'),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _submit(
                      () => widget.repository.change(
                        doc,
                        widget.uid,
                        OfferStatus.rejected,
                      ),
                    ),
              child: const Text('Rechazar'),
            ),
          ],
          if (owner && status == OfferStatus.accepted)
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _submit(
                      () => widget.repository.change(
                        doc,
                        widget.uid,
                        OfferStatus.confirmed,
                      ),
                    ),
              child: const Text('Confirmar ayuda recibida'),
            ),
          if (!owner && status == OfferStatus.interested)
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _submit(
                      () => widget.repository.change(
                        doc,
                        widget.uid,
                        OfferStatus.offered,
                      ),
                    ),
              child: const Text('Ofrecer ayuda'),
            ),
        ];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      owner ? 'TU CASO' : 'CASO',
                                      style: const TextStyle(
                                        color: terracottaDark,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: .8,
                                      ),
                                    ),
                                    Text(
                                      data['caseTitle'] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                              OfferStatusChip(status: status),
                              IconButton(
                                tooltip: 'Ver publicación',
                                icon: const Icon(Icons.open_in_new, size: 20),
                                onPressed: () =>
                                    context.push('/casos/${data['caseId']}'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            guide,
                            style: const TextStyle(color: muted, fontSize: 13.5),
                          ),
                          if (actions.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(spacing: 8, runSpacing: 8, children: actions),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _messages,
                    builder: (context, messages) {
                      if (messages.hasError) {
                        return const Center(
                          child: Text('No pudimos cargar los mensajes.'),
                        );
                      }
                      if (!messages.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = messages.data!.docs;
                      if (docs.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.forum_outlined, color: muted, size: 34),
                                SizedBox(height: 8),
                                Text(
                                  'Escribe el primer mensaje para coordinar la ayuda.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: muted),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final message = docs[index].data();
                          final mine = message['senderId'] == widget.uid;
                          return _Bubble(
                            text: message['text'] as String,
                            mine: mine,
                            time: (message['createdAt'] as Timestamp?)?.toDate(),
                          );
                        },
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
                    decoration: const BoxDecoration(
                      color: paper,
                      border: Border(top: BorderSide(color: pawLine)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _message,
                            enabled: !_busy,
                            maxLength: 500,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(doc),
                            decoration: InputDecoration(
                              hintText: 'Escribe un mensaje…',
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(26),
                                borderSide: const BorderSide(color: pawLine),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(26),
                                borderSide: const BorderSide(color: pawLine),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(26),
                                borderSide: const BorderSide(color: deepGreen),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          tooltip: 'Enviar',
                          icon: const Icon(Icons.send_rounded, size: 20),
                          onPressed: _busy ? null : () => _send(doc),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine, this.time});
  final String text;
  final bool mine;
  final DateTime? time;

  @override
  Widget build(BuildContext context) {
    final clock = time == null
        ? 'Enviando…'
        : TimeOfDay.fromDateTime(time!.toLocal()).format(context);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .75,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: mine ? deepGreen : Colors.white,
            border: mine ? null : Border.all(color: pawLine),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SelectableText(
                text,
                style: TextStyle(
                  color: mine ? Colors.white : forest,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                clock,
                style: TextStyle(
                  color: mine ? const Color(0xFFCFDDD2) : muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

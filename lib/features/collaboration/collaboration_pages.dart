import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pawhelp_theme.dart';
import 'collaboration_repository.dart';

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

class _ActivityPageState extends State<ActivityPage> {
  late final _stream = widget.notifications
      ? widget.repository.inbox(widget.uid)
      : widget.repository.forUser(widget.uid);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.notifications ? 'Notificaciones' : 'Colaboraciones'),
    ),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No pudimos cargar la actividad.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs.toList();
        if (!widget.notifications) {
          docs.sort(
            (a, b) => (b.data()['updatedAt'] as Timestamp? ?? Timestamp(0, 0))
                .compareTo(
                  a.data()['updatedAt'] as Timestamp? ?? Timestamp(0, 0),
                ),
          );
        }
        if (docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                widget.notifications
                    ? 'Aquí verás ofrecimientos, respuestas y mensajes nuevos.'
                    : 'Las ayudas que ofrezcas o recibas aparecerán aquí.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data();
                final offerId = widget.notifications
                    ? data['offerId'] as String
                    : doc.id;
                final label = switch (data['kind']) {
                  'message' => 'Nuevo mensaje',
                  'interested' => 'Alguien quiere ayudar',
                  'offered' => 'Nuevo ofrecimiento',
                  'accepted' => 'Ofrecimiento aceptado',
                  'rejected' => 'Ofrecimiento rechazado',
                  'confirmed' => 'Ayuda confirmada',
                  _ => 'Actividad',
                };
                final unread = widget.notifications && data['readAt'] == null;
                final when = data['createdAt'] as Timestamp?;
                return Card(
                  child: ListTile(
                    tileColor: unread ? sage : null,
                    trailing: unread
                        ? const Icon(Icons.circle, size: 10, color: deepGreen)
                        : const Icon(Icons.chevron_right),
                    leading: Icon(
                      widget.notifications
                          ? Icons.notifications_outlined
                          : Icons.chat_outlined,
                    ),
                    title: Text(
                      widget.notifications
                          ? label
                          : data['caseTitle'] as String,
                    ),
                    subtitle: widget.notifications
                        ? (when == null
                              ? null
                              : Text(
                                  MaterialLocalizations.of(context)
                                      .formatShortDate(when.toDate().toLocal()),
                                ))
                        : Text(
                            OfferStatus.values
                                .byName(data['status'] as String)
                                .label,
                          ),
                    onTap: () {
                      if (unread) {
                        unawaited(
                          widget.repository
                              .markRead(widget.uid, doc.id)
                              .catchError((Object _) {}),
                        );
                      }
                      context.go('/actividad/$offerId');
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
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

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Coordinación privada')),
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
            'Usa el chat para aclarar qué ayuda necesita este caso.',
          OfferStatus.offered =>
            owner
                ? 'Revisa el ofrecimiento y decide si puedes aceptarlo. Puedes hacer preguntas en el chat.'
                : 'Tu ofrecimiento ya fue enviado. Puedes escribir para explicar cómo puedes ayudar.',
          OfferStatus.accepted =>
            owner
                ? 'Acuerda los detalles en el chat. Confirma la ayuda cuando la hayas recibido.'
                : 'Aceptaron tu ofrecimiento. Coordina los detalles en el chat.',
          OfferStatus.rejected =>
            'El ofrecimiento fue rechazado. Puedes consultar la conversación.',
          OfferStatus.confirmed =>
            'La persona que publicó el caso confirmó que recibió la ayuda.',
        };
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                ListTile(
                  title: Text(data['caseTitle'] as String),
                  subtitle: Text(status.label),
                  trailing: IconButton(
                    tooltip: 'Ver publicación',
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => context.push('/casos/${data['caseId']}'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Text(guide),
                ),
                Wrap(
                  spacing: 8,
                  children: [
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
                        child: const Text('Rechazar ayuda'),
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
                  ],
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
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Escribe un mensaje para coordinar la ayuda.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(12),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final message = docs[index].data();
                          final mine = message['senderId'] == widget.uid;
                          return Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(message['text'] as String),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _message,
                            enabled: !_busy,
                            maxLength: 500,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Escribe un mensaje',
                              counterText: '',
                            ),
                          ),
                        ),
                        IconButton.filled(
                          tooltip: 'Enviar',
                          icon: const Icon(Icons.send),
                          onPressed: _busy
                              ? null
                              : () {
                                  final text = _message.text.trim();
                                  if (text.isEmpty) return;
                                  _submit(() async {
                                    await widget.repository.send(
                                      doc,
                                      widget.uid,
                                      text,
                                    );
                                    if (mounted) _message.clear();
                                  });
                                },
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

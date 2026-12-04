import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
          return const Center(child: Text('Todavía no hay actividad.'));
        }
        return ListView.builder(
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
            return ListTile(
              leading: Icon(
                widget.notifications
                    ? Icons.notifications_outlined
                    : Icons.chat_outlined,
              ),
              title: Text(
                widget.notifications ? label : data['caseTitle'] as String,
              ),
              subtitle: widget.notifications
                  ? null
                  : Text(
                      OfferStatus.values.byName(data['status'] as String).label,
                    ),
              onTap: () => context.push('/actividad/$offerId'),
            );
          },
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
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                ListTile(
                  title: Text(data['caseTitle'] as String),
                  subtitle: Text(status.label),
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
                        child: const Text('Aceptar'),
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

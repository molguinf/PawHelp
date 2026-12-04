import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../collaboration/collaboration_repository.dart';
import '../saved/saved_cases.dart';
import 'case_feed.dart';
import 'case_repository.dart';
import 'help_case.dart';

class CaseDetail extends StatefulWidget {
  const CaseDetail({
    super.key,
    required this.id,
    required this.uid,
    required this.repository,
    required this.saved,
    required this.collaborations,
  });
  final String id;
  final String? uid;
  final CaseRepository repository;
  final SavedCases saved;
  final CollaborationRepository collaborations;

  @override
  State<CaseDetail> createState() => _CaseDetailState();
}

class _CaseDetailState extends State<CaseDetail> {
  late final _item = widget.repository.watchCase(widget.id);
  late final _history = widget.repository.watchHistory(widget.id);
  bool _busy = false;
  bool? _favorite;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    if (widget.uid case final uid?) {
      try {
        final ids = await widget.saved.favorites(uid);
        if (mounted) setState(() => _favorite = ids.contains(widget.id));
      } catch (_) {
        if (mounted) _notice('No pudimos abrir los favoritos.');
      }
    }
  }

  void _notice(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _act(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        _notice(
          'No pudimos completar la acción. Revisa tu conexión e inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: const Text('El caso dejará de aparecer en PawHelp.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _act(() async {
      await widget.repository.delete(widget.id);
      if (mounted) context.go('/casos');
    });
  }

  Future<void> _report(String uid) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _ReportDialog(),
    );
    if (reason == null || !mounted) return;
    await _act(() async {
      try {
        await widget.repository.cases
            .doc(widget.id)
            .collection('reports')
            .doc(uid)
            .set({'reason': reason, 'createdAt': FieldValue.serverTimestamp()});
        if (mounted) _notice('Denuncia enviada.');
      } on FirebaseException catch (error) {
        if (error.code != 'permission-denied') rethrow;
        if (mounted) {
          _notice(
            'No pudimos registrar la denuncia. Solo se permite una por caso.',
          );
        }
      }
    });
  }

  Future<void> _help(HelpCase item, String uid, OfferStatus status) => _act(
    () async {
      await widget.collaborations.start(item, uid, status);
      if (mounted) {
        context.push('/actividad/${widget.collaborations.idFor(item.id, uid)}');
      }
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalle del caso')),
    body: StreamBuilder<HelpCase?>(
      stream: _item,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No pudimos abrir el caso.'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final item = snapshot.data;
        if (item == null) {
          return const Center(child: Text('Este caso ya no está disponible.'));
        }
        final uid = widget.uid;
        final owner = uid == item.ownerId;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_busy) const LinearProgressIndicator(),
                if (item.photoUrl.isNotEmpty)
                  SizedBox(height: 250, child: CasePhoto(url: item.photoUrl)),
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text('${item.category} · ${item.city} · ${item.status.label}'),
                const SizedBox(height: 16),
                Text(item.description),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.push('/mapa'),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Ver mapa'),
                    ),
                    if (uid != null && _favorite != null)
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _act(() async {
                                final next = !_favorite!;
                                await widget.saved.setFavorite(
                                  uid,
                                  item.id,
                                  next,
                                );
                                if (mounted) setState(() => _favorite = next);
                              }),
                        icon: Icon(
                          _favorite! ? Icons.favorite : Icons.favorite_border,
                        ),
                        label: Text(
                          _favorite!
                              ? 'Quitar de favoritos'
                              : 'Guardar favorito',
                        ),
                      ),
                    if (uid == null)
                      FilledButton(
                        onPressed: () => context.push('/cuenta'),
                        child: const Text('Inicia sesión para ayudar'),
                      ),
                    if (uid != null &&
                        !owner &&
                        item.status != CaseStatus.resolved) ...[
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () => _help(item, uid, OfferStatus.offered),
                        child: const Text('Ofrecer ayuda'),
                      ),
                      OutlinedButton(
                        onPressed: _busy
                            ? null
                            : () => _help(item, uid, OfferStatus.interested),
                        child: const Text('Contactar'),
                      ),
                    ],
                    if (uid != null && !owner)
                      TextButton(
                        onPressed: _busy ? null : () => _report(uid),
                        child: const Text('Denunciar'),
                      ),
                    if (owner) ...[
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () => context.push('/casos/${item.id}/editar'),
                        child: const Text('Editar'),
                      ),
                      TextButton(
                        onPressed: _busy ? null : _delete,
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ],
                ),
                if (owner) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<CaseStatus>(
                    initialValue: item.status,
                    key: ValueKey(item.status),
                    decoration: const InputDecoration(
                      labelText: 'Estado del caso',
                    ),
                    items: [
                      for (final status in CaseStatus.values)
                        DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (next) {
                            if (next != null && next != item.status) {
                              _act(
                                () =>
                                    widget.repository.changeStatus(item, next),
                              );
                            }
                          },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Historial del caso',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _history,
                    builder: (context, event) {
                      if (event.hasError) {
                        return const Text('No pudimos cargar el historial.');
                      }
                      if (!event.hasData) {
                        return const LinearProgressIndicator();
                      }
                      if (event.data!.docs.isEmpty) {
                        return const Text('El estado aún no cambió.');
                      }
                      return Column(
                        children: [
                          for (final doc in event.data!.docs)
                            ListTile(
                              title: Text(
                                '${CaseStatus.values.byName(doc['from'] as String).label} → ${CaseStatus.values.byName(doc['to'] as String).label}',
                              ),
                              subtitle: doc['createdAt'] == null
                                  ? null
                                  : Text(
                                      (doc['createdAt'] as Timestamp)
                                          .toDate()
                                          .toLocal()
                                          .toString()
                                          .substring(0, 16),
                                    ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();
  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _reason = TextEditingController();
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Denunciar caso'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _reason,
        maxLength: 400,
        decoration: const InputDecoration(labelText: 'Motivo de la denuncia'),
        validator: (value) =>
            (value?.trim().length ?? 0) < 5 ? 'Describe el motivo.' : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _reason.text.trim());
          }
        },
        child: const Text('Enviar denuncia'),
      ),
    ],
  );
}

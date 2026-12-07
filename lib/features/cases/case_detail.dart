import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/pawhelp_theme.dart';
import '../collaboration/collaboration_repository.dart';
import 'case_feed.dart';
import 'case_repository.dart';
import 'help_case.dart';

class CaseDetail extends StatefulWidget {
  const CaseDetail({
    super.key,
    required this.id,
    required this.uid,
    required this.repository,
    required this.collaborations,
    this.manage = false,
  });
  final bool manage;
  final String id;
  final String? uid;
  final CaseRepository repository;
  final CollaborationRepository collaborations;

  @override
  State<CaseDetail> createState() => _CaseDetailState();
}

class _CaseDetailState extends State<CaseDetail> {
  late final _item = widget.repository.watchCase(widget.id);
  late final _history = widget.repository.watchHistory(widget.id);
  bool _busy = false;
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
      if (mounted) context.go('/mis-casos');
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
        final owner = widget.uid == item.ownerId;
        if (widget.manage && !owner) {
          return Center(
            child: TextButton(
              onPressed: () => context.go('/mis-casos'),
              child: const Text(
                'Este caso no te pertenece. Volver a Mis casos',
              ),
            ),
          );
        }
        final showSidebar = widget.manage || !owner;
        return LayoutBuilder(
          builder: (context, viewport) {
            final wide = viewport.maxWidth >= 920;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                wide ? 32 : 16,
                16,
                wide ? 32 : 16,
                36,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go(
                                    widget.manage ? '/mis-casos' : '/casos',
                                  ),
                            icon: const Icon(Icons.arrow_back, size: 18),
                            label: Text(
                              widget.manage
                                  ? 'Volver a Mis casos'
                                  : 'Volver a casos',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_busy) const LinearProgressIndicator(),
                        if (!showSidebar)
                          _publication(context, item)
                        else if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _publication(context, item)),
                              const SizedBox(width: 24),
                              SizedBox(
                                width: 340,
                                child: _sidePanel(context, item),
                              ),
                            ],
                          )
                        else ...[
                          _publication(context, item),
                          const SizedBox(height: 16),
                          _sidePanel(context, item),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );

  Widget _publication(BuildContext context, HelpCase item) {
    final styles = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Tag(label: item.category, tint: sage),
                  _Tag(label: item.status.label, tint: const Color(0xFFF3E4D6)),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                item.title,
                style: styles.headlineLarge?.copyWith(height: 1.13),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: deepGreen,
                    size: 19,
                  ),
                  const SizedBox(width: 5),
                  Expanded(child: Text(item.city, style: styles.bodyMedium)),
                ],
              ),
              if (item.photoUrl.isNotEmpty) ...[
                const SizedBox(height: 18),
                AspectRatio(
                  aspectRatio: 1.65,
                  child: CasePhoto(url: item.photoUrl),
                ),
              ],
              const SizedBox(height: 22),
              const Divider(height: 1, color: pawLine),
              const SizedBox(height: 18),
              Text('Qué necesita', style: styles.titleLarge),
              const SizedBox(height: 8),
              SelectableText(
                item.description,
                style: styles.bodyLarge?.copyWith(height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _DetailCard(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Ubicación aproximada', style: styles.titleMedium),
                  const SizedBox(height: 3),
                  Text(item.city),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => context.push(
                  Uri(
                    path: '/mapa',
                    queryParameters: {'caso': item.id},
                  ).toString(),
                ),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Ver ubicación'),
              ),
            ],
          ),
        ),
        if (item.contactPhone.isNotEmpty) ...[
          const SizedBox(height: 14),
          _DirectContact(phone: item.contactPhone),
        ],
      ],
    );
  }

  Widget _sidePanel(BuildContext context, HelpCase item) {
    final styles = Theme.of(context).textTheme;
    if (!widget.manage) {
      final closed = item.status == CaseStatus.resolved;
      final uid = widget.uid;
      return _DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              closed ? 'Caso resuelto' : '¿Puedes ayudar?',
              style: styles.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              closed ? 'La persona responsable cerró esta publicación.' : 'Ofrece apoyo o escribe a quien publicó el caso para coordinar los detalles.',
            ),
            if (!closed) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : uid == null
                    ? () => context.push('/cuenta', extra: true)
                    : () => _help(item, uid, OfferStatus.offered),
                icon: const Icon(Icons.volunteer_activism_outlined),
                label: Text(
                  uid == null ? 'Inicia sesión para ayudar' : 'Ofrecer ayuda',
                ),
              ),
              if (uid != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _help(item, uid, OfferStatus.interested),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Abrir chat'),
                ),
              ],
            ],
            if (uid != null)
              TextButton(
                onPressed: _busy ? null : () => _report(uid),
                child: const Text('Denunciar publicación'),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Tu publicación', style: styles.titleLarge),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Más opciones de la publicación',
                    enabled: !_busy,
                    onSelected: (_) => _delete(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar publicación'),
                      ),
                    ],
                  ),
                ],
              ),
              Text('Estado: ${item.status.label}'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _busy ? null : () => _changeStatus(item),
                icon: const Icon(Icons.swap_horiz, size: 19),
                label: const Text('Cambiar estado'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => context.push('/mis-casos/${item.id}/editar'),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Editar publicación'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _DetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ofrecimientos y chats', style: styles.titleLarge),
              const SizedBox(height: 8),
              _caseOffers(item),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _DetailCard(
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Historial del estado', style: styles.titleMedium),
            children: [_caseHistory()],
          ),
        ),
      ],
    );
  }

  // The existing participant query also enforces the Firestore access rule.
  late final _offers = widget.collaborations.forUser(widget.uid!);

  Widget _caseOffers(HelpCase item) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _offers,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('No pudimos cargar las conversaciones.');
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final offers =
              snapshot.data!.docs
                  .where((doc) => doc.data()['caseId'] == item.id)
                  .toList()
                ..sort(
                  (a, b) =>
                      (b.data()['updatedAt'] as Timestamp? ?? Timestamp(0, 0))
                          .compareTo(
                            a.data()['updatedAt'] as Timestamp? ??
                                Timestamp(0, 0),
                          ),
                );
          if (offers.isEmpty) {
            return const Text('Aún no hay conversaciones para este caso.');
          }
          return Column(
            children: [
              for (final offer in offers)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.chat_bubble_outline, size: 20),
                  title: Text(
                    offer.data()['status'] == OfferStatus.interested.name
                        ? 'Consulta por chat'
                        : OfferStatus.values
                              .byName(offer.data()['status'] as String)
                              .label,
                  ),
                  subtitle: offer.data()['updatedAt'] is Timestamp
                      ? Text(
                          MaterialLocalizations.of(context).formatShortDate(
                            (offer.data()['updatedAt'] as Timestamp)
                                .toDate()
                                .toLocal(),
                          ),
                        )
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/actividad/${offer.id}'),
                ),
            ],
          );
        },
      );

  Widget _caseHistory() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: _history,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Text('No pudimos cargar el historial.');
      }
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final updates = snapshot.data!.docs;
      if (updates.isEmpty) return const Text('El estado aún no ha cambiado.');
      return Column(
        children: [
          for (final doc in updates)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history, size: 20),
              title: Text(
                '${CaseStatus.values.byName(doc['from'] as String).label} → ${CaseStatus.values.byName(doc['to'] as String).label}',
              ),
              subtitle: doc['createdAt'] == null
                  ? null
                  : Text(
                      MaterialLocalizations.of(context).formatShortDate(
                        (doc['createdAt'] as Timestamp).toDate().toLocal(),
                      ),
                    ),
            ),
        ],
      );
    },
  );

  Future<void> _changeStatus(HelpCase item) async {
    var selected = item.status;
    final next = await showDialog<CaseStatus>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Cambiar estado del caso'),
          content: DropdownButtonFormField<CaseStatus>(
            initialValue: selected,
            decoration: const InputDecoration(labelText: 'Estado'),
            items: [
              for (final status in CaseStatus.values)
                DropdownMenuItem(value: status, child: Text(status.label)),
            ],
            onChanged: (value) {
              if (value != null) setDialogState(() => selected = value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: selected == item.status
                  ? null
                  : () => Navigator.pop(context, selected),
              child: const Text('Guardar estado'),
            ),
          ],
        ),
      ),
    );
    if (next != null && mounted) {
      await _act(() => widget.repository.changeStatus(item, next));
    }
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.tint});
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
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

class _DirectContact extends StatelessWidget {
  const _DirectContact({required this.phone});
  final String phone;

  Future<void> _call(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: phone));
    } on Exception {
      // The number remains selectable if the device cannot open a call.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir el teléfono. Puedes copiar el número.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contacto directo',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          SelectableText(phone),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _call(context),
            icon: const Icon(Icons.call_outlined),
            label: const Text('Llamar'),
          ),
        ],
      ),
    ),
  );
}

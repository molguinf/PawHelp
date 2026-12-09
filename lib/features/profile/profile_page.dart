import 'package:material_ui/material_ui.dart';

import '../../app/pawhelp_frame.dart';
import '../../core/contact/phone.dart';
import '../../core/theme/pawhelp_theme.dart';
import '../cases/help_case.dart';
import 'profile_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.uid, required this.repository});
  final String uid;
  final ProfileRepository repository;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _city;
  bool _busy = false;
  String? _notice;
  late final _initial = _load();

  Future<void> _load() async {
    final profile = await widget.repository.load(widget.uid);
    if (!mounted) return;
    _name.text = profile.name;
    _phone.text = profile.phone;
    _city = bolivianCities.containsKey(profile.city) ? profile.city : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await widget.repository.save(
        widget.uid,
        _name.text.trim(),
        _city!,
        normalizePhone(_phone.text)!,
      );
      if (mounted) setState(() => _notice = 'Cambios guardados.');
    } catch (_) {
      if (mounted) setState(() => _notice = 'No pudimos guardar tu perfil.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Datos personales')),
    body: FutureBuilder<void>(
      future: _initial,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('No pudimos cargar tu perfil.'));
        }
        return Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ListenableBuilder(
                          listenable: _name,
                          builder: (context, _) => UserAvatar(
                            label: _name.text.trim().isEmpty
                                ? '?'
                                : _name.text,
                            radius: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Así te verá la comunidad cuando coordines una ayuda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted),
                      ),
                      const SizedBox(height: 22),
                      _Section(
                        title: 'Información pública',
                        icon: Icons.public,
                        children: [
                          TextFormField(
                            controller: _name,
                            maxLength: 70,
                            enabled: !_busy,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nombre visible',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (text) => (text?.trim().length ?? 0) < 2
                                ? 'Escribe tu nombre.'
                                : null,
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            key: ValueKey(_city),
                            initialValue: _city,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Ciudad',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            items: [
                              for (final city in bolivianCities.keys)
                                DropdownMenuItem(value: city, child: Text(city)),
                            ],
                            onChanged: _busy
                                ? null
                                : (city) => setState(() => _city = city),
                            validator: (city) =>
                                city == null ? 'Selecciona tu ciudad.' : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _Section(
                        title: 'Contacto privado',
                        icon: Icons.lock_outline,
                        children: [
                          TextFormField(
                            controller: _phone,
                            enabled: !_busy,
                            keyboardType: TextInputType.phone,
                            maxLength: 26,
                            validator: validateOptionalPhone,
                            decoration: const InputDecoration(
                              labelText: 'Teléfono (opcional)',
                              prefixIcon: Icon(Icons.phone_outlined),
                              helperText:
                                  'Solo tú puedes verlo. No se publica en tus casos.',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: _busy ? null : _save,
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Guardar cambios'),
                      ),
                      if (_notice case final notice?) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            notice,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: deepGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: deepGreen),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}

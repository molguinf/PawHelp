import 'package:material_ui/material_ui.dart';

import '../../core/contact/phone.dart';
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
      if (mounted) setState(() => _notice = 'Perfil guardado.');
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
    appBar: AppBar(title: const Text('Editar perfil')),
    body: FutureBuilder<void>(
      future: _initial,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('No pudimos cargar tu perfil.'));
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: 70,
                    decoration: const InputDecoration(
                      labelText: 'Nombre visible',
                    ),
                    validator: (text) => (text?.trim().length ?? 0) < 2
                        ? 'Escribe tu nombre.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phone,
                    enabled: !_busy,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    maxLength: 26,
                    validator: validateOptionalPhone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono (opcional)',
                      helperText: 'Solo tú puedes verlo.',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_city),
                    initialValue: _city,
                    decoration: const InputDecoration(labelText: 'Ciudad'),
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
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: const Text('Guardar perfil'),
                  ),
                  if (_busy) const LinearProgressIndicator(),
                  if (_notice case final notice?)
                    Semantics(liveRegion: true, child: Text(notice)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

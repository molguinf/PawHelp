import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/contact/phone.dart';
import '../media/case_photo_upload.dart';
import '../saved/saved_cases.dart';
import 'case_map.dart';
import 'case_repository.dart';
import 'help_case.dart';

class CaseEditor extends StatefulWidget {
  const CaseEditor({
    super.key,
    required this.repository,
    required this.user,
    required this.saved,
    this.original,
  });
  final CaseRepository repository;
  final User user;
  final SavedCases saved;
  final HelpCase? original;

  @override
  State<CaseEditor> createState() => _CaseEditorState();
}

class _CaseEditorState extends State<CaseEditor> {
  final _form = GlobalKey<FormState>();
  final _map = MapController();
  late final _title = TextEditingController(text: widget.original?.title);
  late final _description = TextEditingController(
    text: widget.original?.description,
  );
  late String _city = widget.original?.city ?? bolivianCities.keys.first;
  late String _category = widget.original?.category ?? helpCategories.first;
  late LatLng _point = widget.original?.location ?? bolivianCities[_city]!;
  late final _draft = _restore();
  late final _contact = TextEditingController(
    text: widget.original?.contactPhone,
  );
  XFile? _image;
  String? _uploadedPhotoUrl;
  bool _busy = false, _removePhoto = false;
  String? _notice;

  Future<void> _restore() async {
    if (widget.original != null) return;
    try {
      final draft = await widget.saved.loadDraft(widget.user.uid);
      if (!mounted || draft == null) return;
      _title.text = draft['title'] as String;
      _description.text = draft['description'] as String;
      _contact.text = draft['contactPhone'] as String? ?? '';
      _city = draft['city'] as String;
      _category = draft['category'] as String;
      _point = LatLng(
        (draft['latitude'] as num).toDouble(),
        (draft['longitude'] as num).toDouble(),
      );
    } catch (_) {
      if (mounted) _notice = 'No pudimos abrir el borrador local.';
    }
  }

  Future<void> _select() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1440,
        imageQuality: 82,
      );
      if (mounted && image != null) {
        setState(() {
          _image = image;
          _uploadedPhotoUrl = null;
          _removePhoto = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _notice = 'No pudimos abrir la galería.');
    }
  }

  Future<void> _save({required bool draft}) async {
    if (_busy || (!draft && !_form.currentState!.validate())) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      if (draft) {
        await widget.saved.saveDraft(widget.user.uid, {
          'title': _title.text.trim(),
          'description': _description.text.trim(),
          'contactPhone': _contact.text.trim(),
          'city': _city,
          'category': _category,
          'latitude': _point.latitude,
          'longitude': _point.longitude,
        });
        if (mounted) {
          setState(() => _notice = 'Borrador guardado en este dispositivo.');
        }
        return;
      }
      final original = widget.original;
      if (_image case final image?) {
        _uploadedPhotoUrl ??= await uploadCasePhoto(image);
      }
      await widget.repository.save(
        id: original?.id,
        ownerId: widget.user.uid,
        title: _title.text.trim(),
        description: _description.text.trim(),
        contactPhone: normalizePhone(_contact.text)!,
        city: _city,
        category: _category,
        location: _point,
        photoUrl:
            _uploadedPhotoUrl ?? (_removePhoto ? '' : original?.photoUrl ?? ''),
      );
      if (original == null) {
        try {
          await widget.saved.clearDraft(widget.user.uid);
        } catch (_) {
          /* Cloud write already succeeded. */
        }
      }
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) {
        setState(
          () => _notice = error is PhotoUploadException ? error.message : 'No pudimos guardar el caso. Verifica la conexión e inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _contact.dispose();
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.original == null ? 'Publicar caso' : 'Editar caso'),
    ),
    body: FutureBuilder<void>(
      future: _draft,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _title,
                    maxLength: 90,
                    enabled: !_busy,
                    decoration: const InputDecoration(labelText: 'Título'),
                    validator: (value) => (value?.trim().length ?? 0) < 4
                        ? 'Usa al menos cuatro caracteres.'
                        : null,
                  ),
                  TextFormField(
                    controller: _description,
                    maxLength: 1600,
                    maxLines: 4,
                    enabled: !_busy,
                    decoration: const InputDecoration(
                      labelText: 'Describe qué ayuda necesita',
                    ),
                    validator: (value) => (value?.trim().length ?? 0) < 10
                        ? 'Usa al menos diez caracteres.'
                        : null,
                  ),
                  TextFormField(
                    controller: _contact,
                    enabled: !_busy,
                    maxLength: 26,
                    keyboardType: TextInputType.phone,
                    validator: validateOptionalPhone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono de contacto (opcional)',
                      helperText: 'Si lo ingresas, será público en este caso.',
                      helperMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _city,
                    decoration: const InputDecoration(labelText: 'Ciudad'),
                    items: [
                      for (final city in bolivianCities.keys)
                        DropdownMenuItem(value: city, child: Text(city)),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() {
                              _city = value;
                              _point = bolivianCities[value]!;
                            });
                            _map.move(_point, 12);
                          },
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de ayuda',
                    ),
                    items: [
                      for (final category in helpCategories)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Toca el mapa cerca del caso. Se publicará una ubicación aproximada.',
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 240,
                    child: FlutterMap(
                      mapController: _map,
                      options: MapOptions(
                        initialCenter: _point,
                        initialZoom: 12,
                        maxZoom: 17,
                        onTap: (_, point) {
                          if (_busy) return;
                          final center = bolivianCities[_city]!;
                          if (const Distance().as(
                                LengthUnit.Kilometer,
                                center,
                                point,
                              ) >
                              35) {
                            setState(
                              () => _notice = 'Elige una ubicación cerca de la ciudad seleccionada.',
                            );
                            return;
                          }
                          setState(() {
                            _point = approximateLocation(point);
                            _notice = null;
                          });
                        },
                      ),
                      children: [
                        osmTiles(),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _point,
                              child: const Icon(
                                Icons.place,
                                color: Colors.red,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                        osmAttribution(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _select,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(_image?.name ?? 'Elegir foto'),
                  ),
                  if (_image != null ||
                      (!_removePhoto &&
                          (widget.original?.photoUrl.isNotEmpty ?? false)))
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _image = null;
                              _uploadedPhotoUrl = null;
                              _removePhoto = true;
                            }),
                      child: const Text('Quitar foto'),
                    ),
                  FilledButton(
                    onPressed: _busy ? null : () => _save(draft: false),
                    child: Text(
                      widget.original == null ? 'Publicar' : 'Guardar cambios',
                    ),
                  ),
                  if (widget.original == null)
                    TextButton(
                      onPressed: _busy ? null : () => _save(draft: true),
                      child: const Text('Guardar borrador sin foto'),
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

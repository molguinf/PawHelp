import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'case_repository.dart';
import 'help_case.dart';

class CaseMap extends StatefulWidget {
  const CaseMap({super.key, required this.repository, this.focusedCaseId});
  final CaseRepository repository;
  final String? focusedCaseId;

  @override
  State<CaseMap> createState() => _CaseMapState();
}

class _CaseMapState extends State<CaseMap> {
  late final _cases = widget.focusedCaseId == null
      ? widget.repository.watchCases()
      : widget.repository
            .watchCase(widget.focusedCaseId!)
            .map((item) => item == null ? <HelpCase>[] : [item]);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.focusedCaseId == null ? 'Mapa de casos' : 'Ubicación del caso',
      ),
    ),
    body: StreamBuilder<List<HelpCase>>(
      stream: _cases,
      builder: (context, snapshot) {
        final focused = widget.focusedCaseId != null;
        if (focused) {
          if (snapshot.hasError) {
            return const Center(child: Text('No pudimos cargar la ubicación.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('El caso ya no está disponible.'));
          }
        }
        final location = focused
            ? snapshot.data!.single.location
            : const LatLng(-16.8, -64.7);
        return Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: location,
                initialZoom: focused ? 13 : 5.5,
                minZoom: 4,
                maxZoom: 17,
              ),
              children: [
                osmTiles(),
                MarkerLayer(
                  markers: [
                    for (final item in snapshot.data ?? <HelpCase>[])
                      Marker(
                        point: item.location,
                        width: 48,
                        height: 48,
                        child: IconButton.filled(
                          tooltip: item.title,
                          icon: const Icon(Icons.pets),
                          onPressed: focused
                              ? null
                              : () => context.push('/casos/${item.id}'),
                        ),
                      ),
                  ],
                ),
                osmAttribution(),
              ],
            ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const LinearProgressIndicator(),
            if (snapshot.hasError)
              const Align(
                alignment: Alignment.topCenter,
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('No pudimos cargar las ubicaciones.'),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

TileLayer osmTiles() => TileLayer(
  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  userAgentPackageName: 'com.pawhelp.pawhelp',
  maxNativeZoom: 19,
);

Widget osmAttribution() => const Align(
  alignment: Alignment.bottomRight,
  child: Card(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text('© OpenStreetMap contributors'),
    ),
  ),
);

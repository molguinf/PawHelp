import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'case_repository.dart';
import 'help_case.dart';

class CaseMap extends StatefulWidget {
  const CaseMap({super.key, required this.repository});
  final CaseRepository repository;

  @override
  State<CaseMap> createState() => _CaseMapState();
}

class _CaseMapState extends State<CaseMap> {
  late final _cases = widget.repository.watchCases();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mapa de casos')),
    body: StreamBuilder<List<HelpCase>>(
      stream: _cases,
      builder: (context, snapshot) => Stack(
        children: [
          FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(-16.8, -64.7),
              initialZoom: 5.5,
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
                        onPressed: () => context.push('/casos/${item.id}'),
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
      ),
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

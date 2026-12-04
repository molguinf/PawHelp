import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'case_repository.dart';
import 'help_case.dart';

class CaseFeed extends StatefulWidget {
  const CaseFeed({super.key, required this.repository});
  final CaseRepository repository;

  @override
  State<CaseFeed> createState() => _CaseFeedState();
}

class _CaseFeedState extends State<CaseFeed> {
  late final _cases = widget.repository.watchCases();
  String _query = '';
  String? _city, _category;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Casos'),
      actions: [
        IconButton(
          tooltip: 'Mapa',
          onPressed: () => context.push('/mapa'),
          icon: const Icon(Icons.map_outlined),
        ),
        IconButton(
          tooltip: 'Favoritos',
          onPressed: () => context.push('/favoritos'),
          icon: const Icon(Icons.favorite_border),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push('/casos/nuevo'),
      icon: const Icon(Icons.add),
      label: const Text('Publicar caso'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      labelText: 'Buscar un caso',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  Wrap(
                    spacing: 24,
                    children: [
                      DropdownButton<String>(
                        value: _city ?? '',
                        onChanged: (value) =>
                            setState(() => _city = value == '' ? null : value),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Todas las ciudades'),
                          ),
                          for (final city in bolivianCities.keys)
                            DropdownMenuItem(value: city, child: Text(city)),
                        ],
                      ),
                      DropdownButton<String>(
                        value: _category ?? '',
                        onChanged: (value) => setState(
                          () => _category = value == '' ? null : value,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Toda ayuda'),
                          ),
                          for (final category in helpCategories)
                            DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<HelpCase>>(
                stream: _cases,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('No pudimos cargar los casos.'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final filtered = snapshot.data!
                      .where(
                        (item) =>
                            (_city == null || item.city == _city) &&
                            (_category == null || item.category == _category) &&
                            '${item.title} ${item.description}'
                                .toLowerCase()
                                .contains(_query),
                      )
                      .toList();
                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No hay casos para esta búsqueda.'),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        CaseTile(item: filtered[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class CaseTile extends StatelessWidget {
  const CaseTile({super.key, required this.item});
  final HelpCase item;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: SizedBox.square(
        dimension: 52,
        child: CasePhoto(url: item.photoUrl),
      ),
      title: Text(item.title),
      subtitle: Text('${item.city} · ${item.category}\n${item.status.label}'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/casos/${item.id}'),
    ),
  );
}

class CasePhoto extends StatelessWidget {
  const CasePhoto({super.key, required this.url});
  final String url;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: url.isEmpty
        ? const Center(child: Icon(Icons.pets))
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.broken_image_outlined)),
          ),
  );
}

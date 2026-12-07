import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pawhelp_theme.dart';
import 'case_repository.dart';
import 'help_case.dart';

class CaseFeed extends StatefulWidget {
  const CaseFeed({
    super.key,
    required this.repository,
    this.initialQuery = '',
    this.initialCategory,
  });
  final CaseRepository repository;
  final String initialQuery;
  final String? initialCategory;

  @override
  State<CaseFeed> createState() => _CaseFeedState();
}

class _CaseFeedState extends State<CaseFeed> {
  late final _cases = widget.repository.watchCases();
  late final _search = TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery.toLowerCase();
  String? _city;
  late String? _category = helpCategories.contains(widget.initialCategory)
      ? widget.initialCategory
      : null;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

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
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push('/casos/nuevo'),
      icon: const Icon(Icons.add),
      label: const Text('Publicar caso'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explorar casos',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Encuentra animales que necesitan ayuda en Bolivia.',
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _search,
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Busca por título o descripción',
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
                    return _EmptyCases(
                      filtered:
                          _query.isNotEmpty ||
                          _city != null ||
                          _category != null,
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 88),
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

class _EmptyCases extends StatelessWidget {
  const _EmptyCases({required this.filtered});
  final bool filtered;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundColor: sage,
                  foregroundColor: deepGreen,
                  radius: 24,
                  child: Icon(filtered ? Icons.search_rounded : Icons.pets),
                ),
                const SizedBox(height: 13),
                Text(
                  filtered
                      ? 'No encontramos coincidencias'
                      : 'Aún no hay casos publicados',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  filtered ? 'Prueba con otra palabra o cambia los filtros.' : 'Si conoces un animal que necesita ayuda, puedes publicar el primer caso.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class CaseTile extends StatelessWidget {
  const CaseTile({super.key, required this.item, this.onTap});
  final VoidCallback? onTap;
  final HelpCase item;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: SizedBox.square(
        dimension: 56,
        child: CasePhoto(url: item.photoUrl),
      ),
      title: Text(item.title),
      subtitle: Text('${item.city} · ${item.category}\n${item.status.label}'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap ?? () => context.push('/casos/${item.id}'),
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
        ? const ColoredBox(
            color: sage,
            child: Center(child: Icon(Icons.pets, color: deepGreen)),
          )
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.broken_image_outlined)),
          ),
  );
}

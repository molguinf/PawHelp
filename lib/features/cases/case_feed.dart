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
    this.initialCity,
  });
  final CaseRepository repository;
  final String initialQuery;
  final String? initialCategory, initialCity;

  @override
  State<CaseFeed> createState() => _CaseFeedState();
}

class _CaseFeedState extends State<CaseFeed> {
  late final _cases = widget.repository.watchCases();
  late final _search = TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery.toLowerCase();
  late String? _city = bolivianCities.containsKey(widget.initialCity)
      ? widget.initialCity
      : null;
  late String? _category = helpCategories.contains(widget.initialCategory)
      ? widget.initialCategory
      : null;
  bool _showResolved = false;

  bool get _filtered =>
      _query.isNotEmpty || _city != null || _category != null;

  void _clear() => setState(() {
    _search.clear();
    _query = '';
    _city = null;
    _category = null;
  });

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final pad = wide ? 32.0 : 16.0;
    return Scaffold(
      floatingActionButton: wide
          ? null
          : FloatingActionButton.extended(
              heroTag: 'publish',
              onPressed: () => context.push('/casos/nuevo'),
              icon: const Icon(Icons.add),
              label: const Text('Publicar caso'),
            ),
      body: StreamBuilder<List<HelpCase>>(
        stream: _cases,
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <HelpCase>[];
          final results = all
              .where(
                (item) =>
                    (_showResolved || item.status != CaseStatus.resolved) &&
                    (_city == null || item.city == _city) &&
                    (_category == null || item.category == _category) &&
                    '${item.title} ${item.description}'
                        .toLowerCase()
                        .contains(_query),
              )
              .toList();
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: contentWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(pad, wide ? 32 : 18, pad, 8),
                      child: _filters(context, wide),
                    ),
                  ),
                ),
              ),
              if (snapshot.hasError)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('No pudimos cargar los casos.')),
                )
              else if (!snapshot.hasData)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: contentWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(pad, 8, pad, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                results.length == 1
                                    ? '1 caso'
                                    : '${results.length} casos',
                                style: const TextStyle(
                                  color: muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Text('Ver resueltos', style: TextStyle(color: muted)),
                            Switch(
                              value: _showResolved,
                              onChanged: (value) =>
                                  setState(() => _showResolved = value),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (results.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyCases(
                      filtered: _filtered,
                      onClear: _filtered ? _clear : null,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(pad, 0, pad, 96),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent
                            .clamp(0, contentWidth - 2 * pad)
                            .toDouble();
                        final columns = width >= 1000
                            ? 4
                            : width >= 700
                            ? 3
                            : width >= 470
                            ? 2
                            : 1;
                        final side = (constraints.crossAxisExtent - width) / 2;
                        return SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: side),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  mainAxisExtent: columns == 1 ? 330 : 318,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) =>
                                  CaseCard(item: results[index]),
                              childCount: results.length,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _filters(BuildContext context, bool wide) {
    final search = TextField(
      controller: _search,
      textInputAction: TextInputAction.search,
      onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
      decoration: InputDecoration(
        hintText: 'Buscar por título o descripción',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Borrar búsqueda',
                icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  _search.clear();
                  _query = '';
                }),
              ),
      ),
    );
    final city = DropdownButtonFormField<String>(
      initialValue: _city ?? '',
      isExpanded: true,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.location_on_outlined),
      ),
      onChanged: (value) => setState(() => _city = value == '' ? null : value),
      items: [
        const DropdownMenuItem(value: '', child: Text('Todas las ciudades')),
        for (final city in bolivianCities.keys)
          DropdownMenuItem(value: city, child: Text(city)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Casos de ayuda',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Animales que hoy necesitan una mano en Bolivia.',
                    style: TextStyle(color: muted),
                  ),
                ],
              ),
            ),
            if (wide) ...[
              OutlinedButton.icon(
                onPressed: () => context.push('/mapa'),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Ver en el mapa'),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: terracotta,
                  foregroundColor: forestDeep,
                ),
                onPressed: () => context.push('/casos/nuevo'),
                icon: const Icon(Icons.add, size: 19),
                label: const Text('Publicar caso'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        if (wide)
          Row(
            children: [
              Expanded(flex: 3, child: search),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: city),
            ],
          )
        else ...[
          search,
          const SizedBox(height: 10),
          city,
        ],
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Todo'),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              for (final category in helpCategories) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (selected) =>
                      setState(() => _category = selected ? category : null),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyCases extends StatelessWidget {
  const _EmptyCases({required this.filtered, this.onClear});
  final bool filtered;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: sage,
                shape: BoxShape.circle,
              ),
              child: Icon(
                filtered ? Icons.search_off_rounded : Icons.pets,
                color: deepGreen,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              filtered
                  ? 'No encontramos coincidencias'
                  : 'Aún no hay casos publicados',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              filtered
                  ? 'Prueba con otra palabra, otra ciudad u otro tipo de ayuda.'
                  : 'Si conoces un animal que necesita ayuda, publica el primer caso.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 16),
            if (onClear != null)
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Quitar filtros'),
              )
            else
              FilledButton(
                onPressed: () => context.push('/casos/nuevo'),
                child: const Text('Publicar caso'),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Tarjeta de caso con foto, usada en el inicio, la lista y Mis casos.
class CaseCard extends StatelessWidget {
  const CaseCard({super.key, required this.item, this.onTap});
  final HelpCase item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap ?? () => context.push('/casos/${item.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                CasePhoto(url: item.photoUrl, rounded: false),
                Positioned(
                  left: 10,
                  top: 10,
                  child: StatusBadge(status: item.status),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category.toUpperCase(),
                  style: const TextStyle(
                    color: terracottaDark,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .8,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(height: 1.25),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: muted,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        item.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ),
                    Text(
                      relativeTime(item.createdAt),
                      style: const TextStyle(color: muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final CaseStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      CaseStatus.open => (const Color(0xFFFFF3E9), terracottaDark),
      CaseStatus.coordinating => (sage, deepGreen),
      CaseStatus.resolved => (const Color(0xFFECEDE8), muted),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CasePhoto extends StatelessWidget {
  const CasePhoto({super.key, required this.url, this.rounded = true});
  final String url;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final image = url.isEmpty
        ? const ColoredBox(
            color: sage,
            child: Center(
              child: Icon(Icons.pets, color: primaryGreen, size: 34),
            ),
          )
        : Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const ColoredBox(color: Color(0xFFEFEDE4)),
            errorBuilder: (_, _, _) => const ColoredBox(
              color: Color(0xFFEFEDE4),
              child: Center(
                child: Icon(Icons.broken_image_outlined, color: muted),
              ),
            ),
          );
    return rounded
        ? ClipRRect(borderRadius: BorderRadius.circular(12), child: image)
        : image;
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/paw_mark.dart';
import '../../core/theme/pawhelp_theme.dart';
import '../cases/case_feed.dart';
import '../cases/help_case.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    this.onAccount,
    this.showHeader = true,
    this.onExplore,
    this.onMap,
    this.onPublish,
    this.onSearch,
    this.onCategory,
    this.cases,
  });

  final bool showHeader;
  final VoidCallback? onAccount, onExplore, onMap, onPublish;
  final ValueChanged<String>? onSearch, onCategory;
  final Stream<List<HelpCase>>? cases;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: paper,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, viewport) {
          final wide = viewport.maxWidth >= 720;
          return Column(
            children: [
              if (showHeader)
                _Header(
                  wide: wide,
                  account: onAccount,
                  explore: onExplore,
                  map: onMap,
                ),
              if (showHeader) const Divider(height: 1, color: pawLine),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 16,
                    wide ? 28 : 16,
                    wide ? 32 : 16,
                    44,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Welcome(
                              wide: wide,
                              explore: onExplore,
                              publish: onPublish,
                            ),
                            if (onSearch case final search?) ...[
                              const SizedBox(height: 18),
                              _SearchPanel(onSearch: search, onMap: onMap),
                            ],
                            if (onCategory case final select?) ...[
                              const SizedBox(height: 34),
                              _HelpCategories(onSelect: select),
                            ],
                            if (cases case final stream?) ...[
                              const SizedBox(height: 35),
                              _RecentCases(
                                stream: stream,
                                onExplore: onExplore,
                                onPublish: onPublish,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.wide, this.account, this.explore, this.map});
  final bool wide;
  final VoidCallback? account, explore, map;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: paper,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1204),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 32 : 14,
            vertical: 11,
          ),
          child: Row(
            children: [
              const PawMark(size: 37),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PawHelp',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (wide) ...[
                if (explore != null)
                  TextButton(onPressed: explore, child: const Text('Casos')),
                if (map != null)
                  TextButton(onPressed: map, child: const Text('Mapa')),
                const SizedBox(width: 14),
              ],
              if (account != null)
                if (wide)
                  OutlinedButton.icon(
                    onPressed: account,
                    icon: const Icon(Icons.person_outline, size: 18),
                    label: const Text('Mi cuenta'),
                  )
                else
                  IconButton.outlined(
                    onPressed: account,
                    tooltip: 'Mi cuenta',
                    icon: const Icon(Icons.person_outline),
                  ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.wide, this.explore, this.publish});
  final bool wide;
  final VoidCallback? explore, publish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = Padding(
      padding: EdgeInsets.symmetric(vertical: wide ? 22 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pequeñas acciones, grandes huellas.',
            style: theme.textTheme.labelLarge?.copyWith(color: deepGreen),
          ),
          const SizedBox(height: 13),
          Text(
            'Ayuda animal cerca de ti.',
            style: theme.textTheme.displaySmall?.copyWith(
              fontSize: wide ? 53 : 38,
              height: 1.03,
              letterSpacing: -1.7,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420),
            child: Text(
              'Encuentra animales que necesitan apoyo o publica un caso para coordinar ayuda cerca de ti.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Color(0xFF566259),
              ),
            ),
          ),
          if (explore != null || publish != null) ...[
            const SizedBox(height: 23),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (explore != null)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: terracotta,
                      foregroundColor: forest,
                    ),
                    onPressed: explore,
                    child: const Text('Explorar casos'),
                  ),
                if (publish != null)
                  OutlinedButton(
                    onPressed: publish,
                    child: const Text('Publicar caso'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    final portrait = SizedBox(
      height: wide ? 356 : 245,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              left: box.maxWidth * .07,
              right: box.maxWidth * .025,
              top: 12,
              bottom: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4C6A6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.elliptical(
                      box.maxWidth * .48,
                      box.maxHeight * .72,
                    ),
                    topRight: Radius.elliptical(
                      box.maxWidth * .13,
                      box.maxHeight * .23,
                    ),
                    bottomLeft: Radius.elliptical(
                      box.maxWidth * .18,
                      box.maxHeight * .32,
                    ),
                    bottomRight: Radius.elliptical(
                      box.maxWidth * .17,
                      box.maxHeight * .32,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              left: box.maxWidth * .12,
              right: box.maxWidth * .07,
              top: 0,
              bottom: 4,
              child: Image.asset(
                'assets/images/pawhelp-portrait.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                semanticLabel: 'Perro mestizo de color dorado sentado',
                errorBuilder: (_, _, _) => Image.asset(
                  'assets/images/pawhelp-hero.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [copy, const SizedBox(height: 15), portrait],
      );
    }
    return Row(
      children: [
        Expanded(flex: 10, child: copy),
        const SizedBox(width: 30),
        Expanded(flex: 11, child: portrait),
      ],
    );
  }
}

class _HelpCategories extends StatelessWidget {
  const _HelpCategories({required this.onSelect});
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.ramen_dining_outlined,
      Icons.home_outlined,
      Icons.medical_services_outlined,
      Icons.pets,
      Icons.volunteer_activism_outlined,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '¿Cómo quieres ayudar?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 15),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, category) in helpCategories.indexed)
              ActionChip(
                avatar: Icon(icons[index], size: 18, color: deepGreen),
                label: Text(category),
                onPressed: () => onSelect(category),
                side: const BorderSide(color: pawLine),
                backgroundColor: paper,
              ),
          ],
        ),
      ],
    );
  }
}

class _SearchPanel extends StatefulWidget {
  const _SearchPanel({required this.onSearch, this.onMap});
  final ValueChanged<String> onSearch;
  final VoidCallback? onMap;
  @override
  State<_SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<_SearchPanel> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final field = TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) => widget.onSearch(value.trim()),
            decoration: const InputDecoration(
              hintText: 'Busca un caso por título o descripción',
              prefixIcon: Icon(Icons.search),
            ),
          );
          final buttons = Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => widget.onSearch(_query.text.trim()),
                child: const Text('Buscar'),
              ),
              if (widget.onMap != null)
                OutlinedButton.icon(
                  onPressed: widget.onMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Ver mapa'),
                ),
            ],
          );
          return constraints.maxWidth >= 570
              ? Row(
                  children: [
                    Expanded(child: field),
                    const SizedBox(width: 10),
                    buttons,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [field, const SizedBox(height: 10), buttons],
                );
        },
      ),
    ),
  );
}

class _RecentCases extends StatelessWidget {
  const _RecentCases({required this.stream, this.onExplore, this.onPublish});
  final Stream<List<HelpCase>> stream;
  final VoidCallback? onExplore, onPublish;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Casos recientes',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          if (onExplore != null)
            TextButton(onPressed: onExplore, child: const Text('Ver todos')),
        ],
      ),
      const SizedBox(height: 8),
      StreamBuilder<List<HelpCase>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('No pudimos cargar los casos recientes.');
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final cases = snapshot.data!
              .where((item) => item.status != CaseStatus.resolved)
              .take(3)
              .toList();
          if (cases.isEmpty) {
            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Todavía no hay casos abiertos',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Si conoces un animal que necesita ayuda, puedes publicar un caso.',
                    ),
                    if (onPublish != null)
                      TextButton(
                        onPressed: onPublish,
                        child: const Text('Publicar caso'),
                      ),
                  ],
                ),
              ),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth >= 690
                  ? (constraints.maxWidth - 24) / 3
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final item in cases)
                    SizedBox(
                      width: width,
                      child: _RecentCaseCard(item: item),
                    ),
                ],
              );
            },
          );
        },
      ),
    ],
  );
}

class _RecentCaseCard extends StatelessWidget {
  const _RecentCaseCard({required this.item});
  final HelpCase item;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.go('/casos/${item.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (item.photoUrl.isNotEmpty)
            SizedBox(height: 148, child: CasePhoto(url: item.photoUrl))
          else
            const SizedBox(
              height: 148,
              child: ColoredBox(
                color: sage,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.pets, color: deepGreen),
                    SizedBox(height: 7),
                    Text('Sin foto'),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: deepGreen),
                ),
                const SizedBox(height: 5),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(item.city),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

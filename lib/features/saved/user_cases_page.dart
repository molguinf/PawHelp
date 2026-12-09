import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/pawhelp_theme.dart';
import '../cases/case_feed.dart';
import '../cases/case_repository.dart';
import '../cases/help_case.dart';

class UserCasesPage extends StatefulWidget {
  const UserCasesPage({super.key, required this.repository, required this.uid});
  final CaseRepository repository;
  final String uid;

  @override
  State<UserCasesPage> createState() => _UserCasesPageState();
}

class _UserCasesPageState extends State<UserCasesPage> {
  late final _items = widget.repository.watchOwnedCases(widget.uid);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StreamBuilder<List<HelpCase>>(
      stream: _items,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No pudimos cargar los casos.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0),
            ),
          );
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentWidth),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mis casos',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                items.isEmpty
                                    ? 'Aquí verás las publicaciones que crees.'
                                    : 'Toca un caso para editarlo, cambiar su estado o ver los ofrecimientos.',
                                style: const TextStyle(color: muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: () => context.push('/casos/nuevo'),
                          icon: const Icon(Icons.add, size: 19),
                          label: const Text('Nuevo'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: const BoxDecoration(
                              color: sage,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.folder_open_outlined,
                              size: 32,
                              color: deepGreen,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Todavía no publicaste casos',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 320,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            mainAxisExtent: 318,
                          ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => CaseCard(
                          item: items[index],
                          onTap: () =>
                              context.push('/mis-casos/${items[index].id}'),
                        ),
                        childCount: items.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

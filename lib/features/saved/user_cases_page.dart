import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    appBar: AppBar(title: const Text('Mis casos')),
    body: StreamBuilder<List<HelpCase>>(
      stream: _items,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No pudimos cargar los casos.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Center(child: Text('Todavía no hay casos aquí.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return CaseTile(
              item: item,
              onTap: () => context.push('/mis-casos/${item.id}'),
            );
          },
        );
      },
    ),
  );
}

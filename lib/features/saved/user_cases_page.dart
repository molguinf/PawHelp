import 'package:material_ui/material_ui.dart';

import '../cases/case_feed.dart';
import '../cases/case_repository.dart';
import '../cases/help_case.dart';
import 'saved_cases.dart';

class UserCasesPage extends StatefulWidget {
  const UserCasesPage({
    super.key,
    required this.repository,
    required this.saved,
    required this.uid,
    this.favorites = false,
  });
  final CaseRepository repository;
  final SavedCases saved;
  final String uid;
  final bool favorites;

  @override
  State<UserCasesPage> createState() => _UserCasesPageState();
}

class _UserCasesPageState extends State<UserCasesPage> {
  late final _items = widget.favorites
      ? _favoriteCases()
      : widget.repository.watchOwnedCases(widget.uid);

  Stream<List<HelpCase>> _favoriteCases() async* {
    final ids = await widget.saved.favorites(widget.uid);
    if (ids.isEmpty) {
      yield [];
      return;
    }
    final results = await Future.wait(
      ids.map((id) => widget.repository.cases.doc(id).get()),
    );
    yield results
        .where((item) => item.exists)
        .map(HelpCase.fromDocument)
        .toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.favorites ? 'Favoritos' : 'Mis publicaciones'),
    ),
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
          itemBuilder: (context, index) => CaseTile(item: items[index]),
        );
      },
    ),
  );
}

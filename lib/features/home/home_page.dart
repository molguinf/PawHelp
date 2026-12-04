import 'package:material_ui/material_ui.dart';

import '../../core/theme/pawhelp_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onAccount});

  final VoidCallback? onAccount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PawHelp'),
        leading: const Icon(Icons.pets),
        foregroundColor: forest,
        backgroundColor: cream,
        centerTitle: false,
        actions: [
          if (onAccount != null)
            IconButton(
              tooltip: 'Mi cuenta',
              onPressed: onAccount,
              icon: const Icon(Icons.account_circle_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: terracotta,
                        foregroundColor: Colors.white,
                        child: Icon(Icons.pets),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Pequeñas acciones, grandes huellas.',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Una comunidad para publicar casos de animales que '
                        'necesitan ayuda y coordinar apoyo hasta resolverlos.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

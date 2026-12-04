import 'package:material_ui/material_ui.dart';

import '../../core/theme/pawhelp_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onAccount, this.onExplore, this.onMap});

  final VoidCallback? onAccount, onExplore, onMap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PawHelp'),
        leading: const _PawMark(size: 28),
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
                      const _PawMark(size: 64),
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
                      if (onExplore != null) ...[
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton(
                              onPressed: onExplore,
                              child: const Text('Explorar casos'),
                            ),
                            OutlinedButton(
                              onPressed: onMap,
                              child: const Text('Ver mapa'),
                            ),
                          ],
                        ),
                      ],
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

class _PawMark extends StatelessWidget {
  const _PawMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.pets, size: size, color: primaryGreen),
            Positioned(
              bottom: size * .13,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.favorite, size: size * .37, color: terracotta),
                  Transform.rotate(
                    angle: -.45,
                    child: Container(
                      width: size * .19,
                      height: size * .065,
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(size * .03),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/paw_mark.dart';
import '../core/theme/pawhelp_theme.dart';

/// Pie de página del sitio. Se coloca al final del contenido desplazable.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  static const _columns = [
    (
      'Explorar',
      [
        ('Casos abiertos', '/casos'),
        ('Mapa de casos', '/mapa'),
        ('Publicar un caso', '/casos/nuevo'),
      ],
    ),
    (
      'Tu cuenta',
      [
        ('Mi cuenta', '/cuenta'),
        ('Mis casos', '/mis-casos'),
        ('Colaboraciones', '/actividad'),
        ('Notificaciones', '/avisos'),
      ],
    ),
    (
      'PawHelp',
      [
        ('Cómo funciona', '/sobre'),
        ('Seguridad y confianza', '/sobre#seguridad'),
        ('Preguntas frecuentes', '/sobre#preguntas'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: forestDeep,
    child: LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 820;
        final brand = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const PawMark(size: 28),
                ),
                const SizedBox(width: 10),
                const Text(
                  'PawHelp',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const SizedBox(
              width: 300,
              child: Text(
                'Una red comunitaria para coordinar ayuda a perros y gatos en situación de calle en Bolivia.',
                style: TextStyle(color: Color(0xFFC5CFC6), height: 1.6),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Pequeñas acciones, grandes huellas.',
              style: TextStyle(
                color: terracotta,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
        final columns = [
          for (final (title, links) in _columns)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                for (final (label, path) in links)
                  _FooterLink(label: label, path: path),
              ],
            ),
        ];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentWidth + 48),
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, wide ? 56 : 40, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: brand),
                        for (final column in columns)
                          Expanded(flex: 3, child: column),
                      ],
                    )
                  else ...[
                    brand,
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 40,
                      runSpacing: 24,
                      children: columns,
                    ),
                  ],
                  SizedBox(height: wide ? 44 : 30),
                  const Divider(color: Color(0xFF3B4A40)),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      Text(
                        '© ${DateTime.now().year} PawHelp · Hecho en Bolivia',
                        style: const TextStyle(
                          color: Color(0xFF9FAEA3),
                          fontSize: 13,
                        ),
                      ),
                      const Text(
                        'PawHelp conecta personas. La ayuda se coordina y entrega fuera de la plataforma.',
                        style: TextStyle(color: Color(0xFF9FAEA3), fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.path});
  final String label, path;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => context.go(path.split('#').first),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFFDCE4DC), fontSize: 14.5),
        ),
      ),
    ),
  );
}

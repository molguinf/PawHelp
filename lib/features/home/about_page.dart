import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/site_footer.dart';
import '../../core/theme/pawhelp_theme.dart';

/// Cómo funciona PawHelp, seguridad y preguntas frecuentes.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _safety = [
    (
      Icons.lock_outline,
      'Tu teléfono es privado',
      'El teléfono de tu perfil nunca se publica. Solo aparece en un caso si tú lo escribes en esa publicación.',
    ),
    (
      Icons.location_searching,
      'Ubicación aproximada',
      'Los casos muestran una zona cercana, no la dirección exacta. Acuerda el punto de encuentro por chat.',
    ),
    (
      Icons.groups_outlined,
      'Encuentros en lugares públicos',
      'Para entregas de alimento, traslados o adopciones, prefiere lugares concurridos y de día.',
    ),
    (
      Icons.flag_outlined,
      'Denuncia lo sospechoso',
      'Si una publicación pide dinero de forma insistente o parece falsa, denúnciala desde el caso.',
    ),
  ];

  static const _faq = [
    (
      '¿PawHelp cobra por usar la plataforma?',
      'No. Publicar casos, ofrecer ayuda y usar el chat es gratuito.',
    ),
    (
      '¿PawHelp es un refugio?',
      'No. PawHelp conecta a personas que encuentran animales en necesidad con quienes pueden ayudar. La ayuda se coordina y entrega fuera de la plataforma.',
    ),
    (
      '¿Qué tipo de casos puedo publicar?',
      'Perros y gatos que necesitan alimento, un hogar temporal, atención veterinaria, adopción o voluntarios para traslados y difusión.',
    ),
    (
      '¿Cómo cierro un caso?',
      'Desde Mis casos, abre la publicación y cambia su estado a Resuelto. Seguirá visible en el historial.',
    ),
    (
      '¿En qué ciudades funciona?',
      'En las principales ciudades de Bolivia: La Paz, El Alto, Cochabamba, Santa Cruz de la Sierra, Sucre, Oruro, Potosí, Tarija, Trinidad y Cobija.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 860;
    final pad = wide ? 32.0 : 18.0;
    Widget section(Widget child, {double top = 0}) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Padding(
          padding: EdgeInsets.fromLTRB(pad, top, pad, 0),
          child: child,
        ),
      ),
    );
    final styles = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ColoredBox(
            color: sage,
            child: section(
              Padding(
                padding: EdgeInsets.symmetric(vertical: wide ? 64 : 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SOBRE PAWHELP',
                      style: TextStyle(
                        color: deepGreen,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Ayudar a un animal es más fácil cuando no lo haces solo.',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w900,
                        color: forest,
                        fontSize: wide ? 44 : 30,
                        height: 1.1,
                        letterSpacing: -.8,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(
                      width: 620,
                      child: Text(
                        'PawHelp reúne en un solo lugar los casos de perros y gatos que necesitan ayuda en Bolivia y a las personas dispuestas a darla: vecinos, voluntarios, rescatistas y veterinarias.',
                        style: TextStyle(color: muted, fontSize: 16.5, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          section(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Seguridad y confianza', style: styles.headlineSmall),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 640 ? 2 : 1;
                    final width = (box.maxWidth - (columns - 1) * 14) / columns;
                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final (icon, title, body) in _safety)
                          SizedBox(
                            width: width,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: sage,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(icon, color: deepGreen, size: 21),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(title, style: styles.titleMedium),
                                          const SizedBox(height: 4),
                                          Text(
                                            body,
                                            style: const TextStyle(color: muted),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
            top: wide ? 56 : 32,
          ),
          section(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Preguntas frecuentes', style: styles.headlineSmall),
                const SizedBox(height: 14),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (index, (question, answer)) in _faq.indexed) ...[
                        if (index > 0) const Divider(),
                        ExpansionTile(
                          shape: const Border(),
                          collapsedShape: const Border(),
                          title: Text(
                            question,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          expandedAlignment: Alignment.centerLeft,
                          children: [
                            Text(answer, style: const TextStyle(color: muted)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton(
                      onPressed: () => context.go('/casos'),
                      child: const Text('Explorar casos'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/casos/nuevo'),
                      child: const Text('Publicar un caso'),
                    ),
                  ],
                ),
              ],
            ),
            top: wide ? 56 : 32,
          ),
          SizedBox(height: wide ? 80 : 48),
          const SiteFooter(),
        ],
      ),
    );
  }
}

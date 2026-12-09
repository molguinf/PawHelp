import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/site_footer.dart';
import '../../core/theme/paw_mark.dart';
import '../../core/theme/pawhelp_theme.dart';
import '../cases/case_feed.dart';
import '../cases/help_case.dart';

typedef SearchHandler = void Function(String query, String? city);

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    this.onAccount,
    this.showHeader = true,
    this.showFooter = true,
    this.onExplore,
    this.onMap,
    this.onPublish,
    this.onSearch,
    this.onCategory,
    this.onCity,
    this.onAbout,
    this.cases,
  });

  final bool showHeader, showFooter;
  final VoidCallback? onAccount, onExplore, onMap, onPublish, onAbout;
  final SearchHandler? onSearch;
  final ValueChanged<String>? onCategory, onCity;
  final Stream<List<HelpCase>>? cases;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, viewport) {
          final wide = viewport.maxWidth >= 860;
          final pad = wide ? 32.0 : 18.0;
          Widget section(Widget child, {double top = 0}) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: contentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, top, pad, 0),
                child: child,
              ),
            ),
          );
          return Column(
            children: [
              if (showHeader) _Header(wide: wide, account: onAccount),
              if (showHeader) const Divider(height: 1),
              Expanded(
                child: StreamBuilder<List<HelpCase>>(
                  stream: cases,
                  builder: (context, snapshot) => ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _Hero(
                        wide: wide,
                        explore: onExplore,
                        publish: onPublish,
                        about: onAbout,
                      ),
                      if (onSearch case final search?)
                        section(
                          Transform.translate(
                            offset: Offset(0, wide ? -34 : -18),
                            child: _SearchPanel(onSearch: search, onMap: onMap),
                          ),
                        ),
                      if (cases != null)
                        section(_Stats(snapshot: snapshot), top: 8),
                      if (onCategory case final select?)
                        section(
                          _HelpCategories(onSelect: select, wide: wide),
                          top: wide ? 64 : 40,
                        ),
                      if (cases != null)
                        section(
                          _RecentCases(
                            snapshot: snapshot,
                            wide: wide,
                            onExplore: onExplore,
                            onPublish: onPublish,
                          ),
                          top: wide ? 72 : 44,
                        ),
                      section(
                        _HowItWorks(wide: wide, about: onAbout),
                        top: wide ? 80 : 48,
                      ),
                      if (onCity case final city?)
                        section(_Cities(onCity: city), top: wide ? 72 : 44),
                      if (onPublish != null)
                        section(
                          _CallToAction(wide: wide, publish: onPublish!),
                          top: wide ? 80 : 48,
                        ),
                      SizedBox(height: wide ? 80 : 48),
                      if (showFooter) const SiteFooter(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// Encabezado simple para cuando la app no tiene conexión a Firebase.
class _Header extends StatelessWidget {
  const _Header({required this.wide, this.account});
  final bool wide;
  final VoidCallback? account;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: paper,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 14, vertical: 10),
      child: Row(
        children: [
          const PawMark(size: 34),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'PawHelp',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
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
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wide, this.explore, this.publish, this.about});
  final bool wide;
  final VoidCallback? explore, publish, about;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: sage,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pets, size: 15, color: deepGreen),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Red de ayuda animal en Bolivia',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: deepGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: wide ? 22 : 16),
        Text(
          'Ayuda animal\ncerca de ti',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w900,
            color: forest,
            fontSize: wide ? 62 : 40,
            height: 1.0,
            letterSpacing: wide ? -1.8 : -1.1,
          ),
        ),
        SizedBox(height: wide ? 16 : 12),
        Text(
          'PEQUEÑAS ACCIONES, GRANDES HUELLAS',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            color: terracottaDark,
            fontSize: wide ? 19 : 15,
            letterSpacing: 1.3,
          ),
        ),
        SizedBox(height: wide ? 18 : 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: Text(
            'Publica un caso o encuentra perros y gatos que necesitan alimento, '
            'atención veterinaria, un hogar temporal o una familia. Coordina la '
            'ayuda directamente con quien está cerca.',
            style: TextStyle(
              fontSize: wide ? 17 : 15.5,
              height: 1.6,
              color: muted,
            ),
          ),
        ),
        if (explore != null || publish != null) ...[
          SizedBox(height: wide ? 30 : 22),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              if (publish != null)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    side: const BorderSide(color: forest, width: 1.4),
                    minimumSize: const Size(168, 52),
                  ),
                  onPressed: publish,
                  child: const Text('Publicar un caso'),
                ),
              if (explore != null)
                FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    backgroundColor: terracotta,
                    foregroundColor: forestDeep,
                    minimumSize: const Size(168, 52),
                  ),
                  onPressed: explore,
                  child: const Text('Explorar casos'),
                ),
            ],
          ),
        ],
        SizedBox(height: wide ? 28 : 20),
        const Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            _Perk(icon: Icons.check_circle_outline, label: 'Gratis'),
            _Perk(icon: Icons.lock_outline, label: 'Chat privado'),
            _Perk(icon: Icons.location_on_outlined, label: '10 ciudades'),
          ],
        ),
      ],
    );

    final portrait = AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Mancha de fondo terracota.
              Positioned(
                right: -size * .02,
                top: size * .02,
                width: size * .9,
                height: size * .9,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: peach,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Foto principal recortada en círculo.
              Positioned(
                left: size * .04,
                top: size * .07,
                width: size * .86,
                height: size * .86,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: paper, width: size * .025),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22303C34),
                        blurRadius: 40,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/hero-dog.jpg',
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -.1),
                      semanticLabel: 'Perro mestizo mirando a la cámara',
                    ),
                  ),
                ),
              ),
              // Pelota.
              Positioned(
                left: size * .0,
                bottom: size * .1,
                child: _Ball(size: size * .12),
              ),
              // Huella flotante.
              Positioned(
                right: size * .02,
                bottom: size * .2,
                child: Transform.rotate(
                  angle: .35,
                  child: Icon(Icons.pets, color: forest, size: size * .08),
                ),
              ),
              // Etiqueta flotante.
              Positioned(
                right: size * .0,
                top: size * .1,
                child: const _FloatingTag(),
              ),
            ],
          );
        },
      ),
    );

    return ClipRect(
      child: CustomPaint(
        painter: _HeroDecor(wide: wide),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 32 : 18,
                wide ? 56 : 24,
                wide ? 32 : 18,
                wide ? 92 : 48,
              ),
              child: wide
                  ? Row(
                      children: [
                        Expanded(
                          flex: 10,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 40),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 470),
                              child: portrait,
                            ),
                          ),
                        ),
                        Expanded(flex: 11, child: copy),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: portrait,
                          ),
                        ),
                        const SizedBox(height: 22),
                        copy,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 17, color: deepGreen),
      const SizedBox(width: 6),
      Text(
        label,
        style: const TextStyle(
          color: forest,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
      ),
    ],
  );
}

class _FloatingTag extends StatelessWidget {
  const _FloatingTag();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(40),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1F303C34),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: sage,
          child: Icon(Icons.favorite, size: 15, color: terracottaDark),
        ),
        SizedBox(width: 8),
        Text(
          'Adopta · Alimenta · Cuida',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: forest,
          ),
        ),
      ],
    ),
  );
}

class _Ball extends StatelessWidget {
  const _Ball({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _BallPainter());
}

class _BallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFFE9B949));
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: r)),
    );
    final seam = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .12;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(-r * .55, r), radius: r * 1.05),
      -math.pi / 2,
      math.pi,
      false,
      seam,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width + r * .55, r),
        radius: r * 1.05,
      ),
      math.pi / 2,
      math.pi,
      false,
      seam,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Formas decorativas del hero: puntos, mancha, ondas y huellas.
class _HeroDecor extends CustomPainter {
  _HeroDecor({required this.wide});
  final bool wide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);

    // Mancha verde salvia abajo a la izquierda.
    final blob = Path()
      ..moveTo(0, size.height * .55)
      ..cubicTo(
        size.width * .12,
        size.height * .5,
        size.width * .16,
        size.height * .82,
        size.width * .08,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(blob, Paint()..color = sage);

    // Rejilla de puntos terracota arriba a la derecha.
    final dots = Paint()..color = terracotta.withValues(alpha: .55);
    final startX = size.width - (wide ? 110 : 70);
    for (var row = 0; row < 5; row++) {
      for (var col = 0; col < 5; col++) {
        if ((row + col).isOdd && row > 2) continue;
        canvas.drawCircle(
          Offset(startX + col * 16.0, 26.0 + row * 16.0),
          3.2,
          dots,
        );
      }
    }

    // Onda inferior.
    final wave = Path()..moveTo(size.width * .45, size.height);
    wave.cubicTo(
      size.width * .62,
      size.height * .84,
      size.width * .78,
      size.height * 1.02,
      size.width,
      size.height * .86,
    );
    wave
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(wave, Paint()..color = const Color(0xFFF3E2CF));

    final line = Paint()
      ..color = terracotta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final curve = Path()
      ..moveTo(size.width * .38, size.height - 6)
      ..quadraticBezierTo(
        size.width * .55,
        size.height * .8,
        size.width * .7,
        size.height - 4,
      );
    canvas.drawPath(curve, line);
  }

  @override
  bool shouldRepaint(covariant _HeroDecor oldDelegate) =>
      oldDelegate.wide != wide;
}

class _SearchPanel extends StatefulWidget {
  const _SearchPanel({required this.onSearch, this.onMap});
  final SearchHandler onSearch;
  final VoidCallback? onMap;
  @override
  State<_SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<_SearchPanel> {
  final _query = TextEditingController();
  String? _city;

  void _submit() => widget.onSearch(_query.text.trim(), _city);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: pawLine),
    ),
    shadowColor: Colors.transparent,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14303C34),
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const noBorder = OutlineInputBorder(borderSide: BorderSide.none);
            final field = TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                hintText: '¿Qué estás buscando? Ej.: cachorro, vacuna…',
                prefixIcon: Icon(Icons.search),
                fillColor: Color(0xFFF8F6F0),
                border: noBorder,
                enabledBorder: noBorder,
              ),
            );
            final city = DropdownButtonFormField<String>(
              initialValue: _city ?? '',
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_on_outlined),
                fillColor: Color(0xFFF8F6F0),
                border: noBorder,
                enabledBorder: noBorder,
              ),
              onChanged: (value) =>
                  setState(() => _city = value == '' ? null : value),
              items: [
                const DropdownMenuItem(value: '', child: Text('Toda Bolivia')),
                for (final city in bolivianCities.keys)
                  DropdownMenuItem(value: city, child: Text(city)),
              ],
            );
            final button = FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              onPressed: _submit,
              icon: const Icon(Icons.search, size: 19),
              label: const Text('Buscar'),
            );
            if (constraints.maxWidth >= 720) {
              return Row(
                children: [
                  Expanded(flex: 5, child: field),
                  const SizedBox(width: 10),
                  Expanded(flex: 3, child: city),
                  const SizedBox(width: 10),
                  button,
                  if (widget.onMap != null) ...[
                    const SizedBox(width: 6),
                    IconButton.outlined(
                      style: IconButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        side: const BorderSide(color: pawLine),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      tooltip: 'Ver mapa',
                      onPressed: widget.onMap,
                      icon: const Icon(Icons.map_outlined),
                    ),
                  ],
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field,
                const SizedBox(height: 8),
                city,
                const SizedBox(height: 10),
                button,
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _Stats extends StatelessWidget {
  const _Stats({required this.snapshot});
  final AsyncSnapshot<List<HelpCase>> snapshot;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) {
      final cases = snapshot.data;
      if (cases == null || cases.isEmpty) return const SizedBox.shrink();
      int count(CaseStatus status) =>
          cases.where((item) => item.status == status).length;
      final cities = cases.map((item) => item.city).toSet().length;
      final items = [
        (count(CaseStatus.open), 'casos abiertos', Icons.campaign_outlined),
        (
          count(CaseStatus.coordinating),
          'en coordinación',
          Icons.handshake_outlined,
        ),
        (count(CaseStatus.resolved), 'casos resueltos', Icons.favorite_border),
        (
          cities,
          cities == 1 ? 'ciudad activa' : 'ciudades activas',
          Icons.map_outlined,
        ),
      ];
      return LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth >= 720 ? 4 : 2;
          final width = (box.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (value, label, icon) in items)
                SizedBox(
                  width: width,
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: sage,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: deepGreen, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$value',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w900,
                                fontSize: 24,
                                height: 1.1,
                                color: forest,
                              ),
                            ),
                            Text(
                              label,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      );
    },
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.action,
  });
  final String eyebrow, title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 860;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  color: terracottaDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w900,
                  color: forest,
                  fontSize: wide ? 34 : 26,
                  height: 1.1,
                  letterSpacing: -.6,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: const TextStyle(color: muted, fontSize: 15.5),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

class _HelpCategories extends StatelessWidget {
  const _HelpCategories({required this.onSelect, required this.wide});
  final ValueChanged<String> onSelect;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    Widget card(String category) =>
        _CategoryCard(category: category, onTap: () => onSelect(category));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle(
          eyebrow: 'Formas de ayudar',
          title: '¿Cómo quieres ayudar?',
          subtitle: 'Elige un tipo de ayuda y mira los casos que la necesitan.',
        ),
        const SizedBox(height: 22),
        if (wide)
          SizedBox(
            height: 290,
            child: Row(
              children: [
                for (final (index, category) in helpCategories.indexed) ...[
                  if (index > 0) const SizedBox(width: 14),
                  Expanded(child: card(category)),
                ],
              ],
            ),
          )
        else
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: helpCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, index) =>
                  SizedBox(width: 190, child: card(helpCategories[index])),
            ),
          ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});
  final String category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: forest,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            helpCategoryImages[category]!,
            fit: BoxFit.cover,
            alignment: category == 'Alimento'
                ? const Alignment(-.45, 0)
                : Alignment.center,
            excludeFromSemantics: true,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [.35, 1],
                colors: [Color(0x00243029), Color(0xE6243029)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  helpCategoryDetails[category]!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE6ECE4),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Text(
                      'Ver casos',
                      style: TextStyle(
                        color: Color(0xFFF4C6A6),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: Color(0xFFF4C6A6),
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

class _RecentCases extends StatelessWidget {
  const _RecentCases({
    required this.snapshot,
    required this.wide,
    this.onExplore,
    this.onPublish,
  });
  final AsyncSnapshot<List<HelpCase>> snapshot;
  final bool wide;
  final VoidCallback? onExplore, onPublish;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionTitle(
        eyebrow: 'Casos recientes',
        title: 'Necesitan ayuda hoy',
        action: onExplore == null
            ? null
            : TextButton.icon(
                onPressed: onExplore,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Ver todos'),
              ),
      ),
      const SizedBox(height: 20),
      Builder(
        builder: (context) {
          if (snapshot.hasError) {
            return const Text('No pudimos cargar los casos recientes.');
          }
          if (!snapshot.hasData) {
            return const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final cases = snapshot.data!
              .where((item) => item.status != CaseStatus.resolved)
              .take(wide ? 4 : 6)
              .toList();
          if (cases.isEmpty) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: sage,
                      child: Icon(Icons.pets, color: deepGreen),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Todavía no hay casos abiertos',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Si conoces un animal que necesita ayuda, publica el primer caso.',
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ),
                    ),
                    if (onPublish != null)
                      TextButton(
                        onPressed: onPublish,
                        child: const Text('Publicar'),
                      ),
                  ],
                ),
              ),
            );
          }
          if (!wide) {
            return SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: cases.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, index) =>
                    SizedBox(width: 250, child: CaseCard(item: cases[index])),
              ),
            );
          }
          return SizedBox(
            height: 320,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < 4; index++) ...[
                  if (index > 0) const SizedBox(width: 16),
                  Expanded(
                    child: index < cases.length
                        ? CaseCard(item: cases[index])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    ],
  );
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.wide, this.about});
  final bool wide;
  final VoidCallback? about;

  static const _steps = [
    (
      Icons.add_a_photo_outlined,
      'Publica el caso',
      'Sube una foto, cuenta qué necesita el animal y marca una ubicación aproximada.',
    ),
    (
      Icons.forum_outlined,
      'Conecta con quien ayuda',
      'Las personas cercanas ofrecen ayuda y coordinan contigo en un chat privado.',
    ),
    (
      Icons.volunteer_activism_outlined,
      'Confirma la ayuda',
      'Acepta el ofrecimiento, confirma cuando llegue la ayuda y actualiza el caso.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          eyebrow: 'Cómo funciona',
          title: 'De un aviso a una ayuda real',
        ),
        const SizedBox(height: 24),
        for (final (index, (icon, title, body)) in _steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: index == 1 ? peach : sage,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: index == 1 ? terracottaDark : deepGreen,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1}. $title',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(body, style: const TextStyle(color: muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (about != null)
          TextButton.icon(
            onPressed: about,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Conoce más sobre PawHelp'),
          ),
      ],
    );
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/images/street-dog.jpg',
        fit: BoxFit.cover,
        semanticLabel: 'Perro blanco con manchas negras en una calle',
      ),
    );
    if (!wide) return steps;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: SizedBox(height: 440, child: photo)),
        const SizedBox(width: 56),
        Expanded(child: steps),
      ],
    );
  }
}

class _Cities extends StatelessWidget {
  const _Cities({required this.onCity});
  final ValueChanged<String> onCity;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionTitle(eyebrow: 'Cerca de ti', title: 'Casos por ciudad'),
      const SizedBox(height: 18),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final city in bolivianCities.keys)
            ActionChip(
              avatar: const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: deepGreen,
              ),
              label: Text(city),
              onPressed: () => onCity(city),
            ),
        ],
      ),
    ],
  );
}

class _CallToAction extends StatelessWidget {
  const _CallToAction({required this.wide, required this.publish});
  final bool wide;
  final VoidCallback publish;

  @override
  Widget build(BuildContext context) {
    final copy = Padding(
      padding: EdgeInsets.all(wide ? 48 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '¿Viste un animal que necesita ayuda?',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              color: Colors.white,
              fontSize: wide ? 34 : 25,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Publicarlo toma un par de minutos. Tu comunidad puede hacer el resto.',
            style: TextStyle(
              color: Color(0xFFD5DED5),
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              shape: const StadiumBorder(),
              backgroundColor: terracotta,
              foregroundColor: forestDeep,
              minimumSize: const Size(0, 52),
            ),
            onPressed: publish,
            icon: const Icon(Icons.add),
            label: const Text('Publicar un caso'),
          ),
        ],
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: ColoredBox(
        color: deepGreen,
        child: wide
            ? SizedBox(
                height: 320,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: Center(child: copy)),
                    Expanded(
                      flex: 2,
                      child: Image.asset(
                        'assets/images/cta-dog.jpg',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 170,
                    child: Image.asset(
                      'assets/images/cta-dog.jpg',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  copy,
                ],
              ),
      ),
    );
  }
}

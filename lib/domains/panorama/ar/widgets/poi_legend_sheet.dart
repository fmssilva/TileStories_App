part of 'poi_legend_button.dart';

// ── POILegendSheet ────────────────────────────────────────────────────────────

/// Bottom sheet showing:
///   ① Earthquake destruction level — spectrum bar, 6 sample circles,
///     line-style guide, expandable 6-card DETAILS panel.
///   ② Point of Interest Types — horizontal palette row (one vivid circle per
///     type), expandable per-type DETAILS panel with sub-types.
///
/// [screenHeight] is passed from [POILegendButton._openSheet] so the sheet
/// can declare its maximum height to the modal route — this is what makes
/// the DraggableScrollableSheet reach the top of the screen (maxChildSize:1.0
/// only works when the parent SizedBox is tall enough).
class POILegendSheet extends ConsumerStatefulWidget {
  const POILegendSheet({super.key, required this.screenHeight});

  /// Full device screen height in logical pixels, passed from the caller
  /// so the inner SizedBox can set the correct maximum height.
  final double screenHeight;

  @override
  ConsumerState<POILegendSheet> createState() => _POILegendSheetState();
}

class _POILegendSheetState extends ConsumerState<POILegendSheet> {
  bool _destructionOpen = false;
  bool _typesOpen = false;

  @override
  Widget build(BuildContext context) {
    // SizedBox with the full screen height tells the modal route that the
    // sheet is allowed to occupy all available vertical space.  Without this,
    // showModalBottomSheet clips the DraggableScrollableSheet at ~50 % even
    // when maxChildSize == 1.0 and isScrollControlled == true.
    return SizedBox(
      height: widget.screenHeight,
      child: DraggableScrollableSheet(
        // Open the legend sheet fully by default so it reaches the top bar.
        // Users can still drag it down to the half view. This makes the
        // initial UX match the requested full-height behaviour.
        initialChildSize: 1.0,
        minChildSize: 0.35,
        maxChildSize: 1.0, // fills all available space
        snap: true,
        snapSizes: const [0.55, 1.0], // half → full
        builder: (ctx, scrollController) => Container(
          decoration: BoxDecoration(
            color: ctx._panelColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            border: Border(
              top: BorderSide(color: ctx._borderTopColor, width: 1.0),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              const SizedBox(height: 10),
              _SheetDragHandle(color: ctx._dragHandleColor),
              // Top row: spacer + close button so users can easily dismiss the
              // sheet on small phones by tapping the X in the top-right.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                child: Row(
                  children: [
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: 'Close legend',
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: ctx._panelColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: ctx._dimColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Scrollable body
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    // ── §1 Earthquake destruction level ──────────────────────
                    _SectionHeader(
                      number: '①',
                      label: ref.tr(
                        t(
                          pt: 'Nível de destruição sísmica',
                          en: 'Earthquake destruction level',
                          es: 'Nivel de destrucción sísmica',
                        ),
                      ),
                      detailsLabel: ref.tr(
                        t(pt: 'Detalhes', en: 'Details', es: 'Detalles'),
                      ),
                      isOpen: _destructionOpen,
                      onToggle: () =>
                          setState(() => _destructionOpen = !_destructionOpen),
                    ),

                    // Spectrum circles + gradient bar
                    _DestructionSpectrum(ref: ref),

                    // Border style guide
                    _BorderStyleRow(ref: ref),

                    // Expandable destruction cards
                    AnimatedSize(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeInOutCubic,
                      child: _destructionOpen
                          ? _DestructionCards(ref: ref)
                          : const SizedBox.shrink(),
                    ),

                    // Divider
                    const _LDivider(),

                    // ── §2 Point of Interest Types ────────────────────────────
                    _SectionHeader(
                      number: '②',
                      label: ref.tr(
                        t(
                          pt: 'Tipos de ponto de interesse',
                          en: 'Point of interest types',
                          es: 'Tipos de punto de interés',
                        ),
                      ),
                      detailsLabel: ref.tr(
                        t(pt: 'Detalhes', en: 'Details', es: 'Detalles'),
                      ),
                      isOpen: _typesOpen,
                      onToggle: () => setState(() => _typesOpen = !_typesOpen),
                    ),

                    // 4-column type grid
                    _TypeGrid(ref: ref),

                    // Expandable type details
                    AnimatedSize(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeInOutCubic,
                      child: _typesOpen
                          ? _TypeDetails(ref: ref)
                          : const SizedBox.shrink(),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared drag handle ────────────────────────────────────────────────────────

/// Reusable 32×3 dp drag pill shown at the top of bottom sheets.
///
/// Used by [POILegendSheet] and can be used by [POIDetailSheet].
/// Accepts an optional [color] so each sheet can tint to its panel surface.
class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle({this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 3,
      decoration: BoxDecoration(
        color: color ?? const Color(0x26C9973A),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

// ── Section header (title + DETAILS toggle) ────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.detailsLabel,
    required this.isOpen,
    required this.onToggle,
    required this.number,
  });

  final String label;
  final String detailsLabel;
  final bool isOpen;
  final VoidCallback onToggle;
  final String number; // '①' or '②'

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 7),
      child: Row(
        children: [
          // Gold dash prefix
          Container(width: 12, height: 1, color: const Color(0x40C9973A)),
          const SizedBox(width: 6),
          // Circled number
          Text(
            number,
            style: const TextStyle(
              color: Color(0x60C9973A),
              fontSize: 9,
              height: 1,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(
                // AR overlay: gold section title — intentional.
                color: Color(0x80C9973A),
                fontSize: 9,
                letterSpacing: 2.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // DETAILS button
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x14FFFFFF), width: 1),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    detailsLabel.toUpperCase(),
                    style: TextStyle(
                      color: context._dimColor,
                      fontSize: 8.5,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      '▾',
                      style: TextStyle(
                        color: context._dimColor,
                        fontSize: 8,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Destruction spectrum (circles + gradient bar) ──────────────────────────────

/// Data for each destruction level item.
class _DestructionItem {
  const _DestructionItem({
    required this.color,
    required this.pct,
    required this.name,
    required this.borderStyle,
  });
  final Color color;
  final String pct;
  final String name;
  final _BorderStyle borderStyle;
}

enum _BorderStyle { solid, longDash, shortDash, dots }

class _DestructionSpectrum extends StatelessWidget {
  const _DestructionSpectrum({required this.ref});
  final WidgetRef ref;

  List<_DestructionItem> _items(WidgetRef ref) => [
    _DestructionItem(
      color: kDestructionColors[0],
      pct: '0%',
      name: ref.tr(t(pt: 'Intacto', en: 'Intact', es: 'Intacto')),
      borderStyle: _BorderStyle.solid,
    ),
    _DestructionItem(
      color: kDestructionColors[1],
      pct: '20%',
      name: ref.tr(t(pt: 'Menor', en: 'Minor', es: 'Menor')),
      borderStyle: _BorderStyle.solid,
    ),
    _DestructionItem(
      color: kDestructionColors[2],
      pct: '40%',
      name: ref.tr(t(pt: 'Parcial', en: 'Partial', es: 'Parcial')),
      borderStyle: _BorderStyle.longDash,
    ),
    _DestructionItem(
      color: kDestructionColors[3],
      pct: '60%',
      name: ref.tr(t(pt: 'Grave', en: 'Heavy', es: 'Grave')),
      borderStyle: _BorderStyle.longDash,
    ),
    _DestructionItem(
      color: kDestructionColors[4],
      pct: '80%',
      name: ref.tr(t(pt: 'Ruínas', en: 'Ruins', es: 'Ruinas')),
      borderStyle: _BorderStyle.dots,
    ),
    _DestructionItem(
      color: kDestructionColors[5],
      pct: '100%',
      name: ref.tr(t(pt: 'Desaparecido', en: 'Gone', es: 'Desaparecido')),
      borderStyle: _BorderStyle.dots,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _items(ref);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Column(
        children: [
          // Gradient bar
          Container(
            height: 4,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(2)),
              gradient: LinearGradient(colors: kDestructionColors),
            ),
          ),
          const SizedBox(height: 10),
          // 6 circles row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items.map((item) {
              final opacity = item.borderStyle == _BorderStyle.dots
                  ? (item.color == kDestructionColors[5] ? 0.4 : 0.75)
                  : 1.0;
              return Expanded(
                child: Opacity(
                  opacity: opacity,
                  child: Column(
                    children: [
                      // Circle with border style
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: context._circleColor,
                          shape: BoxShape.circle,
                        ),
                        child: CustomPaint(
                          painter: _CircleBorderPainter(
                            color: item.color,
                            borderStyle: item.borderStyle,
                          ),
                          child: Center(
                            child: CustomPaint(
                              size: const Size(16, 16),
                              painter: ChurchIconPainter(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.pct,
                        style: TextStyle(
                          color: item.color,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        item.name.toUpperCase(),
                        style: TextStyle(
                          color: context._dimColor,
                          fontSize: 7.5,
                          letterSpacing: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Border style guide row ─────────────────────────────────────────────────────

class _BorderStyleRow extends StatelessWidget {
  const _BorderStyleRow({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          _BorderStyleItem(
            color: kDestructionColors[0],
            borderStyle: _BorderStyle.solid,
            label: ref.tr(
              t(
                pt: 'Sólido · 0–25%',
                en: 'Solid · 0–25%',
                es: 'Sólido · 0–25%',
              ),
            ),
          ),
          const SizedBox(width: 5),
          _BorderStyleItem(
            color: kDestructionColors[2],
            borderStyle: _BorderStyle.longDash,
            label: ref.tr(
              t(
                pt: 'Traço longo · 25–50%',
                en: 'Long dash · 25–50%',
                es: 'Trazo largo · 25–50%',
              ),
            ),
          ),
          const SizedBox(width: 5),
          _BorderStyleItem(
            color: kDestructionColors[3],
            borderStyle: _BorderStyle.shortDash,
            label: ref.tr(
              t(
                pt: 'Traço curto · 50–75%',
                en: 'Short dash · 50–75%',
                es: 'Trazo corto · 50–75%',
              ),
            ),
          ),
          const SizedBox(width: 5),
          _BorderStyleItem(
            color: kDestructionColors[4],
            borderStyle: _BorderStyle.dots,
            label: ref.tr(
              t(
                pt: 'Pontos · 75–100%',
                en: 'Dots · 75–100%',
                es: 'Puntos · 75–100%',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BorderStyleItem extends StatelessWidget {
  const _BorderStyleItem({
    required this.color,
    required this.borderStyle,
    required this.label,
  });
  final Color color;
  final _BorderStyle borderStyle;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          SizedBox(
            height: 2.5,
            child: CustomPaint(
              painter: _DashLinePainter(color: color, borderStyle: borderStyle),
              size: const Size(double.infinity, 2.5),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: context._dimColor,
              fontSize: 7.5,
              letterSpacing: 0.7,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Expandable destruction detail cards ──────────────────────────────────────

class _DestructionCards extends StatelessWidget {
  const _DestructionCards({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _DCardData(
        color: kDestructionColors[0],
        title: '0% — ${ref.tr(t(pt: 'Intacto', en: 'Intact', es: 'Intacto'))}',
        desc: ref.tr(
          t(
            pt: 'Sem danos visíveis. Mantém-se tal como antes de 1755.',
            en: 'No visible damage. Stands today as before 1755.',
            es: 'Sin daños visibles. Se mantiene tal como antes de 1755.',
          ),
        ),
      ),
      _DCardData(
        color: kDestructionColors[1],
        title: '20% — ${ref.tr(t(pt: 'Menor', en: 'Minor', es: 'Menor'))}',
        desc: ref.tr(
          t(
            pt: 'Danos registados, rapidamente reparados. Praticamente inalterado.',
            en: 'Damage recorded but quickly repaired. Mostly unchanged.',
            es: 'Daños registrados, reparados rápidamente. Prácticamente inalterado.',
          ),
        ),
      ),
      _DCardData(
        color: kDestructionColors[2],
        title:
            '40% — ${ref.tr(t(pt: 'Parcial', en: 'Partial', es: 'Parcial'))}',
        desc: ref.tr(
          t(
            pt: 'Danos significativos. Reconstruído com algumas alterações.',
            en: 'Significant damage. Rebuilt with some alterations.',
            es: 'Daños significativos. Reconstruido con algunas alteraciones.',
          ),
        ),
      ),
      _DCardData(
        color: kDestructionColors[3],
        title: '60% — ${ref.tr(t(pt: 'Grave', en: 'Heavy', es: 'Grave'))}',
        desc: ref.tr(
          t(
            pt: 'Amplamente destruído, reconstruído no novo estilo Pombalino.',
            en: 'Largely destroyed, rebuilt in new Pombaline style.',
            es: 'Ampliamente destruido, reconstruido en el nuevo estilo pombalino.',
          ),
        ),
      ),
      _DCardData(
        color: kDestructionColors[4],
        title: '80% — ${ref.tr(t(pt: 'Ruínas', en: 'Ruins', es: 'Ruinas'))}',
        desc: ref.tr(
          t(
            pt: 'Apenas ruínas. Por vezes preservadas (Convento do Carmo).',
            en: 'Only ruins remain. Sometimes preserved (Convento do Carmo).',
            es: 'Solo quedan ruinas. A veces preservadas (Convento do Carmo).',
          ),
        ),
      ),
      _DCardData(
        color: kDestructionColors[5],
        title:
            '100% — ${ref.tr(t(pt: 'Desaparecido', en: 'Vanished', es: 'Desaparecido'))}',
        desc: ref.tr(
          t(
            pt: 'Completamente destruído. Localização conhecida apenas por este panorama.',
            en: 'Completely destroyed. Location known only from this panorama.',
            es: 'Completamente destruido. Ubicación conocida solo por este panorama.',
          ),
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 1.5,
        children: cards
            .map(
              (c) => Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color.fromRGBO(
                    c.color.r.toInt(),
                    c.color.g.toInt(),
                    c.color.b.toInt(),
                    0.04,
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: c.color.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title,
                      style: TextStyle(
                        color: c.color,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Expanded(
                      child: Text(
                        c.desc,
                        style: TextStyle(
                          color: context._textColor,
                          fontSize: 8,
                          height: 1.5,
                        ),
                        overflow: TextOverflow.fade,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _DCardData {
  const _DCardData({
    required this.color,
    required this.title,
    required this.desc,
  });
  final Color color;
  final String title;
  final String desc;
}

// ── Divider ───────────────────────────────────────────────────────────────────

class _LDivider extends StatelessWidget {
  const _LDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, Color(0x1FC9973A), Colors.transparent],
        ),
      ),
    );
  }
}

// ── Type grid ─────────────────────────────────────────────────────────────────

/// Horizontal scrollable row of 8 type circles, one per [POIType].
/// Each circle uses the pure, opaque [accentColor] as fill — no dark background,
/// no border (the coloured border on the AR marker indicates destruction level,
/// not type; it has no place here in the static legend).
class _TypeGrid extends StatelessWidget {
  const _TypeGrid({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: POIType.values.map((type) {
            final name = ref.tr(
              t(pt: type.namePt, en: type.nameEn, es: type.nameEs),
            );
            return _TypeCell(type: type, name: name);
          }).toList(),
        ),
      ),
    );
  }
}

class _TypeCell extends StatelessWidget {
  const _TypeCell({required this.type, required this.name});
  final POIType type;
  final String name;

  @override
  Widget build(BuildContext context) {
    final Color accent = type.accentColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 36dp circle — pure opaque accent fill, NO border.
          // The destruction-level border is only on the live AR marker.
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent, // vivid, opaque, fully saturated
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.35),
                  blurRadius: 6,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: ARPOIMarkerIcon(
                iconKey: type.iconKey,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: 46,
            child: Text(
              name,
              style: TextStyle(
                color: accent,
                fontSize: 7.5,
                letterSpacing: 0.2,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Expandable type details ────────────────────────────────────────────────────

class _TypeDetails extends StatelessWidget {
  const _TypeDetails({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        children: POIType.values.map((type) {
          return _CatBlock(type: type, ref: ref);
        }).toList(),
      ),
    );
  }
}

class _CatBlock extends StatelessWidget {
  const _CatBlock({required this.type, required this.ref});
  final POIType type;
  final WidgetRef ref;

  List<_SubtypeData> _subtypes() {
    switch (type) {
      case POIType.religious:
        return [
          _SubtypeData(
            name: ref.tr(t(pt: 'Igreja', en: 'Church', es: 'Iglesia')),
            desc: ref.tr(
              t(
                pt: 'Igrejas paroquiais, catedrais. Da Sé de Lisboa às capelas ribeirinhas. Tipo dominante no panorama.',
                en: 'Parish churches, cathedrals. From Sé de Lisboa to riverside chapels. Dominant type in the panorama.',
                es: 'Iglesias parroquiales, catedrales. De la Sé de Lisboa a las capillas ribereñas. Tipo dominante en el panorama.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Convento / Mosteiro',
                en: 'Convent / Monastery',
                es: 'Convento / Monasterio',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Jerónimos, Carmo (ruína preservada), Santos, São Francisco, Trindade.',
                en: 'Jerónimos, Carmo (famous ruin preserved), Santos, São Francisco, Trindade.',
                es: 'Jerónimos, Carmo (famosa ruina preservada), Santos, São Francisco, Trindade.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Capela / Ermida',
                en: 'Chapel / Hermitage',
                es: 'Capilla / Ermita',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Pequenas capelas ribeirinhas, oratórios de beira de estrada. Muitas desapareceram após 1755.',
                en: 'Small riverside chapels, roadside shrines. Many vanished completely after 1755.',
                es: 'Pequeñas capillas ribereñas, santuarios de borde de camino. Muchas desaparecieron después de 1755.',
              ),
            ),
          ),
        ];
      case POIType.royal:
        return [
          _SubtypeData(
            name: ref.tr(
              t(pt: 'Palácio Real', en: 'Royal Palace', es: 'Palacio Real'),
            ),
            desc: ref.tr(
              t(
                pt: 'Paço da Ribeira (destruído em 1755), Palácio de Belém. Centro político e simbólico de Portugal.',
                en: 'Paço da Ribeira (destroyed 1755), Palácio de Belém. Political and symbolic centre of Portugal.',
                es: 'Paço da Ribeira (destruido en 1755), Palácio de Belém. Centro político y simbólico de Portugal.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Palácio / Quinta Nobre',
                en: 'Noble Palace / Quinta',
                es: 'Palacio / Quinta Noble',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Propriedades aristocráticas, especialmente densas em Alcântara e na frente ribeirinha de Belém.',
                en: 'Aristocratic estates, especially dense in Alcântara and Belém riverfront. Many rebuilt after earthquake.',
                es: 'Haciendas aristocráticas, especialmente densas en Alcántara y la orilla de Belém.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Jardim / Quinta Nobre',
                en: 'Noble Garden / Estate',
                es: 'Jardín / Hacienda Noble',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Jardins formais das quintas. Alguns ainda existem, muitos foram pavimentados na reconstrução.',
                en: 'Formal gardens attached to quintas. Some still exist, many paved over in reconstruction.',
                es: 'Jardines formales de las quintas. Algunos aún existen, muchos pavimentados en la reconstrucción.',
              ),
            ),
          ),
        ];
      case POIType.military:
        return [
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Torre / Torre Fortificada',
                en: 'Tower / Fortified tower',
                es: 'Torre / Torre Fortificada',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Torre de Belém, torres de vigia, torres de porta das antigas muralhas Fernandinas.',
                en: 'Torre de Belém, watch towers, gate towers of old Fernandine walls.',
                es: 'Torre de Belém, torres de vigilancia, torres de puerta de las antiguas murallas fernandinas.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Castelo / Cidadela',
                en: 'Castle / Citadel',
                es: 'Castillo / Ciudadela',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Castelo de São Jorge (sobreviveu), pequenas fortificações no cimo de colinas.',
                en: 'Castelo de São Jorge (survived), smaller hilltop fortifications.',
                es: 'Castelo de São Jorge (sobrevivió), pequeñas fortificaciones en la cima de las colinas.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Forte / Bateria Costeira',
                en: 'Fort / Coastal battery',
                es: 'Fuerte / Batería Costera',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Fortes defensivos do Rio Tejo. Alguns submersos após 1755 por tsunami/assoreamento.',
                en: 'Tejo river defensive forts. Some submerged post-1755 by tsunami/silting.',
                es: 'Fuertes defensivos del río Tejo. Algunos sumergidos después de 1755 por tsunami/sedimentación.',
              ),
            ),
          ),
        ];
      case POIType.civic:
        return [
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Quarteirão Residencial',
                en: 'Residential block',
                es: 'Bloque Residencial',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Habitação medieval densa. Alfama, Mouraria. Baixa inteiramente destruída e reconstruída em grelha.',
                en: 'Dense medieval housing. Alfama, Mouraria. Lower city (Baixa) entirely destroyed and rebuilt on grid.',
                es: 'Vivienda medieval densa. Alfama, Mouraria. La Baixa fue destruida y reconstruida en cuadrícula.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(pt: 'Praça / Largo', en: 'Square / Praça', es: 'Plaza / Largo'),
            ),
            desc: ref.tr(
              t(
                pt: 'Terreiro do Paço, Rossio, praças de bairro. Coração da vida cívica.',
                en: 'Terreiro do Paço, Rossio, smaller neighbourhood squares. Heart of civic life.',
                es: 'Terreiro do Paço, Rossio, plazas de barrio. Corazón de la vida cívica.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Hospital / Albergue',
                en: 'Hospital / Almshouse',
                es: 'Hospital / Asilo',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Hospital de Todos-os-Santos (destruído). Instituições de assistência social de Lisboa setecentista.',
                en: 'Todos-os-Santos hospital (destroyed). Welfare institutions of 18th-century Lisbon.',
                es: 'Hospital de Todos-os-Santos (destruido). Instituciones de bienestar social de Lisboa en el siglo XVIII.',
              ),
            ),
          ),
        ];
      case POIType.maritime:
        return [
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Cais / Doca',
                en: 'Quay / Landing dock',
                es: 'Muelle / Embarcadero',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Zona do Cais do Sodré, frente ribeirinha do Terreiro do Paço. Porta para a Era dos Descobrimentos.',
                en: 'Cais do Sodré area, Terreiro do Paço waterfront. Gateway for the Age of Discovery.',
                es: 'Zona del Cais do Sodré, paseo marítimo del Terreiro do Paço. Puerta a la Era de los Descubrimientos.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Estaleiro / Arsenal',
                en: 'Shipyard / Arsenal',
                es: 'Astillero / Arsenal',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Estaleiros navais de Alcântara e Ribeira. Infraestrutura crítica para o Império Português.',
                en: 'Naval yards at Alcântara and Ribeira. Critical infrastructure for Portuguese empire.',
                es: 'Astilleros navales de Alcántara y Ribeira. Infraestructura crítica para el Imperio Portugués.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Aldeia Piscatória / Praia',
                en: 'Fishing village / Beach',
                es: 'Aldea Pescadora / Playa',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Praia de Belém, pequenas comunidades piscatórias. Amplamente desaparecidas após o tsunami de 1755.',
                en: 'Praia de Belém, small fishing communities. Largely vanished after 1755 tsunami.',
                es: 'Praia de Belém, pequeñas comunidades pesqueras. Desaparecidas en gran medida tras el tsunami de 1755.',
              ),
            ),
          ),
        ];
      case POIType.infrastructure:
        return [
          _SubtypeData(
            name: ref.tr(t(pt: 'Ponte', en: 'Bridge', es: 'Puente')),
            desc: ref.tr(
              t(
                pt: 'Ponte romana de Alcântara (claramente visível no panorama). Pequenas passagens ao longo da cidade.',
                en: 'Roman bridge of Alcântara (visible clearly in panorama). Smaller creek crossings throughout city.',
                es: 'Puente romano de Alcántara (claramente visible en el panorama). Cruces menores por toda la ciudad.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Porta da Cidade',
                en: 'City Gate',
                es: 'Puerta de la Ciudad',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Portas da muralha Fernandina medieval. Todas destruídas após 1755; a própria muralha demolida.',
                en: 'Medieval Fernandine wall gates. All destroyed after 1755; the wall itself demolished in reconstruction.',
                es: 'Puertas de la muralla fernandina medieval. Todas destruidas después de 1755; la muralla demolida.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Fonte / Moinho',
                en: 'Fountain / Mill',
                es: 'Fuente / Molino',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Fonte de Neptuno no Terreiro do Paço. Moinhos de maré de Alcântara. Fornos de cerâmica do Mocambo.',
                en: 'Neptune fountain at Terreiro do Paço. Tidal mills of Alcântara. Pottery kilns of Mocambo.',
                es: 'Fuente de Neptuno en el Terreiro do Paço. Molinos de marea de Alcántara. Hornos de Mocambo.',
              ),
            ),
          ),
        ];
      case POIType.landscape:
        return [
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Colina / Miradouro',
                en: 'Hill / Viewpoint',
                es: 'Colina / Mirador',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'As sete colinas de Lisboa. Colina do Castelo, Santa Catarina, Chiado. Definem a silhueta da cidade.',
                en: 'Seven hills of Lisbon. Colina do Castelo, Santa Catarina, Chiado hilltop. Shape the city\'s silhouette.',
                es: 'Las siete colinas de Lisboa. Colina do Castelo, Santa Catarina, Chiado. Dan forma a la silueta de la ciudad.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Ribeira / Curso de Água',
                en: 'Stream / Ribeira',
                es: 'Arroyo / Ribeira',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Ribeira de Alcântara, agora subterrânea. Vales e cursos de água visíveis na topografia do panorama.',
                en: 'Ribeira de Alcântara, now underground. Valleys and watercourses visible in panorama topography.',
                es: 'Ribeira de Alcântara, ahora subterránea. Valles y cursos de agua visibles en la topografía del panorama.',
              ),
            ),
          ),
        ];
      case POIType.commerce:
        return [
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Mercado / Casa de Mercador',
                en: 'Market / Merchant house',
                es: 'Mercado / Casa de Comerciante',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Tendas ribeirinhas, armazéns. Casa da Índia — centro das especiarias do Oriente.',
                en: 'Riverside market stalls, warehouses. Casa da Índia — hub for spices from the Orient.',
                es: 'Puestos de mercado ribereños, almacenes. Casa da Índia — centro de especias de Oriente.',
              ),
            ),
          ),
          _SubtypeData(
            name: ref.tr(
              t(
                pt: 'Oficina / Manufatura',
                en: 'Workshop / Manufactory',
                es: 'Taller / Manufactura',
              ),
            ),
            desc: ref.tr(
              t(
                pt: 'Oficinas de cerâmica do Mocambo — visíveis pelas chaminés. Produziram os azulejos deste panorama.',
                en: 'Pottery workshops of Mocambo — visible by chimneys. Produced the azulejo tiles seen in this panorama.',
                es: 'Talleres de cerámica de Mocambo — visibles por las chimeneas. Produjeron los azulejos de este panorama.',
              ),
            ),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color typeColor = type.legendColor;
    final String typeName = ref.tr(
      t(pt: type.namePt, en: type.nameEn, es: type.nameEs),
    );
    final subtypes = _subtypes();
    final count = type.poiCount;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Row(
              children: [
                // Large dot
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: typeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                // Small icon
                Opacity(
                  opacity: 0.6,
                  child: ARPOIMarkerIcon(
                    iconKey: type.iconKey,
                    color: typeColor,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    typeName.toUpperCase(),
                    style: TextStyle(
                      color: typeColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Text(
                  count,
                  style: TextStyle(color: context._midColor, fontSize: 8.5),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: context._isDark
                ? const Color(0x0DFFFFFF)
                : const Color(0x15000000),
          ),
          // Sub-types
          ...subtypes
              .expand((sub) sync* {
                yield _SubRow(name: sub.name, desc: sub.desc);
                yield Divider(
                  height: 1,
                  thickness: 1,
                  color: context._isDark
                      ? const Color(0x0AFFFFFF)
                      : const Color(0x12000000),
                );
              })
              .take(subtypes.length * 2 - 1),
        ],
      ),
    );
  }
}

class _SubtypeData {
  const _SubtypeData({required this.name, required this.desc});
  final String name;
  final String desc;
}

class _SubRow extends StatelessWidget {
  const _SubRow({required this.name, required this.desc});
  final String name;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '•',
                style: TextStyle(
                  color: context._midColor.withValues(alpha: 0.5),
                  fontSize: 11,
                  height: 1,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                name,
                style: TextStyle(color: context._midColor, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              desc,
              style: TextStyle(
                color: context._textColor,
                fontSize: 8,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Circle border painter (for spectrum circles) ───────────────────────────────

class _CircleBorderPainter extends CustomPainter {
  const _CircleBorderPainter({required this.color, required this.borderStyle});
  final Color color;
  final _BorderStyle borderStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const double borderWidth = 2.5;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeCap = StrokeCap.round;

    final radius = (size.width - borderWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);

    if (borderStyle == _BorderStyle.solid) {
      canvas.drawCircle(center, radius, paint);
      return;
    }

    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    _drawDashed(canvas, path, paint, _pattern(borderStyle));
  }

  static List<double> _pattern(_BorderStyle style) {
    switch (style) {
      case _BorderStyle.solid:
        return [];
      case _BorderStyle.longDash:
        return [8.0, 4.0];
      case _BorderStyle.shortDash:
        return [4.0, 4.0];
      case _BorderStyle.dots:
        return [2.0, 4.0];
    }
  }

  static void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    List<double> pattern,
  ) {
    final metrics = path.computeMetrics();
    final double on = pattern[0];
    final double off = pattern[1];
    for (final metric in metrics) {
      double dist = 0.0;
      bool draw = true;
      while (dist < metric.length) {
        final double len = draw ? on : off;
        final double end = (dist + len).clamp(0.0, metric.length);
        if (draw) canvas.drawPath(metric.extractPath(dist, end), paint);
        dist = end;
        if (dist >= metric.length) break;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(_CircleBorderPainter old) =>
      old.color != color || old.borderStyle != borderStyle;
}

// ── Dash line painter (for border style legend) ────────────────────────────────

class _DashLinePainter extends CustomPainter {
  const _DashLinePainter({required this.color, required this.borderStyle});
  final Color color;
  final _BorderStyle borderStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;

    if (borderStyle == _BorderStyle.solid) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
      return;
    }

    final pattern = _pattern(borderStyle);
    double x = 0.0;
    bool draw = true;
    while (x < size.width) {
      final double len = draw ? pattern[0] : pattern[1];
      if (draw) {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset((x + len).clamp(0.0, size.width), size.height / 2),
          paint,
        );
      }
      x += len;
      draw = !draw;
    }
  }

  static List<double> _pattern(_BorderStyle style) {
    switch (style) {
      case _BorderStyle.solid:
        return [];
      case _BorderStyle.longDash:
        return [5.0, 4.0];
      case _BorderStyle.shortDash:
        return [3.0, 3.0];
      case _BorderStyle.dots:
        return [2.0, 3.0];
    }
  }

  @override
  bool shouldRepaint(_DashLinePainter old) =>
      old.color != color || old.borderStyle != borderStyle;
}

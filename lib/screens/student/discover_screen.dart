import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'coach_profile_screen.dart';
import 'filters_sheet.dart';
import 'match_screen.dart';

/// Descubrir: pila de tarjetas con swipe. Derecha = Me interesa, izquierda = Pasar,
/// arriba = Super interés. Cada 7 coaches aparece una tarjeta de publicidad.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
  Animation<Offset>? _tween;
  Offset _offset = Offset.zero;
  Size _cardSize = const Size(358, 560);
  bool _busy = false;
  bool _loading = true;
  int _photo = 0;
  int _tutorialStep = 1;

  // Anuncio
  Timer? _adTimer;
  String? _adId;
  int _adElapsed = 0;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() => setState(() => _offset = _tween!.value));
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    _adTimer?.cancel();
    super.dispose();
  }

  double get _threshold => _cardSize.width * 0.35;

  void _syncAdTimer(Ad? ad) {
    if (ad?.id == _adId) return;
    _adTimer?.cancel();
    _adId = ad?.id;
    _adElapsed = 0;
    if (ad != null) {
      _adTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _adElapsed++);
        if (_adElapsed >= 3) t.cancel();
      });
    }
  }

  Future<void> _animateTo(Offset target, {Duration d = const Duration(milliseconds: 250), Curve curve = Curves.easeIn}) async {
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _offset = target);
      return;
    }
    _anim.duration = d;
    _tween = Tween(begin: _offset, end: target).animate(CurvedAnimation(parent: _anim, curve: curve));
    await _anim.forward(from: 0);
  }

  Future<void> _decide(FeedItem item, {SwipeTipo? tipo, int dir = 1}) async {
    if (_busy) return;
    final s = AppScope.read(context);
    if (tipo == SwipeTipo.superLike && s.superUsadoHoy) {
      showToast(context, 'Ya usaste tu Super interés de hoy');
      return _animateTo(Offset.zero, d: const Duration(milliseconds: 400), curve: Curves.elasticOut);
    }
    _busy = true;
    final w = _cardSize.width * 1.6;
    final target = switch (tipo) {
      SwipeTipo.like => Offset(w, _offset.dy),
      SwipeTipo.pass => Offset(-w, _offset.dy),
      SwipeTipo.superLike => Offset(0, -_cardSize.height * 1.6),
      null => Offset(w * dir, _offset.dy),
    };
    await _animateTo(target);
    if (!mounted) return;
    String? match;
    if (item.isAd) {
      s.cerrarAnuncio();
    } else {
      match = s.swipe(item.coach!, tipo!);
    }
    setState(() {
      _offset = Offset.zero;
      _photo = 0;
      _busy = false;
    });
    if (!mounted) return;
    if (match != null) {
      push(context, MatchScreen(coachId: match));
    } else if (tipo == SwipeTipo.like) {
      showToast(context, 'Guardado en Favoritos. Le avisamos al coach.');
    } else if (tipo == SwipeTipo.superLike) {
      showToast(context, 'Super interés enviado');
    }
  }

  void _onPanEnd(FeedItem item) {
    final dx = _offset.dx, dy = _offset.dy;
    if (item.isAd) {
      if (dx.abs() > _threshold) {
        _decide(item, dir: dx.sign.toInt());
      } else {
        _animateTo(Offset.zero, d: const Duration(milliseconds: 400), curve: Curves.elasticOut);
      }
      return;
    }
    if (dx > _threshold) {
      _decide(item, tipo: SwipeTipo.like);
    } else if (dx < -_threshold) {
      _decide(item, tipo: SwipeTipo.pass);
    } else if (dy < -140) {
      _decide(item, tipo: SwipeTipo.superLike);
    } else {
      _animateTo(Offset.zero, d: const Duration(milliseconds: 400), curve: Curves.elasticOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final (top, next) = s.pila;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncAdTimer(top?.ad);
    });
    final isAd = top?.isAd ?? false;

    return Stack(children: [
      Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Row(children: [
            const Wordmark(),
            const Spacer(),
            Stack(clipBehavior: Clip.none, children: [
              _IconSquare(
                icon: Icons.tune,
                tooltip: s.filtros.activos ? 'Filtros (activos)' : 'Filtros',
                onTap: () => showFiltersSheet(context),
              ),
              if (s.filtros.activos)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(color: AppColors.lima, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                  ),
                ),
            ]),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(builder: (context, c) {
              _cardSize = Size(c.maxWidth, c.maxHeight);
              if (_loading) return const _Skeleton();
              if (top == null) return _EmptyFeed(s: s);
              return Stack(clipBehavior: Clip.none, children: [
                if (next?.coach != null)
                  Positioned.fill(
                    child: Transform.translate(
                      offset: const Offset(0, 12),
                      child: Transform.scale(
                        scale: 0.95,
                        child: PhotoPlaceholder(initials: next!.coach!.iniciales, radius: 28, color: const Color(0xFF2A3F5E)),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: GestureDetector(
                    onPanUpdate: _busy ? null : (d) => setState(() => _offset += d.delta),
                    onPanEnd: _busy ? null : (_) => _onPanEnd(top),
                    child: Transform.translate(
                      offset: _offset,
                      child: Transform.rotate(
                        angle: (_offset.dx / 18) * math.pi / 180,
                        child: isAd
                            ? _AdCard(
                                ad: top.ad!,
                                elapsed: _adElapsed,
                                onSkip: () => _decide(top),
                                onCta: () {
                                  s.cerrarAnuncio(clic: true);
                                  showToast(context, 'Se abre el sitio del anunciante en el navegador interno');
                                },
                              )
                            : _CoachCard(
                                item: top,
                                photo: _photo,
                                likeOpacity: (_offset.dx / _threshold).clamp(0, 1).toDouble(),
                                passOpacity: (-_offset.dx / _threshold).clamp(0, 1).toDouble(),
                                superOpacity: s.superUsadoHoy ? 0 : (-_offset.dy / 140 - _offset.dx.abs() / 200).clamp(0, 1).toDouble(),
                                onPhoto: (d) => setState(() => _photo = (_photo + d).clamp(0, top.coach!.fotos - 1)),
                                onOpen: () => push(context, CoachProfileScreen(coachId: top.coach!.id)),
                              ),
                      ),
                    ),
                  ),
                ),
              ]);
            }),
          ),
        ),
        SizedBox(
          height: 104,
          child: Center(
            child: isAd
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: PrimaryButton(label: 'Continuar', dark: true, onPressed: () => _decide(top!)),
                  )
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _RoundAction(
                      size: 48,
                      icon: Icons.undo,
                      tooltip: 'Deshacer (1 por sesión)',
                      bg: AppColors.gris,
                      onTap: s.puedeDeshacer && !_loading ? () {
                        s.deshacer();
                        showToast(context, 'Deshiciste el último swipe');
                      } : null,
                    ),
                    const SizedBox(width: 16),
                    _RoundAction(
                      size: 68,
                      icon: Icons.close,
                      tooltip: 'Pasar',
                      bg: AppColors.blanco,
                      border: true,
                      onTap: top == null || _loading ? null : () => _decide(top, tipo: SwipeTipo.pass),
                    ),
                    const SizedBox(width: 16),
                    _RoundAction(
                      size: 52,
                      icon: Icons.star_border,
                      tooltip: 'Super interés (1 por día)',
                      bg: AppColors.cian,
                      onTap: top == null || _loading || s.superUsadoHoy ? null : () => _decide(top, tipo: SwipeTipo.superLike),
                    ),
                    const SizedBox(width: 16),
                    _RoundAction(
                      size: 68,
                      icon: Icons.favorite,
                      tooltip: 'Me interesa',
                      bg: AppColors.lima,
                      onTap: top == null || _loading ? null : () => _decide(top, tipo: SwipeTipo.like),
                    ),
                  ]),
          ),
        ),
      ]),
      if (!s.tutorialVisto && !_loading && top != null) _tutorial(s),
    ]);
  }

  Widget _tutorial(AppState s) {
    const pasos = [
      (Icons.favorite, AppColors.lima, 'Desliza a la derecha', 'Si te interesa un coach. Lo guardamos en Favoritos y le avisamos.'),
      (Icons.close, AppColors.gris, 'Desliza a la izquierda', 'Para pasar al siguiente. Podrás revisarlos después.'),
      (Icons.star, AppColors.cian, 'Desliza hacia arriba', 'Para un Super interés: el coach te verá primero. Tienes 1 por día.'),
    ];
    final (icon, color, title, text) = pasos[_tutorialStep - 1];
    void close() {
      s.tutorialVisto = true;
      s.touch();
    }

    return Positioned.fill(
      child: Container(
        color: AppColors.navy.withValues(alpha: 0.5),
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 56, height: 56, decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: Icon(icon, color: AppColors.navy)),
            const SizedBox(height: 12),
            Text('$_tutorialStep de 3', style: const TextStyle(fontSize: 12, color: AppColors.grisAzul)),
            const SizedBox(height: 6),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grisAzul)),
            const SizedBox(height: 16),
            PrimaryButton(
              label: _tutorialStep == 3 ? 'Entendido' : 'Siguiente',
              onPressed: () => _tutorialStep == 3 ? close() : setState(() => _tutorialStep++),
            ),
            TextButton(onPressed: close, child: const Text('Saltar', style: TextStyle(color: AppColors.navy))),
          ]),
        ),
      ),
    );
  }
}

class _IconSquare extends StatelessWidget {
  const _IconSquare({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.blanco,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.gris)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 20, color: AppColors.navy)),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.size, required this.icon, required this.tooltip, required this.bg, this.onTap, this.border = false});
  final double size;
  final IconData icon;
  final String tooltip;
  final Color bg;
  final VoidCallback? onTap;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Material(
          color: bg,
          shape: CircleBorder(side: border ? const BorderSide(color: AppColors.gris) : BorderSide.none),
          elevation: size > 60 ? 2 : 0,
          shadowColor: const Color(0x220B1F3A),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: size, height: size, child: Icon(icon, size: size * 0.42, color: AppColors.navy)),
          ),
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp(this.text, this.color, this.angle, this.opacity);
  final String text;
  final Color color;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: angle * math.pi / 180,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: Text(text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.navy)),
          ),
        ),
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.item,
    required this.photo,
    required this.likeOpacity,
    required this.passOpacity,
    required this.superOpacity,
    required this.onPhoto,
    required this.onOpen,
  });
  final FeedItem item;
  final int photo;
  final double likeOpacity, passOpacity, superOpacity;
  final ValueChanged<int> onPhoto;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = item.coach!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x330B1F3A), blurRadius: 34, offset: Offset(0, 14))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(children: [
          Positioned.fill(child: PhotoPlaceholder(initials: c.iniciales, label: 'FOTO ${photo + 1} DE ${c.fotos}')),
          // Indicadores del carrusel
          Positioned(
            top: 10,
            left: 14,
            right: 14,
            child: Row(children: [
              for (var k = 0; k < c.fotos; k++)
                Expanded(
                  child: Container(
                    height: 3,
                    margin: EdgeInsets.only(right: k < c.fotos - 1 ? 4 : 0),
                    decoration: BoxDecoration(
                      color: k == photo ? Colors.white : Colors.white.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ]),
          ),
          // Toques en los lados para cambiar foto; en el centro abre el perfil.
          Positioned.fill(
            child: Row(children: [
              Expanded(flex: 35, child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => onPhoto(-1))),
              Expanded(flex: 30, child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: onOpen)),
              Expanded(flex: 35, child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => onPhoto(1))),
            ]),
          ),
          Positioned(top: 26, left: 16, child: Tag('${item.compat!.pct}% compatible', color: AppColors.lima)),
          Positioned(top: 84, left: 22, child: _Stamp('ME INTERESA', AppColors.lima, -12, likeOpacity)),
          Positioned(top: 84, right: 22, child: _Stamp('PASAR', AppColors.gris, 12, passOpacity)),
          Positioned(top: 190, left: 0, right: 0, child: Center(child: _Stamp('SUPER INTERÉS', AppColors.cian, 0, superOpacity))),
          // Información inferior
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: onOpen,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 72, 20, 22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xF70B1F3A), Color(0xD10B1F3A), Color(0x000B1F3A)],
                    stops: [0, 0.55, 1],
                  ),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (var k = 0; k < math.min(3, c.especialidades.length); k++)
                      k == 0
                          ? Tag(c.especialidades[k], color: AppColors.lima)
                          : Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
                              ),
                              child: Text(c.especialidades[k], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                            ),
                  ]),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Flexible(
                            child: Text(c.nombre,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: Colors.white)),
                          ),
                          if (c.verificado) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(color: AppColors.cian, shape: BoxShape.circle),
                              child: const Icon(Icons.check, size: 13, color: AppColors.navy, semanticLabel: 'Verificado'),
                            ),
                          ],
                        ]),
                        const SizedBox(height: 4),
                        Text('${c.experiencia} años de experiencia · ${c.ciudad} · ${c.distancia}',
                            style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.86))),
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.star, size: 16, color: AppColors.lima),
                          const SizedBox(width: 4),
                          Text(c.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(' (${c.nResenas})', style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14)),
                          Text('  ·  desde ', style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14)),
                          Text('\$${c.precioDesde}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                          const Text(' / mes', style: TextStyle(color: Colors.white, fontSize: 14)),
                        ]),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Tooltip(
                      message: 'Ver perfil completo',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onOpen,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.16),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                          ),
                          child: const Icon(Icons.info_outline, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _AdCard extends StatelessWidget {
  const _AdCard({required this.ad, required this.elapsed, required this.onSkip, required this.onCta});
  final Ad ad;
  final int elapsed;
  final VoidCallback onSkip;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    final left = 3 - elapsed;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.blanco,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.gris),
        boxShadow: const [BoxShadow(color: Color(0x330B1F3A), blurRadius: 34, offset: Offset(0, 14))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Expanded(
          flex: 62,
          child: Stack(children: [
            Positioned.fill(child: PhotoPlaceholder(label: ad.esVideo ? 'VIDEO DEL ANUNCIANTE · 15 s' : 'IMAGEN DEL ANUNCIANTE', color: AppColors.grisAzul)),
            const Positioned(top: 16, left: 16, child: Tag('Publicidad', color: AppColors.blanco)),
            if (ad.esVideo)
              Positioned(
                bottom: 14,
                left: 16,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.55), shape: BoxShape.circle),
                  child: const Icon(Icons.volume_off, size: 16, color: Colors.white, semanticLabel: 'Sin sonido'),
                ),
              ),
            Positioned(
              top: 12,
              right: 12,
              child: left > 0
                  ? Semantics(
                      label: 'Puedes omitir en $left segundos',
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(alignment: Alignment.center, children: [
                          Container(decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.6), shape: BoxShape.circle)),
                          CircularProgressIndicator(value: 1 - elapsed / 3, strokeWidth: 3, color: Colors.white, backgroundColor: Colors.white24),
                          Text('$left', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    )
                  : FilledButton(
                      onPressed: onSkip,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy.withValues(alpha: 0.75),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(44, 36),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Omitir'),
                    ),
            ),
          ]),
        ),
        Expanded(
          flex: 38,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ad.anunciante, style: const TextStyle(fontSize: 12, color: AppColors.grisAzul, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(ad.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
              const SizedBox(height: 4),
              Expanded(child: Text(ad.texto, overflow: TextOverflow.fade, style: const TextStyle(color: AppColors.grisAzul, height: 1.4))),
              PrimaryButton(label: ad.cta, onPressed: onCta),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Skeleton extends StatefulWidget {
  const _Skeleton();

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando coaches',
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * _c.value - 1, 0),
              end: Alignment(1 + 2 * _c.value - 1, 0),
              colors: const [AppColors.gris, Color(0xFFF2F4F8), AppColors.gris],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({required this.s});
  final AppState s;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.gris, borderRadius: BorderRadius.circular(28)),
      child: EmptyState(
        icon: Icons.search,
        title: 'Ya viste todos los coaches de tu zona',
        message: 'Amplía la distancia o vuelve a mirar a los que pasaste.',
        action: Column(children: [
          PrimaryButton(label: 'Ampliar distancia', onPressed: s.ampliarBusqueda),
          const SizedBox(height: 10),
          SecondaryButton(label: 'Revisar los que pasaste', onPressed: s.passes.isEmpty ? null : s.revisarPasados),
        ]),
      ),
    );
  }
}

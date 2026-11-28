import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/repository.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';
import 'plan_detail_screen.dart';

/// Perfil completo del coach. Con [preview] se usa desde el editor del coach ("Ver como estudiante").
class CoachProfileScreen extends StatefulWidget {
  const CoachProfileScreen({super.key, required this.coachId, this.preview = false});
  final String coachId;
  final bool preview;

  @override
  State<CoachProfileScreen> createState() => _CoachProfileScreenState();
}

class _CoachProfileScreenState extends State<CoachProfileScreen> {
  int _photo = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = s.repo.coach(widget.coachId);
    final compat = calcularCompatibilidad(c, s.prefs);
    final planes = widget.preview ? s.coachPlanes.where((p) => p.activo).toList() : s.repo.planesDe(c.id);
    final reviews = s.repo.resenasDe(c.id);
    final fav = s.esFavorito(c.id);
    final canChat = s.puedeEscribir(c.id);

    return Scaffold(
      body: Stack(children: [
        CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: Stack(children: [
                PageView.builder(
                  itemCount: c.fotos,
                  onPageChanged: (i) => setState(() => _photo = i),
                  itemBuilder: (_, i) => PhotoPlaceholder(initials: c.iniciales, label: 'FOTO ${i + 1}'),
                ),
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 8,
                  left: 16,
                  right: 16,
                  child: Column(children: [
                    Row(children: [
                      for (var k = 0; k < c.fotos; k++)
                        Expanded(
                          child: Container(
                            height: 3,
                            margin: EdgeInsets.only(right: k < c.fotos - 1 ? 4 : 0),
                            decoration: BoxDecoration(
                              color: k == _photo ? Colors.white : Colors.white.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      _WhiteSquare(icon: Icons.arrow_back, tooltip: 'Volver', onTap: () => Navigator.pop(context)),
                      const Spacer(),
                      _WhiteSquare(icon: Icons.ios_share, tooltip: 'Compartir', onTap: () => showToast(context, 'Enlace del perfil copiado')),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: 'Más opciones',
                        onSelected: (v) => showToast(context, v == 'r' ? 'Reporte enviado. Lo revisaremos.' : 'Bloqueaste a ${c.nombre}'),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'r', child: Text('Reportar perfil')),
                          PopupMenuItem(value: 'b', child: Text('Bloquear')),
                        ],
                        child: const _WhiteSquare(icon: Icons.more_horiz, tooltip: 'Más opciones'),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
            sliver: SliverList.list(children: [
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 6, children: [
                Text(c.nombre, style: Theme.of(context).textTheme.headlineMedium),
                if (c.verificado) const Tag('Verificado', color: AppColors.cian, icon: Icons.verified_outlined),
              ]),
              const SizedBox(height: 4),
              Text('${c.ciudad} · ${c.experiencia} años de experiencia', style: const TextStyle(color: AppColors.grisAzul, fontSize: 15)),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.star, size: 18, color: AppColors.lima),
                const SizedBox(width: 4),
                Text(c.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(width: 6),
                Text('${c.nResenas} reseñas', style: const TextStyle(color: AppColors.grisAzul)),
              ]),
              const SizedBox(height: 20),
              if (!widget.preview) ...[
                AppCard(
                  color: AppColors.limaSuave,
                  borderColor: const Color(0xFFDDF3A8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tag('${compat.pct}% compatible', color: AppColors.lima),
                    const SizedBox(height: 10),
                    for (final r in compat.razones)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [const Icon(Icons.check, size: 18), const SizedBox(width: 8), Expanded(child: Text(r))]),
                      ),
                  ]),
                ),
                const SizedBox(height: 24),
              ],
              const SectionTitle('Sobre mí'),
              const SizedBox(height: 8),
              Text(c.bio, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 24),
              const SectionTitle('Especialidades'),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final e in c.especialidades) SelectChip(label: e, selected: false)]),
              const SizedBox(height: 24),
              const SectionTitle('Certificaciones'),
              const SizedBox(height: 10),
              for (final cert in c.certificaciones)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.workspace_premium_outlined, color: AppColors.navy),
                  title: Text(cert.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('${cert.institucion} · ${cert.anio}'),
                ),
              Text('Idiomas: ${c.idiomas.join(', ')}', style: const TextStyle(fontSize: 13, color: AppColors.grisAzul)),
              const SizedBox(height: 24),
              const SectionTitle('Modalidad y ubicación'),
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerLeft, child: Tag(c.modalidad.label, color: AppColors.navy, textColor: Colors.white)),
              if (c.modalidad != Modalidad.online) ...[
                const SizedBox(height: 10),
                Semantics(
                  label: 'Mapa aproximado de la zona de entrenamiento',
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(color: const Color(0xFFE8EEF5), borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cian.withValues(alpha: 0.25),
                        border: Border.all(color: AppColors.cian, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [const Icon(Icons.place_outlined, size: 18), const SizedBox(width: 4), Text('Zona ${c.zona} · ubicación aproximada')]),
              ],
              const SizedBox(height: 6),
              Text(c.horarios, style: const TextStyle(fontSize: 13, color: AppColors.grisAzul)),
              const SizedBox(height: 24),
              SectionTitle('Planes', trailing: Text('${planes.length} disponibles', style: const TextStyle(fontSize: 12, color: AppColors.grisAzul))),
              const SizedBox(height: 12),
              SizedBox(
                height: 330,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: planes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => PlanCard(plan: planes[i], onOpen: () => push(context, PlanDetailScreen(plan: planes[i], coach: c))),
                ),
              ),
              const SizedBox(height: 8),
              const Text('El pago se acuerda directamente con el coach.', style: TextStyle(fontSize: 13, color: AppColors.grisAzul)),
              const SizedBox(height: 24),
              const SectionTitle('Reseñas'),
              const SizedBox(height: 12),
              Row(children: [
                Column(children: [
                  Text(c.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700)),
                  Text('${c.nResenas} reseñas', style: const TextStyle(fontSize: 12, color: AppColors.grisAzul)),
                ]),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(children: [
                    for (final (st, pct) in const [(5, 0.84), (4, 0.12), (3, 0.03), (2, 0.01), (1, 0.0)])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(children: [
                          SizedBox(width: 12, child: Text('$st', style: const TextStyle(fontSize: 12))),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(value: pct, minHeight: 6, backgroundColor: AppColors.gris, color: AppColors.navy),
                            ),
                          ),
                        ]),
                      ),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              for (final r in reviews) ...[
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(r.autor, style: const TextStyle(fontWeight: FontWeight.w700))),
                      for (var k = 0; k < 5; k++) Icon(k < r.estrellas ? Icons.star : Icons.star_border, size: 14, color: AppColors.navy),
                    ]),
                    const SizedBox(height: 6),
                    Text(r.texto, style: const TextStyle(fontSize: 14, height: 1.45)),
                    if (r.respuesta != null) ...[
                      const SizedBox(height: 6),
                      Text('Respuesta del coach: ${r.respuesta}', style: const TextStyle(fontSize: 13, color: AppColors.grisAzul)),
                    ],
                  ]),
                ),
                const SizedBox(height: 10),
              ],
              SecondaryButton(label: 'Ver todas', onPressed: () => showToast(context, 'Mostrando todas las reseñas')),
              const SizedBox(height: 24),
              const SectionTitle('Resultados'),
              const SizedBox(height: 10),
              const Row(children: [
                Expanded(child: AspectRatio(aspectRatio: 1, child: PhotoPlaceholder(label: 'ANTES / DESPUÉS', radius: 12, fontSize: 0))),
                SizedBox(width: 10),
                Expanded(child: AspectRatio(aspectRatio: 1, child: PhotoPlaceholder(label: 'ANTES / DESPUÉS', radius: 12, fontSize: 0))),
              ]),
              const SizedBox(height: 6),
              const Text('Publicado con consentimiento de sus estudiantes.', style: TextStyle(fontSize: 12, color: AppColors.grisAzul)),
            ]),
          ),
        ]),
        if (!widget.preview)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(color: AppColors.blanco, border: Border(top: BorderSide(color: AppColors.gris))),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Row(children: [
                    SecondaryButton(
                      expand: false,
                      label: fav ? 'Guardado' : 'Guardar',
                      icon: fav ? Icons.favorite : Icons.favorite_border,
                      onPressed: () => s.toggleFavorito(c.id),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: canChat
                          ? PrimaryButton(label: 'Contactar', onPressed: () => push(context, ChatScreen(id: c.id)))
                          : fav
                              ? const PrimaryButton(label: 'Esperando respuesta')
                              : PrimaryButton(
                                  label: 'Me interesa',
                                  onPressed: () {
                                    s.swipe(c, SwipeTipo.like);
                                    showToast(context, 'Le avisamos al coach que te interesa');
                                  },
                                ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _WhiteSquare extends StatelessWidget {
  const _WhiteSquare({required this.icon, required this.tooltip, this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, size: 20, color: AppColors.navy),
    );
    if (onTap == null) return box; // lo maneja el PopupMenuButton
    return Tooltip(message: tooltip, child: InkWell(borderRadius: BorderRadius.circular(12), onTap: onTap, child: box));
  }
}

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.onOpen});
  final Plan plan;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final dark = plan.popular;
    final fg = dark ? Colors.white : AppColors.navy;
    final sub = dark ? Colors.white.withValues(alpha: 0.75) : AppColors.grisAzul;
    return Container(
      width: 270,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? AppColors.navy : AppColors.blanco,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? AppColors.navy : AppColors.gris),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          dark ? const Tag('Más popular', color: AppColors.lima) : Tag(plan.modalidad == Modalidad.online ? 'Online' : 'Presencial'),
          const Spacer(),
          Text('${plan.semanas} sem', style: TextStyle(fontSize: 12, color: sub)),
        ]),
        const SizedBox(height: 10),
        Text(plan.nombre, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: fg)),
        const SizedBox(height: 6),
        Text.rich(TextSpan(children: [
          TextSpan(text: '\$${plan.precio}', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: fg)),
          TextSpan(text: plan.mensual ? ' / mes' : ' total', style: TextStyle(fontSize: 13, color: sub)),
        ])),
        const SizedBox(height: 10),
        for (final x in plan.incluye.take(4))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Icon(Icons.check, size: 16, color: dark ? AppColors.lima : AppColors.navy),
              const SizedBox(width: 6),
              Expanded(child: Text(x, style: TextStyle(fontSize: 13, color: fg))),
            ]),
          ),
        const Spacer(),
        dark ? PrimaryButton(label: 'Ver detalle', onPressed: onOpen) : SecondaryButton(label: 'Ver detalle', onPressed: onOpen),
      ]),
    );
  }
}

import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../student/chat_screen.dart';

class InterestedScreen extends StatefulWidget {
  const InterestedScreen({super.key});

  @override
  State<InterestedScreen> createState() => _InterestedScreenState();
}

class _InterestedScreenState extends State<InterestedScreen> {
  String _filtro = 'todos';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    var list = s.repo.interesados.where((e) => !s.interesadosOcultos.contains(e.id) && !s.interesadosAceptados.contains(e.id)).toList();
    if (_filtro == 'plan') {
      list = list.where((e) => e.planConsultado != null).toList();
    } else if (_filtro != 'todos') {
      list = list.where((e) => e.objetivo == _filtro).toList();
    }
    // El super interés va primero.
    list.sort((a, b) => a.superInteres == b.superInteres ? b.compat.compareTo(a.compat) : (a.superInteres ? -1 : 1));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Text('Interesados', style: Theme.of(context).textTheme.headlineMedium),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
        child: Text('${list.length} estudiantes esperan tu respuesta', style: const TextStyle(color: AppColors.grisAzul, fontSize: 13)),
      ),
      SizedBox(
        height: 48,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4), children: [
          for (final (v, l) in const [
            ('todos', 'Todos'),
            ('plan', 'Consultaron un plan'),
            ('Ganar músculo', 'Ganar músculo'),
            ('Bajar de peso', 'Bajar de peso'),
            ('Fuerza', 'Fuerza'),
          ])
            Padding(padding: const EdgeInsets.only(right: 8), child: SelectChip(label: l, selected: _filtro == v, onTap: () => setState(() => _filtro = v))),
        ]),
      ),
      Expanded(
        child: list.isEmpty
            ? const EmptyState(
                icon: Icons.people_outline,
                title: 'Sin interesados por ahora',
                message: 'Sube al menos 5 fotos entrenando, marca un plan "Más popular" y completa la verificación para recibir más interés.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _StudentCard(e: list[i]),
              ),
      ),
    ]);
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.e});
  final InterestedStudent e;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: e.superInteres ? AppColors.cian : AppColors.gris, width: e.superInteres ? 2 : 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Avatar(e.iniciales, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('${e.nombre}, ${e.edad}', style: const TextStyle(fontWeight: FontWeight.w700)),
                if (e.superInteres) const Tag('Super interés', color: AppColors.cian),
              ]),
              Text('${e.objetivo} · ${e.nivel}', style: const TextStyle(color: AppColors.grisAzul, fontSize: 13)),
            ]),
          ),
          Tag('${e.compat}%', color: AppColors.lima),
        ]),
        const SizedBox(height: 10),
        Text('${e.modalidad} · ${e.presupuesto}/mes · ${e.km != null ? 'a ${e.km} km' : 'Online'}',
            style: const TextStyle(color: AppColors.grisAzul, fontSize: 13)),
        if (e.planConsultado != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.gris, borderRadius: BorderRadius.circular(10)),
            child: Text.rich(TextSpan(children: [
              const TextSpan(text: 'Consultó: '),
              TextSpan(text: e.planConsultado, style: const TextStyle(fontWeight: FontWeight.w700)),
            ]), style: const TextStyle(fontSize: 13)),
          ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: SecondaryButton(label: 'Ver perfil', onPressed: () => showStudentSheet(context, e))),
          const SizedBox(width: 8),
          Expanded(child: SecondaryButton(label: 'Ahora no', onPressed: () => s.ahoraNo(e))),
          const SizedBox(width: 8),
          Expanded(child: PrimaryButton(label: 'Aceptar', onPressed: () => _aceptar(context, s, e))),
        ]),
      ]),
    );
  }
}

void _aceptar(BuildContext context, AppState s, InterestedStudent e) {
  s.aceptar(e);
  push(context, ChatScreen(id: e.id, comoCoach: true));
}

/// Perfil del estudiante en hoja inferior.
Future<void> showStudentSheet(BuildContext context, InterestedStudent e) {
  final s = AppScope.read(context);
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.blanco,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Avatar(e.iniciales, size: 88),
          const SizedBox(height: 10),
          Text('${e.nombre}, ${e.edad}', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Tag('${e.compat}% compatible', color: AppColors.lima),
          const SizedBox(height: 14),
          AppCard(
            child: Column(children: [
              for (final (k, v) in [
                ('Objetivo', e.objetivo),
                ('Nivel', e.nivel),
                ('Modalidad', e.modalidad),
                ('Presupuesto', '${e.presupuesto}/mes'),
                ('Distancia', e.km != null ? '${e.km} km' : 'Online'),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    Expanded(child: Text(k, style: const TextStyle(color: AppColors.grisAzul))),
                    Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          if (s.interesadosAceptados.contains(e.id))
            PrimaryButton(
              label: 'Abrir chat',
              onPressed: () {
                Navigator.pop(sheet);
                push(context, ChatScreen(id: e.id, comoCoach: true));
              },
            )
          else
            Row(children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Ahora no',
                  onPressed: () {
                    s.ahoraNo(e);
                    Navigator.pop(sheet);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Aceptar',
                  onPressed: () {
                    Navigator.pop(sheet);
                    _aceptar(context, s, e);
                  },
                ),
              ),
            ]),
        ]),
      ),
    ),
  );
}

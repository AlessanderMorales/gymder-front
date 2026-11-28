import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'interested_screen.dart';

class PanelScreen extends StatefulWidget {
  const PanelScreen({super.key, required this.onVerInteresados, required this.onEditarPerfil});
  final VoidCallback onVerInteresados;
  final VoidCallback onEditarPerfil;

  @override
  State<PanelScreen> createState() => _PanelScreenState();
}

class _PanelScreenState extends State<PanelScreen> {
  int _rango = 7;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final f = {7: 1.0, 30: 4.1, 90: 11.8}[_rango]!;
    final metricas = [
      ('Visitas al perfil', 184, '+12%'),
      ('Me interesa recibidos', 37, '+8%'),
      ('Matches', 9, '+3%'),
      ('Consultas de planes', 14, '−4%'),
    ];
    const barras = [12, 18, 9, 22, 15, 26, 19];
    final recientes = s.repo.interesados.where((e) => !s.interesadosOcultos.contains(e.id)).take(3).toList();

    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      Text('Hola, ${s.nombre.split(' ').first}', style: const TextStyle(color: AppColors.grisAzul, fontSize: 13)),
      Text('Panel', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      if (!s.coachVisible) ...[
        AppCard(
          color: const Color(0xFFFFF4F4),
          borderColor: const Color(0xFFF4C7C7),
          child: const Text('Tu perfil está oculto (incompleto o pausado) y no aparece en el feed.'),
        ),
        const SizedBox(height: 12),
      ],
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Perfil completo al 80%', style: Theme.of(context).textTheme.titleMedium)),
            const Tag('Pendiente'),
          ]),
          const SizedBox(height: 10),
          const StepProgress(step: 8, total: 10),
          const SizedBox(height: 10),
          for (final t in const ['Sube 2 fotos más', 'Agrega una certificación'])
            InkWell(
              onTap: widget.onEditarPerfil,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [const Icon(Icons.add, size: 18), const SizedBox(width: 6), Text(t)]),
              ),
            ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Perfil visible en el feed', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            value: s.coachVisible,
            onChanged: (v) {
              s.coachVisible = v;
              s.touch();
            },
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Segmented<int>(
        options: const [(7, '7 días'), (30, '30 días'), (90, '90 días')],
        value: _rango,
        onChanged: (v) => setState(() => _rango = v),
      ),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: [
          for (final (l, v, d) in metricas)
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(l, style: const TextStyle(fontSize: 12, color: AppColors.grisAzul)),
                Text('${(v * f).round()}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                Text('${d.startsWith('+') ? '▲' : '▼'} $d vs. periodo anterior',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: d.startsWith('+') ? AppColors.navy : AppColors.error)),
              ]),
            ),
        ],
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Interés por día', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Semantics(
            label: 'Gráfica de "Me interesa" recibidos por día',
            child: SizedBox(
              height: 140,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var k = 0; k < barras.length; k++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Text('${barras[k]}', style: const TextStyle(fontSize: 11, color: AppColors.grisAzul)),
                        const SizedBox(height: 4),
                        Container(
                          height: barras[k] * 3.6,
                          decoration: BoxDecoration(
                            color: k == 5 ? AppColors.lima : AppColors.navy,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(2)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('LMMJVSD'[k], style: const TextStyle(fontSize: 11, color: AppColors.grisAzul)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      SectionTitle('Interés reciente', trailing: TextButton(onPressed: widget.onVerInteresados, child: const Text('Ver todos', style: TextStyle(color: AppColors.navy)))),
      for (final e in recientes)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Avatar(e.iniciales, size: 44),
          title: Text(e.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${e.objetivo} · ${e.nivel}'),
          trailing: e.superInteres ? const Tag('Super', color: AppColors.cian) : null,
          onTap: () => showStudentSheet(context, e),
        ),
    ]);
  }
}

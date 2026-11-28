import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';

class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({super.key, required this.plan, required this.coach});
  final Plan plan;
  final CoachProfile coach;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget section(String t, String body) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(fontSize: 14, height: 1.5)),
          ]),
        );

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(plan.nombre),
          Text('con ${coach.nombre}', style: const TextStyle(fontSize: 13, color: AppColors.grisAzul, fontWeight: FontWeight.w400)),
        ]),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (plan.popular) const Tag('Más popular', color: AppColors.lima),
              const Spacer(),
              Text(
                '${plan.semanas} semanas · ${plan.sesionesSemana > 0 ? '${plan.sesionesSemana} sesiones/sem' : 'a tu ritmo'}',
                style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8)),
              ),
            ]),
            const SizedBox(height: 12),
            Text.rich(TextSpan(children: [
              TextSpan(text: '\$${plan.precio}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Colors.white)),
              TextSpan(
                text: '${plan.mensual ? ' / mes' : ' pago total'} · ${plan.modalidad.label}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
              ),
            ])),
          ]),
        ),
        const SizedBox(height: 20),
        Text('Qué incluye', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final x in plan.incluye)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [const Icon(Icons.check, size: 18), const SizedBox(width: 8), Expanded(child: Text(x))]),
          ),
        const SizedBox(height: 14),
        if (plan.descripcion.isNotEmpty) section('Descripción', plan.descripcion),
        section('A quién va dirigido', plan.dirigidoA),
        section('Requisitos', plan.requisitos),
        section('Política de cancelación', plan.cancelacion),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.gris, borderRadius: BorderRadius.circular(12)),
          child: const Text('El pago se acuerda directamente con el coach. Its Gymtastic no cobra ni procesa pagos.', style: TextStyle(fontSize: 13)),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: PrimaryButton(
            label: 'Consultar este plan',
            onPressed: () {
              s.repo.registrarEvento('consulta_plan', {'plan': plan.id});
              if (!s.puedeEscribir(coach.id)) {
                if (!s.esFavorito(coach.id)) s.toggleFavorito(coach.id);
                showToast(context, 'Le enviamos tu interés en este plan. Podrás escribir cuando haya match.');
                return;
              }
              push(
                context,
                ChatScreen(
                  id: coach.id,
                  planConsultado: plan.nombre,
                  borrador: 'Hola ${coach.nombre.split(' ').first}, me interesa el "${plan.nombre}". ¿Tienes cupos disponibles?',
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

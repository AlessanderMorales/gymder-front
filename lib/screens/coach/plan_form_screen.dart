import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../student/plan_detail_screen.dart';

/// Crear o editar un plan del coach. [index] null = plan nuevo.
class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, this.index});
  final int? index;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _form = GlobalKey<FormState>();
  late Plan p;
  late final List<TextEditingController> _incluye;

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context);
    p = widget.index != null
        ? s.coachPlanes[widget.index!].copy()
        : Plan(
            id: 'n${DateTime.now().millisecondsSinceEpoch}',
            coachId: 'c1',
            nombre: '',
            semanas: 8,
            precio: 40,
            mensual: true,
            modalidad: Modalidad.presencial,
            sesionesSemana: 3,
            incluye: ['', ''],
            dirigidoA: '',
            cancelacion: '',
          );
    _incluye = p.incluye.map((x) => TextEditingController(text: x)).toList();
  }

  @override
  void dispose() {
    for (final c in _incluye) {
      c.dispose();
    }
    super.dispose();
  }

  Plan _build() => p..incluye = _incluye.map((c) => c.text.trim()).where((x) => x.isNotEmpty).toList();

  void _save() {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    AppScope.read(context).guardarPlan(_build(), index: widget.index);
    showToast(context, 'Plan guardado');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.index != null ? 'Editar plan' : 'Nuevo plan'),
        actions: [
          TextButton(
            onPressed: () {
              _form.currentState!.save();
              push(context, PlanDetailScreen(plan: _build().copy(), coach: s.repo.coach('c1')));
            },
            child: const Text('Vista previa', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          LabeledField(
            label: 'Nombre',
            child: TextFormField(
              initialValue: p.nombre,
              decoration: const InputDecoration(hintText: 'Ej. Plan Fuerza 12 semanas'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'El plan necesita un nombre' : null,
              onSaved: (v) => p.nombre = v!.trim(),
            ),
          ),
          const SizedBox(height: 14),
          LabeledField(label: 'Descripción', child: TextFormField(initialValue: p.descripcion, maxLines: 3, onSaved: (v) => p.descripcion = v ?? '')),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: LabeledField(
                label: 'Duración (semanas)',
                child: TextFormField(
                  initialValue: '${p.semanas}',
                  keyboardType: TextInputType.number,
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Número inválido',
                  onSaved: (v) => p.semanas = int.tryParse(v ?? '') ?? p.semanas,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LabeledField(
                label: 'Precio (\$)',
                child: TextFormField(
                  initialValue: '${p.precio}',
                  keyboardType: TextInputType.number,
                  validator: (v) => (int.tryParse(v ?? '') ?? -1) >= 0 ? null : 'Número inválido',
                  onSaved: (v) => p.precio = int.tryParse(v ?? '') ?? p.precio,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Segmented<bool>(options: const [(true, 'Por mes'), (false, 'Pago total')], value: p.mensual, onChanged: (v) => setState(() => p.mensual = v)),
          const SizedBox(height: 14),
          LabeledField(
            label: 'Modalidad',
            child: Segmented<Modalidad>(
              options: const [(Modalidad.presencial, 'Presencial'), (Modalidad.online, 'Online'), (Modalidad.ambas, 'Ambas')],
              value: p.modalidad,
              onChanged: (v) => setState(() => p.modalidad = v),
            ),
          ),
          const SizedBox(height: 14),
          LabeledField(
            label: 'Sesiones por semana',
            child: TextFormField(
              initialValue: '${p.sesionesSemana}',
              keyboardType: TextInputType.number,
              onSaved: (v) => p.sesionesSemana = int.tryParse(v ?? '') ?? 0,
            ),
          ),
          const SizedBox(height: 14),
          const Text('Qué incluye', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          for (var i = 0; i < _incluye.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: TextField(controller: _incluye[i], decoration: const InputDecoration(hintText: 'Ej. Seguimiento por chat'))),
                IconButton(
                  tooltip: 'Quitar ítem',
                  onPressed: () => setState(() => _incluye.removeAt(i).dispose()),
                  icon: const Icon(Icons.delete_outline),
                ),
              ]),
            ),
          SecondaryButton(
            label: 'Agregar ítem',
            icon: Icons.add,
            onPressed: _incluye.length >= 6 ? null : () => setState(() => _incluye.add(TextEditingController())),
          ),
          const SizedBox(height: 14),
          LabeledField(label: 'A quién va dirigido', child: TextFormField(initialValue: p.dirigidoA, onSaved: (v) => p.dirigidoA = v ?? '')),
          const SizedBox(height: 14),
          LabeledField(label: 'Política de cancelación', child: TextFormField(initialValue: p.cancelacion, onSaved: (v) => p.cancelacion = v ?? '')),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: p.popular,
            onChanged: (v) => setState(() => p.popular = v ?? false),
            title: const Text('Marcar como "Más popular" (solo uno)'),
          ),
          const SizedBox(height: 12),
          Row(children: [
            if (widget.index != null) ...[
              Expanded(
                child: SecondaryButton(
                  label: 'Eliminar',
                  color: AppColors.error,
                  onPressed: () {
                    s.eliminarPlan(widget.index!);
                    showToast(context, 'Plan eliminado');
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(child: PrimaryButton(label: 'Guardar plan', onPressed: _save)),
          ]),
        ]),
      ),
    );
  }
}

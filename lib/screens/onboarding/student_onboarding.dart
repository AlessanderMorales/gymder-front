import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Onboarding del estudiante (4 pasos, el último opcional).
/// Con [editing] se usa desde Perfil para editar las preferencias.
class StudentOnboarding extends StatefulWidget {
  const StudentOnboarding({super.key, this.editing = false});
  final bool editing;

  @override
  State<StudentOnboarding> createState() => _StudentOnboardingState();
}

class _StudentOnboardingState extends State<StudentOnboarding> {
  int _step = 1;

  void _finish() {
    final s = AppScope.read(context);
    s.repo.registrarEvento('onboarding_completo', {'rol': 'student'});
    s.vistos.clear();
    s.touch();
    if (widget.editing) {
      Navigator.pop(context);
    } else {
      enterApp(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.prefs;
    return PopScope(
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Paso $_step de 4', style: const TextStyle(fontSize: 14, color: AppColors.grisAzul, fontWeight: FontWeight.w400)),
          centerTitle: true,
          automaticallyImplyLeading: _step > 1 || widget.editing,
          actions: [if (_step == 4) TextButton(onPressed: _finish, child: const Text('Saltar', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)))],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: StepProgress(step: _step, total: 4)),
          ),
        ),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(20), children: switch (_step) {
                1 => _objetivos(p, s),
                2 => _nivel(p, s),
                3 => _preferencias(p, s),
                _ => _datos(p, s),
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: PrimaryButton(
                label: _step == 4 ? (widget.editing ? 'Guardar' : 'Empezar a descubrir') : 'Continuar',
                onPressed: _step == 1 && p.objetivos.isEmpty ? null : () => _step == 4 ? _finish() : setState(() => _step++),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _objetivos(StudentPrefs p, AppState s) => [
        Text('¿Qué quieres lograr?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        const Text('Elige uno o varios. Esto alimenta tu % de compatibilidad.', style: TextStyle(color: AppColors.grisAzul)),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in MockData.objetivos)
            SelectChip(
              label: o,
              selected: p.objetivos.contains(o),
              onTap: () {
                p.objetivos.contains(o) ? p.objetivos.remove(o) : p.objetivos.add(o);
                s.touch();
              },
            ),
        ]),
      ];

  List<Widget> _nivel(StudentPrefs p, AppState s) => [
        Text('¿Cuál es tu nivel?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        for (final (n, d) in const [
          ('Principiante', 'Estoy empezando o volviendo'),
          ('Intermedio', 'Entreno con constancia'),
          ('Avanzado', 'Llevo años y busco rendimiento'),
        ]) ...[
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              p.nivel = n;
              s.touch();
            },
            child: AppCard(
              color: p.nivel == n ? AppColors.limaSuave : null,
              borderColor: p.nivel == n ? AppColors.navy : null,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(n, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(d, style: const TextStyle(color: AppColors.grisAzul, fontSize: 14)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ];

  List<Widget> _preferencias(StudentPrefs p, AppState s) => [
        Text('¿Cómo quieres entrenar?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Modalidad',
          child: Segmented<Modalidad>(
            options: const [(Modalidad.presencial, 'Presencial'), (Modalidad.online, 'Online'), (Modalidad.ambas, 'Ambas')],
            value: p.modalidad,
            onChanged: (v) {
              p.modalidad = v;
              s.touch();
            },
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Ciudad',
          child: Autocomplete<String>(
            initialValue: TextEditingValue(text: p.ciudad),
            optionsBuilder: (v) => const ['Cochabamba', 'La Paz', 'Santa Cruz', 'Sucre', 'Tarija', 'Oruro', 'Potosí']
                .where((c) => c.toLowerCase().startsWith(v.text.toLowerCase())),
            onSelected: (v) => p.ciudad = v,
            fieldViewBuilder: (ctx, ctrl, focus, onSubmit) => TextField(controller: ctrl, focusNode: focus, onChanged: (v) => p.ciudad = v),
          ),
        ),
        if (p.modalidad != Modalidad.online) ...[
          const SizedBox(height: 16),
          Text('Radio de búsqueda: ${p.radioKm.round()} km', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Slider(
            value: p.radioKm,
            min: 1,
            max: 50,
            divisions: 49,
            label: '${p.radioKm.round()} km',
            onChanged: (v) {
              p.radioKm = v;
              s.touch();
            },
          ),
        ],
        const SizedBox(height: 8),
        Text('Presupuesto mensual: hasta \$${p.presupuestoMax.round()}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        Slider(
          value: p.presupuestoMax,
          min: 10,
          max: 150,
          divisions: 28,
          label: '\$${p.presupuestoMax.round()}',
          onChanged: (v) {
            p.presupuestoMax = v;
            s.touch();
          },
        ),
      ];

  List<Widget> _datos(StudentPrefs p, AppState s) => [
        Text('Tu foto y datos', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        const Text('Opcional. Ayuda a que los coaches te conozcan.', style: TextStyle(color: AppColors.grisAzul)),
        const SizedBox(height: 20),
        Center(
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showToast(context, 'Selector de fotos (por conectar)'),
            child: const SizedBox(width: 112, height: 112, child: ClipOval(child: PhotoPlaceholder(label: 'SUBIR FOTO', fontSize: 0))),
          ),
        ),
        const SizedBox(height: 20),
        LabeledField(
          label: 'Edad',
          child: TextFormField(initialValue: p.edad, keyboardType: TextInputType.number, onChanged: (v) => p.edad = v),
        ),
        const SizedBox(height: 16),
        const Text('Género (opcional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final g in const ['Mujer', 'Hombre', 'Otro', 'Prefiero no decir'])
            SelectChip(
              label: g,
              selected: p.genero == g,
              onTap: () {
                p.genero = g;
                s.touch();
              },
            ),
        ]),
      ];
}

import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

Future<void> showFiltersSheet(BuildContext context) {
  final s = AppScope.read(context);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.blanco,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _FiltersSheet(state: s, draft: s.filtros.copy()),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.state, required this.draft});
  final AppState state;
  final Filtros draft;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late Filtros f = widget.draft;

  @override
  Widget build(BuildContext context) {
    final n = widget.state.cuentaConFiltros(f);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 4),
          child: Row(children: [
            Expanded(child: Text('Filtros', style: Theme.of(context).textTheme.headlineMedium)),
            IconButton.filledTonal(
              tooltip: 'Cerrar',
              style: IconButton.styleFrom(backgroundColor: AppColors.gris),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: AppColors.navy),
            ),
          ]),
        ),
        Expanded(
          child: ListView(controller: scroll, padding: const EdgeInsets.all(20), children: [
            LabeledField(
              label: 'Modalidad',
              child: Segmented<Modalidad?>(
                options: const [(null, 'Todas'), (Modalidad.presencial, 'Presencial'), (Modalidad.online, 'Online')],
                value: f.modalidad,
                onChanged: (v) => setState(() => f.modalidad = v),
              ),
            ),
            const SizedBox(height: 18),
            Text('Distancia máxima: ${f.distancia.round()} km', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Slider(value: f.distancia, min: 1, max: 100, divisions: 99, onChanged: (v) => setState(() => f.distancia = v)),
            const SizedBox(height: 8),
            const Text('Especialidades', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final e in MockData.especialidades)
                SelectChip(
                  label: e,
                  selected: f.especialidades.contains(e),
                  onTap: () => setState(() => f.especialidades.contains(e) ? f.especialidades.remove(e) : f.especialidades.add(e)),
                ),
            ]),
            const SizedBox(height: 18),
            Text('Precio máximo: \$${f.precioMax.round()} / mes', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Slider(value: f.precioMax, min: 15, max: 80, divisions: 13, onChanged: (v) => setState(() => f.precioMax = v)),
            const SizedBox(height: 8),
            const Text('Calificación mínima', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final (v, l) in const [(0.0, 'Todas'), (3.0, '3+'), (4.0, '4+'), (4.5, '4.5+')])
                SelectChip(label: l, selected: f.ratingMin == v, onTap: () => setState(() => f.ratingMin = v)),
            ]),
            const SizedBox(height: 18),
            LabeledField(
              label: 'Género del coach (opcional)',
              child: Segmented<String?>(
                options: const [(null, 'Indistinto'), ('f', 'Mujer'), ('m', 'Hombre')],
                value: f.genero,
                onChanged: (v) => setState(() => f.genero = v),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Idioma', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final (v, l) in const [(null, 'Cualquiera'), ('Español', 'Español'), ('Inglés', 'Inglés')])
                SelectChip(label: l, selected: f.idioma == v, onTap: () => setState(() => f.idioma = v)),
            ]),
          ]),
        ),
        const Divider(),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(children: [
              Expanded(child: SecondaryButton(label: 'Limpiar', onPressed: () => setState(() => f = Filtros()))),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  dark: true,
                  label: 'Aplicar ($n resultados)',
                  onPressed: n == 0
                      ? null
                      : () {
                          widget.state.filtros = f;
                          widget.state.touch();
                          Navigator.pop(context);
                        },
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

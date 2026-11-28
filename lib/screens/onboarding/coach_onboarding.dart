import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class _CertDraft {
  final nombre = TextEditingController();
  final inst = TextEditingController();
  final anio = TextEditingController();
}

/// Onboarding del coach (5 pasos). El perfil no aparece en el feed hasta
/// completar los pasos 1–3 y subir al menos 3 fotos.
class CoachOnboarding extends StatefulWidget {
  const CoachOnboarding({super.key});

  @override
  State<CoachOnboarding> createState() => _CoachOnboardingState();
}

class _CoachOnboardingState extends State<CoachOnboarding> {
  int _step = 1;
  final _nombre = TextEditingController();
  final _ciudad = TextEditingController(text: 'Cochabamba');
  final _exp = TextEditingController();
  final Set<String> _esp = {};
  final _bio = TextEditingController();
  final List<_CertDraft> _certs = [_CertDraft()];
  final Set<String> _idiomas = {'Español'};
  Modalidad _mod = Modalidad.ambas;
  final _lugar = TextEditingController();
  final _pMin = TextEditingController(text: '30');
  final _pMax = TextEditingController(text: '60');
  int _fotos = 0;

  @override
  void initState() {
    super.initState();
    _nombre.text = AppScope.read(context).nombre;
  }

  @override
  void dispose() {
    for (final c in [_nombre, _ciudad, _exp, _bio, _lugar, _pMin, _pMax]) {
      c.dispose();
    }
    for (final c in _certs) {
      c.nombre.dispose();
      c.inst.dispose();
      c.anio.dispose();
    }
    super.dispose();
  }

  void _next() {
    if (_step == 1 && _nombre.text.trim().isEmpty) return showToast(context, 'Escribe tu nombre público');
    if (_step == 2 && _esp.isEmpty) return showToast(context, 'Elige al menos una especialidad');
    if (_step < 5) return setState(() => _step++);
    if (_fotos < 3) return showToast(context, 'Sube al menos 3 fotos para aparecer en el feed');
    _finish(visible: true);
  }

  void _finish({required bool visible}) {
    final s = AppScope.read(context);
    s.coachVisible = visible;
    s.repo.registrarEvento('onboarding_completo', {'rol': 'coach'});
    s.touch();
    if (!visible) showToast(context, 'Borrador guardado. Tu perfil estará oculto hasta completarlo.');
    enterApp(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Paso $_step de 5 · Borrador guardado', style: const TextStyle(fontSize: 14, color: AppColors.grisAzul, fontWeight: FontWeight.w400)),
          centerTitle: true,
          automaticallyImplyLeading: _step > 1,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: StepProgress(step: _step, total: 5)),
          ),
        ),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(20), children: switch (_step) {
                1 => _identidad(),
                2 => _especialidades(),
                3 => _bioCreds(),
                4 => _tarifas(),
                _ => _galeria(),
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: _step == 5
                  ? Row(children: [
                      Expanded(child: SecondaryButton(label: 'Terminar después', onPressed: () => _finish(visible: false))),
                      const SizedBox(width: 12),
                      Expanded(child: PrimaryButton(label: 'Publicar perfil', onPressed: _fotos < 3 ? null : _next)),
                    ])
                  : PrimaryButton(label: 'Continuar', onPressed: _next),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _title(String t) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(t, style: Theme.of(context).textTheme.headlineMedium));

  List<Widget> _identidad() => [
        _title('Tu identidad'),
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showToast(context, 'Selector de fotos (por conectar)'),
            child: const SizedBox(width: 104, height: 104, child: ClipOval(child: PhotoPlaceholder(label: 'FOTO', fontSize: 0))),
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(label: 'Nombre público', child: TextField(controller: _nombre)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: LabeledField(label: 'Ciudad', child: TextField(controller: _ciudad))),
          const SizedBox(width: 12),
          SizedBox(width: 120, child: LabeledField(label: 'Años de exp.', child: TextField(controller: _exp, keyboardType: TextInputType.number))),
        ]),
      ];

  List<Widget> _especialidades() => [
        _title('Especialidades'),
        Text('Elige hasta 5 · ${_esp.length}/5', style: const TextStyle(color: AppColors.grisAzul)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in MockData.especialidades)
            SelectChip(
              label: e,
              selected: _esp.contains(e),
              enabled: _esp.contains(e) || _esp.length < 5,
              onTap: () => setState(() => _esp.contains(e) ? _esp.remove(e) : _esp.add(e)),
            ),
        ]),
      ];

  List<Widget> _bioCreds() => [
        _title('Bio y credenciales'),
        LabeledField(
          label: 'Bio',
          child: TextField(
            controller: _bio,
            maxLength: 300,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Cuéntales cómo trabajas y con quién'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Certificaciones', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final c in _certs) ...[
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              TextField(controller: c.nombre, decoration: const InputDecoration(hintText: 'Nombre')),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: c.inst, decoration: const InputDecoration(hintText: 'Institución'))),
                const SizedBox(width: 8),
                SizedBox(width: 90, child: TextField(controller: c.anio, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Año'))),
              ]),
            ]),
          ),
          const SizedBox(height: 8),
        ],
        SecondaryButton(label: 'Agregar certificación', icon: Icons.add, onPressed: () => setState(() => _certs.add(_CertDraft()))),
        const SizedBox(height: 16),
        const Text('Idiomas', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final l in const ['Español', 'Inglés', 'Quechua', 'Portugués'])
            SelectChip(label: l, selected: _idiomas.contains(l), onTap: () => setState(() => _idiomas.contains(l) ? _idiomas.remove(l) : _idiomas.add(l))),
        ]),
      ];

  List<Widget> _tarifas() => [
        _title('Modalidad y tarifas'),
        Segmented<Modalidad>(
          options: const [(Modalidad.presencial, 'Presencial'), (Modalidad.online, 'Online'), (Modalidad.ambas, 'Ambas')],
          value: _mod,
          onChanged: (v) => setState(() => _mod = v),
        ),
        const SizedBox(height: 16),
        LabeledField(label: 'Lugar de entrenamiento', child: TextField(controller: _lugar, decoration: const InputDecoration(hintText: 'Gimnasio, parque o zona'))),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: LabeledField(label: 'Desde (\$/mes)', child: TextField(controller: _pMin, keyboardType: TextInputType.number))),
          const SizedBox(width: 12),
          Expanded(child: LabeledField(label: 'Hasta (\$/mes)', child: TextField(controller: _pMax, keyboardType: TextInputType.number))),
        ]),
      ];

  List<Widget> _galeria() => [
        _title('Galería'),
        const Text('Sube de 3 a 6 fotos o un video de hasta 30 s. La primera será tu portada.', style: TextStyle(color: AppColors.grisAzul)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 4 / 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var k = 0; k < 6; k++)
              k < _fotos
                  ? PhotoPlaceholder(label: k == 0 ? 'PORTADA' : 'FOTO ${k + 1}', radius: 12, fontSize: 0)
                  : Semantics(
                      button: true,
                      label: 'Subir foto',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _fotos++),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.grisAzul, width: 1.5),
                          ),
                          child: const Icon(Icons.add, color: AppColors.grisAzul),
                        ),
                      ),
                    ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _fotos < 3 ? 'Faltan ${3 - _fotos} fotos para que tu perfil aparezca en el feed.' : 'Listo: tu perfil ya puede aparecer en el feed.',
          style: const TextStyle(color: AppColors.grisAzul, fontSize: 14),
        ),
      ];
}

import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../student/coach_profile_screen.dart';
import 'plan_form_screen.dart';

/// Editor del perfil público del coach.
class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final List<String> _fotos = ['Portada', 'Foto 2', 'Foto 3', 'Foto 4'];
  bool _noti = true;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = s.repo.coach('c1');

    Widget section(String t, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              ...children,
            ]),
          ),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      Row(children: [
        Expanded(child: Text('Mi perfil', style: Theme.of(context).textTheme.headlineMedium)),
        SecondaryButton(
          label: 'Ver como estudiante',
          icon: Icons.visibility_outlined,
          expand: false,
          onPressed: () => push(context, CoachProfileScreen(coachId: c.id, preview: true)),
        ),
      ]),
      const SizedBox(height: 14),
      // Vista previa de la tarjeta de swipe
      SizedBox(
        height: 200,
        child: Stack(children: [
          Positioned.fill(child: PhotoPlaceholder(initials: c.iniciales, radius: 28, fontSize: 72)),
          Positioned(
            top: 12,
            right: 14,
            child: Text('VISTA PREVIA DE TARJETA', style: TextStyle(fontSize: 11, letterSpacing: 1, color: Colors.white.withValues(alpha: 0.8))),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tag(c.especialidades.first, color: AppColors.lima),
              const SizedBox(height: 6),
              Text(c.nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
              Text('${c.experiencia} años · ${c.ciudad} · desde \$${c.precioDesde}/mes', style: const TextStyle(color: Colors.white)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      section('Datos públicos', [
        LabeledField(label: 'Nombre', child: TextFormField(initialValue: c.nombre)),
        const SizedBox(height: 10),
        LabeledField(label: 'Bio', child: TextFormField(initialValue: c.bio, maxLines: 4, maxLength: 300)),
        Row(children: [
          Expanded(child: LabeledField(label: 'Ciudad', child: TextFormField(initialValue: c.ciudad))),
          const SizedBox(width: 10),
          SizedBox(width: 110, child: LabeledField(label: 'Experiencia', child: TextFormField(initialValue: '${c.experiencia} años'))),
        ]),
        const SizedBox(height: 10),
        Text('Idiomas: ${c.idiomas.join(', ')}', style: const TextStyle(fontSize: 13, color: AppColors.grisAzul)),
      ]),
      section('Galería', [
        const Text('Mantén presionado y arrastra para ordenar. La primera es la portada.', style: TextStyle(fontSize: 13, color: AppColors.grisAzul)),
        const SizedBox(height: 10),
        SizedBox(
          height: 130,
          child: ReorderableListView(
            scrollDirection: Axis.horizontal,
            buildDefaultDragHandles: true,
            onReorder: (a, b) => setState(() {
              if (b > a) b--;
              _fotos.insert(b, _fotos.removeAt(a));
            }),
            footer: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: SizedBox(
                width: 100,
                child: OutlinedButton(
                  onPressed: _fotos.length >= 6 ? null : () => setState(() => _fotos.add('Foto ${_fotos.length + 1}')),
                  child: const Icon(Icons.add),
                ),
              ),
            ),
            children: [
              for (var i = 0; i < _fotos.length; i++)
                Padding(
                  key: ValueKey(_fotos[i]),
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 100,
                    child: Stack(children: [
                      Positioned.fill(child: PhotoPlaceholder(label: i == 0 ? 'PORTADA' : _fotos[i].toUpperCase(), radius: 12, fontSize: 0)),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: IconButton(
                          tooltip: 'Eliminar foto',
                          visualDensity: VisualDensity.compact,
                          style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.9)),
                          onPressed: _fotos.length <= 3 ? () => showToast(context, 'Necesitas al menos 3 fotos') : () => setState(() => _fotos.removeAt(i)),
                          icon: const Icon(Icons.close, size: 14, color: AppColors.navy),
                        ),
                      ),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ]),
      section('Especialidades y certificaciones', [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final e in c.especialidades) SelectChip(label: e, selected: true)]),
        const SizedBox(height: 10),
        for (final cert in c.certificaciones)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              const Icon(Icons.workspace_premium_outlined, size: 20),
              const SizedBox(width: 6),
              Expanded(child: Text('${cert.nombre} · ${cert.institucion} · ${cert.anio}', style: const TextStyle(fontSize: 13))),
            ]),
          ),
      ]),
      section('Modalidad, zona y horarios', [
        Row(children: [const Expanded(child: Text('Zona', style: TextStyle(color: AppColors.grisAzul))), Text(c.zona, style: const TextStyle(fontWeight: FontWeight.w600))]),
        const SizedBox(height: 6),
        Row(children: [
          const Expanded(child: Text('Horarios', style: TextStyle(color: AppColors.grisAzul))),
          Flexible(child: Text(c.horarios, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      ]),
      section('Planes · ${s.planesActivos}/5 activos', [
        for (var i = 0; i < s.coachPlanes.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.gris))),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(s.coachPlanes[i].nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    if (s.coachPlanes[i].popular) const Tag('Más popular', color: AppColors.lima),
                  ]),
                  Text('${s.coachPlanes[i].precioLabel} · ${s.coachPlanes[i].semanas} sem', style: const TextStyle(fontSize: 12, color: AppColors.grisAzul)),
                ]),
              ),
              IconButton(
                tooltip: 'Marcar como más popular',
                onPressed: () => s.marcarPopular(i),
                icon: Icon(s.coachPlanes[i].popular ? Icons.star : Icons.star_border, color: AppColors.navy),
              ),
              IconButton(
                tooltip: 'Editar plan',
                onPressed: () => push(context, PlanFormScreen(index: i)),
                icon: const Icon(Icons.edit_outlined, color: AppColors.navy),
              ),
              Switch(
                value: s.coachPlanes[i].activo,
                onChanged: (_) {
                  if (!s.togglePlanActivo(i)) showToast(context, 'Máximo 5 planes activos');
                },
              ),
            ]),
          ),
        const SizedBox(height: 8),
        SecondaryButton(
          label: 'Nuevo plan',
          icon: Icons.add,
          onPressed: s.planesActivos >= 5 ? null : () => push(context, const PlanFormScreen()),
        ),
        if (s.planesActivos >= 5)
          const Padding(padding: EdgeInsets.only(top: 6), child: Text('Llegaste al máximo de 5 planes activos.', style: TextStyle(fontSize: 12, color: AppColors.grisAzul))),
      ]),
      section('Reseñas', [
        for (final r in s.repo.resenasDe(c.id).take(2))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text(r.autor, style: const TextStyle(fontWeight: FontWeight.w700))), Text('${r.estrellas}/5')]),
              Text(r.texto, style: const TextStyle(fontSize: 14)),
              r.respuesta != null
                  ? Text('Tu respuesta: ${r.respuesta}', style: const TextStyle(fontSize: 12, color: AppColors.grisAzul))
                  : TextButton(onPressed: () => showToast(context, 'Respuesta publicada'), child: const Text('Responder', style: TextStyle(color: AppColors.navy))),
            ]),
          ),
        const Text('Las reseñas no se pueden borrar.', style: TextStyle(fontSize: 12, color: AppColors.grisAzul)),
      ]),
      section('Verificación', [
        Row(children: [
          const Expanded(child: Text('Documento de identidad y certificación', style: TextStyle(fontSize: 14))),
          Tag(
            s.verificacion[0].toUpperCase() + s.verificacion.substring(1),
            color: switch (s.verificacion) {
              'verificado' => AppColors.cian,
              'rechazado' => const Color(0xFFFBE3E3),
              _ => AppColors.gris,
            },
            textColor: s.verificacion == 'rechazado' ? AppColors.error : AppColors.navy,
          ),
        ]),
        const SizedBox(height: 10),
        SecondaryButton(
          label: s.verificacion == 'sin enviar' || s.verificacion == 'rechazado' ? 'Subir documentos' : 'Ver estado',
          onPressed: () {
            const estados = ['sin enviar', 'en revisión', 'verificado', 'rechazado'];
            s.verificacion = estados[(estados.indexOf(s.verificacion) + 1) % estados.length];
            s.touch();
          },
        ),
      ]),
      section('Ajustes', [
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Notificaciones'), value: _noti, onChanged: (v) => setState(() => _noti = v)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Mensajes abiertos (sin match)'),
          value: s.mensajesAbiertos,
          onChanged: (v) {
            s.mensajesAbiertos = v;
            s.touch();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Pausar perfil'),
          value: !s.coachVisible,
          onChanged: (v) {
            s.coachVisible = !v;
            s.touch();
          },
        ),
        ListTile(contentPadding: EdgeInsets.zero, title: const Text('Cuenta'), trailing: const Icon(Icons.chevron_right), onTap: () => showToast(context, 'Cuenta')),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.logout), title: const Text('Cerrar sesión'), onTap: s.logout),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Eliminar cuenta', style: TextStyle(color: AppColors.error)),
          onTap: () => showToast(context, 'Te pediremos confirmación antes de eliminar la cuenta'),
        ),
      ]),
    ]);
  }
}

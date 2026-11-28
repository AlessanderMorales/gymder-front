import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../onboarding/student_onboarding.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  bool _noti = true;
  String _privacidad = 'Solo match';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.prefs;
    Widget row(String t, {String? v, VoidCallback? onTap, Widget? trailing, Color? color}) => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t, style: TextStyle(color: color)),
          trailing: trailing ?? (v != null ? Text(v, style: const TextStyle(color: AppColors.grisAzul)) : const Icon(Icons.chevron_right, color: AppColors.grisAzul)),
          onTap: onTap ?? () => showToast(context, t),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      Text('Perfil', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      Row(children: [
        Avatar(s.nombre.split(' ').take(2).map((x) => x[0]).join(), size: 72),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.nombre, style: Theme.of(context).textTheme.titleLarge),
            Text('${p.ciudad} · Nivel ${p.nivel.toLowerCase()}', style: const TextStyle(color: AppColors.grisAzul, fontSize: 13)),
          ]),
        ),
        SecondaryButton(label: 'Editar', expand: false, onPressed: () => push(context, const StudentOnboarding(editing: true))),
      ]),
      const SizedBox(height: 16),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Objetivos y preferencias', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final o in p.objetivos) SelectChip(label: o, selected: false)]),
          const SizedBox(height: 12),
          for (final (k, v) in [
            ('Modalidad', p.modalidad == Modalidad.ambas ? 'Ambas' : p.modalidad.label),
            ('Radio de búsqueda', '${p.radioKm.round()} km'),
            ('Presupuesto', 'hasta \$${p.presupuestoMax.round()} / mes'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Expanded(child: Text(k, style: const TextStyle(color: AppColors.grisAzul, fontSize: 14))),
                Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 22),
      Text('Ajustes', style: Theme.of(context).textTheme.titleMedium),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Notificaciones'),
        value: _noti,
        onChanged: (v) => setState(() => _noti = v),
      ),
      const Divider(),
      row('Privacidad: quién puede escribirme', v: _privacidad, onTap: () async {
        final r = await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          builder: (sheet) => SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final o in const ['Solo match', 'Coaches con mensajes abiertos'])
                ListTile(
                  title: Text(o),
                  trailing: o == _privacidad ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(sheet, o),
                ),
            ]),
          ),
        );
        if (r != null) setState(() => _privacidad = r);
      }),
      const Divider(),
      row('Idioma', v: 'Español'),
      const Divider(),
      row('Cuenta: correo y contraseña'),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        enabled: false,
        title: const Text('Quitar anuncios'),
        trailing: const Tag('Próximamente'),
      ),
      const Divider(),
      row('Ayuda'),
      const Divider(),
      row('Términos y privacidad'),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.logout, color: AppColors.navy),
        title: const Text('Cerrar sesión'),
        onTap: s.logout,
      ),
      const Divider(),
      row('Eliminar cuenta', color: AppColors.error, onTap: () => _confirmarEliminar(context, s)),
    ]);
  }
}

Future<void> _confirmarEliminar(BuildContext context, AppState s) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('¿Eliminar tu cuenta?'),
      content: const Text('Esta acción no se puede deshacer.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Eliminar', style: TextStyle(color: AppColors.error))),
      ],
    ),
  );
  if (ok == true) s.logout();
}

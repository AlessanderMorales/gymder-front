import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Chat de texto e imagen. Lo usan estudiante y coach ([comoCoach]).
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.id, this.comoCoach = false, this.planConsultado, this.borrador});
  final String id; // coachId (estudiante) o studentId (coach)
  final bool comoCoach;
  final String? planConsultado;
  final String? borrador;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final _ctrl = TextEditingController(text: widget.borrador ?? '');
  final _scroll = ScrollController();
  final List<String> _plantillas = [
    '¡Hola! Gracias por tu interés. ¿Cuál es tu objetivo principal?',
    'Te paso los horarios disponibles esta semana.',
    '¿Tienes alguna lesión que deba saber?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AppState s, {bool imagen = false}) {
    final t = _ctrl.text.trim();
    if (!imagen && t.isEmpty) return;
    s.enviar(widget.id, Message(true, imagen ? 'Imagen' : t, imagen: imagen), comoCoach: widget.comoCoach);
    _ctrl.clear();
    _toBottom();
    if (!widget.comoCoach) {
      Future.delayed(const Duration(milliseconds: 1500), () {
        s.enviar(widget.id, Message(false, '¡Gracias por escribir! Te respondo en un rato con los horarios.'));
        if (mounted) _toBottom();
      });
    }
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });

  Future<void> _editarPlantillas() async {
    final ctrls = _plantillas.map((p) => TextEditingController(text: p)).toList();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Respuestas rápidas'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final c in ctrls) Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(controller: c, maxLines: 2)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(dctx, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        for (var i = 0; i < ctrls.length; i++) {
          _plantillas[i] = ctrls[i].text;
        }
      });
    }
    for (final c in ctrls) {
      c.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final msgs = (widget.comoCoach ? s.chatsCoach : s.chats)[widget.id] ?? const <Message>[];
    final String nombre;
    final String sub;
    if (widget.comoCoach) {
      final e = s.repo.interesados.firstWhere((x) => x.id == widget.id);
      nombre = e.nombre;
      sub = e.planConsultado != null ? 'Consultó: ${e.planConsultado}' : e.objetivo;
    } else {
      final c = s.repo.coach(widget.id);
      nombre = c.nombre;
      sub = widget.planConsultado != null ? 'Consultaste: ${widget.planConsultado}' : c.especialidades.first;
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          Avatar(nombre.split(' ').take(2).map((p) => p[0]).join(), size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(nombre, style: const TextStyle(fontSize: 16)),
              Text(sub, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.grisAzul, fontWeight: FontWeight.w400)),
            ]),
          ),
        ]),
        actions: [
          if (widget.comoCoach)
            IconButton(tooltip: 'Editar respuestas rápidas', icon: const Icon(Icons.edit_note), onPressed: _editarPlantillas),
        ],
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider()),
      ),
      body: Column(children: [
        if (!s.avisoChatVisto)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFE6FAFD), borderRadius: BorderRadius.circular(12)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.shield_outlined, size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('No compartas datos bancarios ni pagues fuera de canales seguros. El pago se acuerda directamente con el coach.',
                    style: TextStyle(fontSize: 13, height: 1.4)),
              ),
              TextButton(
                onPressed: () {
                  s.avisoChatVisto = true;
                  s.touch();
                },
                child: const Text('Entendido', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            itemCount: msgs.length,
            itemBuilder: (_, i) {
              final m = msgs[i];
              return Align(
                alignment: m.mio ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                  decoration: BoxDecoration(
                    color: m.mio ? AppColors.navy : AppColors.gris,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(m.mio ? 16 : 4),
                      bottomRight: Radius.circular(m.mio ? 4 : 16),
                    ),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    m.imagen
                        ? const SizedBox(width: 180, height: 120, child: PhotoPlaceholder(label: 'IMAGEN', radius: 10, fontSize: 0))
                        : Text(m.texto, style: TextStyle(fontSize: 15, height: 1.4, color: m.mio ? Colors.white : AppColors.navy)),
                    const SizedBox(height: 4),
                    Text(hora(m.hora), style: TextStyle(fontSize: 11, color: (m.mio ? Colors.white : AppColors.navy).withValues(alpha: 0.65))),
                  ]),
                ),
              );
            },
          ),
        ),
        if (widget.comoCoach)
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: _plantillas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(_plantillas[i], overflow: TextOverflow.ellipsis),
                shape: const StadiumBorder(side: BorderSide(color: AppColors.gris)),
                backgroundColor: AppColors.blanco,
                onPressed: () => _ctrl.text = _plantillas[i],
              ),
            ),
          ),
        const Divider(),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(children: [
              IconButton.outlined(
                tooltip: 'Enviar imagen',
                style: IconButton.styleFrom(side: const BorderSide(color: AppColors.gris), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () => _send(s, imagen: true),
                icon: const Icon(Icons.image_outlined, color: AppColors.navy),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(s),
                  decoration: const InputDecoration(hintText: 'Escribe un mensaje', contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Enviar',
                style: IconButton.styleFrom(backgroundColor: AppColors.lima, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () => _send(s),
                icon: const Icon(Icons.send, color: AppColors.navy),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

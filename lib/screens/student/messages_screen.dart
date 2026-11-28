import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';

/// Lista de conversaciones. Sirve para estudiante y coach ([comoCoach]).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key, this.comoCoach = false});
  final bool comoCoach;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final chats = comoCoach ? s.chatsCoach : s.chats;
    final convs = chats.entries.where((e) => e.value.isNotEmpty).toList();
    String nombreDe(String id) =>
        comoCoach ? s.repo.interesados.firstWhere((x) => x.id == id).nombre : s.repo.coach(id).nombre;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Text('Mensajes', style: Theme.of(context).textTheme.headlineMedium),
      ),
      Expanded(
        child: convs.isEmpty
            ? const EmptyState(icon: Icons.chat_bubble_outline, title: 'Sin conversaciones', message: 'Cuando haya match podrás escribir aquí.')
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: convs.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (_, i) {
                  final id = convs[i].key;
                  final last = convs[i].value.last;
                  final nombre = nombreDe(id);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    leading: Avatar(nombre.split(' ').take(2).map((p) => p[0]).join(), size: 52),
                    title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${last.mio ? 'Tú: ' : ''}${last.imagen ? 'Imagen' : last.texto}', maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(hora(last.hora), style: const TextStyle(fontSize: 12, color: AppColors.grisAzul)),
                      if (!last.mio) ...[
                        const SizedBox(height: 6),
                        Semantics(
                          label: 'No leído',
                          child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.lima, shape: BoxShape.circle)),
                        ),
                      ],
                    ]),
                    onTap: () => push(context, ChatScreen(id: id, comoCoach: comoCoach)),
                  );
                },
              ),
      ),
    ]);
  }
}

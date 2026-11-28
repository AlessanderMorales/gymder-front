import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../widgets/bottom_tabs.dart';
import '../student/messages_screen.dart';
import 'interested_screen.dart';
import 'my_profile_screen.dart';
import 'panel_screen.dart';

class CoachShell extends StatefulWidget {
  const CoachShell({super.key});

  @override
  State<CoachShell> createState() => _CoachShellState();
}

class _CoachShellState extends State<CoachShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final pendientes = s.repo.interesados.where((e) => !s.interesadosOcultos.contains(e.id) && !s.interesadosAceptados.contains(e.id)).length;
    final unread = s.chatsCoach.values.where((m) => m.isNotEmpty && !m.last.mio).length;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _tab, children: [
          PanelScreen(onVerInteresados: () => setState(() => _tab = 1), onEditarPerfil: () => setState(() => _tab = 3)),
          const InterestedScreen(),
          const MessagesScreen(comoCoach: true),
          const MyProfileScreen(),
        ]),
      ),
      bottomNavigationBar: BottomTabs(
        index: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          const TabItem(Icons.home_outlined, Icons.home, 'Panel'),
          TabItem(Icons.people_outline, Icons.people, 'Interesados', badge: pendientes),
          TabItem(Icons.chat_bubble_outline, Icons.chat_bubble, 'Mensajes', badge: unread),
          const TabItem(Icons.person_outline, Icons.person, 'Mi perfil'),
        ],
      ),
    );
  }
}

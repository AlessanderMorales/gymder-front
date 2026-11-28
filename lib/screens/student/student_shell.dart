import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../widgets/bottom_tabs.dart';
import 'discover_screen.dart';
import 'favorites_screen.dart';
import 'messages_screen.dart';
import 'student_profile_screen.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final unread = s.chats.values.where((m) => m.isNotEmpty && !m.last.mio).length;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _tab, children: [
          const DiscoverScreen(),
          FavoritesScreen(onGoDiscover: () => setState(() => _tab = 0)),
          const MessagesScreen(),
          const StudentProfileScreen(),
        ]),
      ),
      bottomNavigationBar: BottomTabs(
        index: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          const TabItem(Icons.style_outlined, Icons.style, 'Descubrir'),
          const TabItem(Icons.favorite_border, Icons.favorite, 'Favoritos'),
          TabItem(Icons.chat_bubble_outline, Icons.chat_bubble, 'Mensajes', badge: unread),
          const TabItem(Icons.person_outline, Icons.person, 'Perfil'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';
import 'coach_profile_screen.dart';

enum _FavTab { interes, match, pasados }

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.onGoDiscover});
  final VoidCallback onGoDiscover;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  _FavTab _tab = _FavTab.interes;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final ids = switch (_tab) {
      _FavTab.interes => [...s.supers, ...s.likes.where((x) => !s.supers.contains(x))],
      _FavTab.match => s.matches,
      _FavTab.pasados => s.passes,
    };
    final coaches = ids.map(s.repo.coach).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Text('Favoritos', style: Theme.of(context).textTheme.headlineMedium),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Segmented<_FavTab>(
          options: const [(_FavTab.interes, 'Me interesa'), (_FavTab.match, 'Match'), (_FavTab.pasados, 'Pasados')],
          value: _tab,
          onChanged: (v) => setState(() => _tab = v),
        ),
      ),
      Expanded(
        child: coaches.isEmpty
            ? EmptyState(
                icon: Icons.favorite_border,
                title: switch (_tab) {
                  _FavTab.match => 'Aún no tienes matches',
                  _FavTab.pasados => 'No has pasado a nadie',
                  _FavTab.interes => 'Todavía no guardas coaches',
                },
                message: 'Desliza a la derecha en los coaches que te interesen.',
                action: SizedBox(width: 200, child: PrimaryButton(label: 'Ir a Descubrir', onPressed: widget.onGoDiscover)),
              )
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 3 / 4),
                itemCount: coaches.length,
                itemBuilder: (_, i) {
                  final c = coaches[i];
                  return Stack(children: [
                    Positioned.fill(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => push(context, CoachProfileScreen(coachId: c.id)),
                        child: Stack(children: [
                          Positioned.fill(child: PhotoPlaceholder(initials: c.iniciales, radius: 16, fontSize: 56)),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(12, 36, 12, 12),
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [Color(0xF20B1F3A), Color(0x000B1F3A)],
                                ),
                              ),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(c.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                                Text('${c.especialidades.first} · desde \$${c.precioDesde}',
                                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
                              ]),
                            ),
                          ),
                        ]),
                      ),
                    ),
                    if (_tab == _FavTab.interes && s.supers.contains(c.id))
                      const Positioned(top: 10, left: 10, child: Tag('Super', color: AppColors.cian)),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: _tab == _FavTab.match
                          ? IconButton.filled(
                              tooltip: 'Contactar a ${c.nombre}',
                              style: IconButton.styleFrom(backgroundColor: AppColors.lima),
                              onPressed: () => push(context, ChatScreen(id: c.id)),
                              icon: const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.navy),
                            )
                          : IconButton.filled(
                              tooltip: 'Quitar',
                              style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.92)),
                              onPressed: () => s.quitarDeLista(c.id),
                              icon: const Icon(Icons.close, size: 16, color: AppColors.navy),
                            ),
                    ),
                  ]);
                },
              ),
      ),
    ]);
  }
}

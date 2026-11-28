import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';

class MatchScreen extends StatelessWidget {
  const MatchScreen({super.key, required this.coachId});
  final String coachId;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = s.repo.coach(coachId);
    final yo = s.nombre.split(' ').take(2).map((p) => p[0]).join();
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 60, end: 16),
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (_, v, __) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Transform.translate(
                  offset: Offset(v, 0),
                  child: Transform.rotate(angle: -8 * math.pi / 180, child: Avatar(yo, size: 128, border: AppColors.navy)),
                ),
                Transform.translate(
                  offset: Offset(-v, 0),
                  child: Transform.rotate(angle: 8 * math.pi / 180, child: Avatar(c.iniciales, size: 128, border: AppColors.lima)),
                ),
              ]),
            ),
            const SizedBox(height: 28),
            const Text('¡Es un match!', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: AppColors.lima)),
            const SizedBox(height: 10),
            Text('${c.nombre} también quiere entrenar contigo. Ya pueden escribirse.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.5, color: Colors.white.withValues(alpha: 0.85))),
            const SizedBox(height: 36),
            PrimaryButton(
              label: 'Enviar mensaje',
              onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChatScreen(id: c.id))),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                child: const Text('Seguir explorando'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

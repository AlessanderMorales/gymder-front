import 'package:flutter/material.dart';

import 'data/models.dart';
import 'data/repository.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/coach/coach_shell.dart';
import 'screens/student/student_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(GymtasticApp(state: AppState(MockGymRepository())));
}

class GymtasticApp extends StatelessWidget {
  const GymtasticApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Its Gymtastic',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const RootGate(),
      ),
    );
  }
}

/// Decide qué app mostrar según la sesión.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final role = AppScope.of(context).role;
    return switch (role) {
      null => const WelcomeScreen(),
      UserRole.student => const StudentShell(),
      UserRole.coach => const CoachShell(),
    };
  }
}

import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Wordmark(),
            const SizedBox(height: 24),
            Expanded(
              child: Stack(children: [
                const Positioned.fill(child: PhotoPlaceholder(label: 'FOTO DE COACH ENTRENANDO', radius: 28)),
                const Positioned(left: 16, bottom: 16, child: Tag('92% compatible', color: AppColors.lima)),
              ]),
            ),
            const SizedBox(height: 24),
            Text('Encuentra al coach que va contigo', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30, height: 1.15)),
            const SizedBox(height: 8),
            const Text('Desliza, compara planes y escribe solo a quien te interesa.', style: TextStyle(fontSize: 16, color: AppColors.grisAzul)),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Crear cuenta', onPressed: () => push(context, const RegisterScreen())),
            const SizedBox(height: 12),
            SecondaryButton(label: 'Iniciar sesión', onPressed: () => push(context, const LoginScreen())),
            const SizedBox(height: 12),
            const Center(
              child: Text('Al continuar aceptas los Términos y la Privacidad.', style: TextStyle(fontSize: 12, color: AppColors.grisAzul)),
            ),
          ]),
        ),
      ),
    );
  }
}

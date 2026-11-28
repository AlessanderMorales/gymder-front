import 'package:flutter/material.dart';

import '../../navigation.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _show = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_pass.text == 'error') {
      setState(() {
        _loading = false;
        _error = 'Correo o contraseña incorrectos. Inténtalo de nuevo.';
      });
      return;
    }
    AppScope.read(context).login(_email.text.trim());
    enterApp(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            LabeledField(
              label: 'Correo',
              child: TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(hintText: 'tu@correo.com'),
                validator: (v) => _emailRe.hasMatch(v?.trim() ?? '') ? null : 'Escribe un correo con formato válido',
              ),
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Contraseña',
              child: TextFormField(
                controller: _pass,
                obscureText: !_show,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  hintText: 'Tu contraseña',
                  suffixIcon: IconButton(
                    tooltip: _show ? 'Ocultar contraseña' : 'Mostrar contraseña',
                    icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.grisAzul),
                    onPressed: () => setState(() => _show = !_show),
                  ),
                ),
                validator: (v) => (v ?? '').isEmpty ? 'La contraseña es obligatoria' : null,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              AppCard(borderColor: AppColors.error, child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 14))),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => push(context, const ForgotPasswordScreen()),
                child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: _loading ? 'Entrando…' : 'Entrar', loading: _loading, onPressed: _submit),
            const SizedBox(height: 20),
            const Row(children: [
              Expanded(child: Divider()),
              Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('o', style: TextStyle(color: AppColors.grisAzul))),
              Expanded(child: Divider()),
            ]),
            const SizedBox(height: 20),
            SecondaryButton(label: 'Continuar con Google', onPressed: () => _social()),
            const SizedBox(height: 12),
            SecondaryButton(label: 'Continuar con Apple', onPressed: () => _social()),
            const SizedBox(height: 16),
            const Text('Demo: un correo que empiece con "coach" entra como coach; la contraseña "error" muestra el error.',
                style: TextStyle(fontSize: 12, color: AppColors.grisAzul)),
          ]),
        ),
      ),
    );
  }

  void _social() {
    AppScope.read(context).login('alex@correo.com');
    enterApp(context);
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _sent = false;
  String? _err;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _sent
              ? EmptyState(
                  icon: Icons.check,
                  title: 'Te enviamos un enlace',
                  message: 'Revisa tu correo para crear una nueva contraseña.',
                  action: PrimaryButton(label: 'Volver a iniciar sesión', onPressed: () => Navigator.pop(context)),
                )
              : Column(children: [
                  const Text('Escribe tu correo y te enviaremos un enlace para restablecerla.', style: TextStyle(color: AppColors.grisAzul)),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: 'Correo',
                    child: TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(hintText: 'tu@correo.com', errorText: _err),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Enviar enlace',
                    onPressed: () => setState(() {
                      if (_emailRe.hasMatch(_email.text.trim())) {
                        _sent = true;
                      } else {
                        _err = 'Escribe un correo con formato válido';
                      }
                    }),
                  ),
                ]),
        ),
      ),
    );
  }
}

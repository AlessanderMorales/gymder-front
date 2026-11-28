import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../onboarding/coach_onboarding.dart';
import '../onboarding/student_onboarding.dart';

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 1;
  UserRole? _role;
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _terms = false;
  bool _tried = false;
  final _otp = List.generate(6, (_) => TextEditingController());
  final _otpFocus = List.generate(6, (_) => FocusNode());
  String? _otpError;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [_nombre, _email, _pass, ..._otp]) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  int get _strength {
    final p = _pass.text;
    var s = 0;
    if (p.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) s++;
    return s;
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _wait = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_wait <= 1) t.cancel();
      if (mounted) setState(() => _wait--);
    });
  }

  void _next() {
    if (_step == 2) {
      setState(() => _tried = true);
      if (_errNombre != null || _errEmail != null || _errPass != null || !_terms) return;
      _startTimer();
    }
    setState(() => _step++);
  }

  String? get _errNombre => _tried && _nombre.text.trim().length < 3 ? 'Escribe tu nombre completo' : null;
  String? get _errEmail => _tried && !_emailRe.hasMatch(_email.text.trim()) ? 'Escribe un correo con formato válido' : null;
  String? get _errPass => _tried && _pass.text.length < 8 ? 'Usa al menos 8 caracteres' : null;

  void _verify() {
    final code = _otp.map((c) => c.text).join();
    if (code.length < 6) {
      setState(() => _otpError = 'Escribe los 6 dígitos');
      return;
    }
    AppScope.read(context).registrar(rol: _role!, nombreCompleto: _nombre.text.trim(), correo: _email.text.trim());
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => _role == UserRole.coach ? const CoachOnboarding() : const StudentOnboarding(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Crear cuenta', style: TextStyle(fontSize: 17)),
            Text('Paso $_step de 3', style: const TextStyle(fontSize: 13, color: AppColors.grisAzul, fontWeight: FontWeight.w400)),
          ]),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: StepProgress(step: _step, total: 3)),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: switch (_step) {
              1 => _stepRol(),
              2 => _stepCuenta(),
              _ => _stepVerificacion(),
            },
          ),
        ),
      ),
    );
  }

  Widget _roleCard(UserRole r, String t, String d) {
    final sel = _role == r;
    return Semantics(
      selected: sel,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _role = r),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: sel ? AppColors.limaSuave : AppColors.blanco,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: sel ? AppColors.navy : AppColors.gris, width: sel ? 2 : 1),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(d, style: const TextStyle(fontSize: 14, color: AppColors.grisAzul)),
              ]),
            ),
            if (sel)
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(color: AppColors.lima, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 16, color: AppColors.navy),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _stepRol() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('¿Cómo vas a usar la app?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        _roleCard(UserRole.student, 'Soy estudiante, busco coach', 'Desliza perfiles, compara planes y contacta.'),
        const SizedBox(height: 14),
        _roleCard(UserRole.coach, 'Soy coach, quiero conseguir estudiantes', 'Arma tu perfil, publica planes y recibe interesados.'),
        const Spacer(),
        PrimaryButton(label: 'Continuar', onPressed: _role == null ? null : _next),
      ]);

  Widget _stepCuenta() {
    final s = _strength;
    final col = s > 2 ? AppColors.lima : (s > 1 ? AppColors.cian : AppColors.error);
    return ListView(children: [
      Text('Tus datos', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      LabeledField(
        label: 'Nombre completo',
        child: TextField(controller: _nombre, autofillHints: const [AutofillHints.name], decoration: InputDecoration(errorText: _errNombre), onChanged: (_) => setState(() {})),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Correo',
        child: TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(errorText: _errEmail),
          onChanged: (_) => setState(() {}),
        ),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Contraseña',
        child: TextField(
          controller: _pass,
          obscureText: true,
          decoration: InputDecoration(hintText: 'Mínimo 8 caracteres', errorText: _errPass),
          onChanged: (_) => setState(() {}),
        ),
      ),
      const SizedBox(height: 8),
      Row(children: [
        for (var k = 0; k < 4; k++)
          Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: k < 3 ? 4 : 0),
              decoration: BoxDecoration(color: k < s ? col : AppColors.gris, borderRadius: BorderRadius.circular(2)),
            ),
          ),
      ]),
      const SizedBox(height: 4),
      Text('Seguridad: ${['escribe una contraseña', 'débil', 'aceptable', 'buena', 'muy buena'][s]}',
          style: const TextStyle(fontSize: 12, color: AppColors.grisAzul)),
      const SizedBox(height: 10),
      CheckboxListTile(
        value: _terms,
        onChanged: (v) => setState(() => _terms = v ?? false),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: const Text('Acepto los Términos y la Política de privacidad', style: TextStyle(fontSize: 14)),
        subtitle: _tried && !_terms ? const Text('Debes aceptar los términos para continuar', style: TextStyle(color: AppColors.error)) : null,
      ),
      const SizedBox(height: 16),
      PrimaryButton(label: 'Continuar', onPressed: _next),
    ]);
  }

  Widget _stepVerificacion() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Verifica tu correo', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text.rich(TextSpan(style: const TextStyle(color: AppColors.grisAzul, fontSize: 15), children: [
          const TextSpan(text: 'Enviamos un código de 6 dígitos a '),
          TextSpan(text: _email.text, style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)),
          const TextSpan(text: '.'),
        ])),
        const SizedBox(height: 20),
        Row(children: [
          for (var i = 0; i < 6; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 5 ? 8 : 0),
                child: TextField(
                  controller: _otp[i],
                  focusNode: _otpFocus[i],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(counterText: '', contentPadding: const EdgeInsets.symmetric(vertical: 16), semanticCounterText: 'Dígito ${i + 1}'),
                  onChanged: (v) {
                    if (v.isNotEmpty && i < 5) _otpFocus[i + 1].requestFocus();
                    if (v.isEmpty && i > 0) _otpFocus[i - 1].requestFocus();
                  },
                ),
              ),
            ),
        ]),
        const SizedBox(height: 8),
        Text(_otpError ?? 'Demo: cualquier código de 6 dígitos funciona.',
            style: TextStyle(fontSize: 13, color: _otpError != null ? AppColors.error : AppColors.grisAzul)),
        TextButton(
          onPressed: _wait > 0 ? null : () {
            _startTimer();
            showToast(context, 'Código reenviado');
          },
          child: Text(_wait > 0 ? 'Reenviar código en $_wait s' : 'Reenviar código',
              style: TextStyle(fontWeight: FontWeight.w600, color: _wait > 0 ? AppColors.grisAzul : AppColors.navy)),
        ),
        const Spacer(),
        PrimaryButton(label: 'Verificar', onPressed: _verify),
      ]);
}

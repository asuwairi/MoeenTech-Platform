import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';
import '../utils/app_toast.dart';
import '../widgets/brand_logo.dart';
import 'forgot_password_page.dart';
import 'patient_home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _idCtrl = TextEditingController(text: 'MRN-10482');
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  void _login() {
    final s = S.of(context);
    final id = _idCtrl.text.trim();
    final pass = _passCtrl.text;
    if (id.isEmpty) {
      AppToast.error(context: context, message: s.enterId);
      return;
    }
    if (pass.isEmpty) {
      AppToast.error(context: context, message: s.enterPassword);
      return;
    }
    final patient = PatientDb.findByLogin(id);
    if (patient == null || patient.password != pass) {
      AppToast.error(context: context, message: s.invalidLogin);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PatientHome(patient: patient)),
    );
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, _, _) {
    final s = S.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: ValueListenableBuilder<Locale>(
                      valueListenable: AppLocale.locale,
                      builder: (context, locale, _) {
                        final isEn = locale.languageCode == 'en';
                        return FilledButton(
                          onPressed: () => AppLocale.setLocale(
                            Locale(isEn ? 'ar' : 'en'),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 40),
                          ),
                          child: Text(isEn ? 'EN' : 'ع'),
                        );
                      },
                    ),
                  ),
                  const BrandAppIcon(size: 96),
                  const SizedBox(height: 12),
                  Text(
                    s.welcomePatient,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.loginSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _idCtrl,
                    decoration: InputDecoration(
                      labelText: s.patientIdOrMrn,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: s.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordPage(),
                          ),
                        );
                      },
                      child: Text(s.forgotPassword),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      child: Text(s.login),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.demoHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}

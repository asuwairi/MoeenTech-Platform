import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/user.dart';
import '../widgets/brand_logo.dart';
import 'doctor_home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _nameCtrl = TextEditingController(text: 'Dr. Sara Al-Mutairi');

  void _login() {
    final typed = _nameCtrl.text.trim();
    final doctor = MockDb.doctors.firstWhere(
      (d) => d.name.toLowerCase() == typed.toLowerCase(),
      orElse: () => MockDb.doctors.first,
    );
    if (typed.isNotEmpty) doctor.name = typed;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => DoctorHome(doctor: doctor)),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, _, _) {
    final theme = Theme.of(context);
    final s = S.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 1,
            shadowColor: Colors.black26,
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
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: Text(isEn ? 'EN' : 'ع'),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  const BrandAppIcon(size: 112),
                  const SizedBox(height: 16),
                  Text(
                    s.welcomeTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.doctorLoginSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: s.enterDoctorName,
                      hintText: s.nameHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...MockDb.doctors.map(
                    (d) => ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.badge,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      title: Text(d.name, style: const TextStyle(fontSize: 13)),
                      onTap: () => setState(() => _nameCtrl.text = d.name),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0.5,
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        backgroundColor: Colors.green.shade300,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.lock_open),
                      onPressed: _login,
                      label: Text(s.login),
                    ),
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

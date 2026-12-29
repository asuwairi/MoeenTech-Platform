import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';
import '../utils/app_toast.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  int _step = 0;
  Patient? _patient;
  final _mrnCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  static const demoCode = '123456';

  void _sendCode() {
    final s = S.of(context);
    final patient = PatientDb.findByLogin(_mrnCtrl.text);
    if (patient == null) {
      AppToast.error(context: context, message: s.patientNotFound);
      return;
    }
    final phone = _phoneCtrl.text.replaceAll(RegExp(r'\s'), '');
    if (phone != patient.phone) {
      AppToast.error(context: context, message: s.phoneMismatch);
      return;
    }
    _patient = patient;
    AppToast.success(context: context, message: s.codeSent);
    setState(() => _step = 1);
  }

  void _verify() {
    final s = S.of(context);
    if (_codeCtrl.text.trim() != demoCode) {
      AppToast.error(context: context, message: s.invalidCode);
      return;
    }
    setState(() => _step = 2);
  }

  void _save() {
    final s = S.of(context);
    if (_passCtrl.text.length < 4) {
      AppToast.error(context: context, message: s.enterPassword);
      return;
    }
    if (_passCtrl.text != _confirmCtrl.text) {
      AppToast.error(context: context, message: s.passwordMismatch);
      return;
    }
    _patient!.password = _passCtrl.text;
    AppToast.success(context: context, message: s.passwordUpdated);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _mrnCtrl.dispose();
    _phoneCtrl.dispose();
    _codeCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, _, _) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.resetTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            _step == 0
                ? s.resetStepPhone
                : _step == 1
                    ? s.resetStepCode
                    : s.resetStepPassword,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          if (_step == 0) ...[
            TextField(
              controller: _mrnCtrl,
              decoration: InputDecoration(
                labelText: s.hospitalFile,
                prefixIcon: const Icon(Icons.folder_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: s.phoneNumber,
                prefixIcon: const Icon(Icons.phone_outlined),
                hintText: '0551234567',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _sendCode, child: Text(s.sendCode)),
          ] else if (_step == 1) ...[
            TextField(
              controller: _codeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: s.verificationCode,
                prefixIcon: const Icon(Icons.sms_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Text(s.codeSent, style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            FilledButton(onPressed: _verify, child: Text(s.verify)),
          ] else ...[
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: s.newPassword,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: s.confirmPassword,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(s.savePassword)),
          ],
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.backToLogin),
          ),
        ],
      ),
    );
      },
    );
  }
}

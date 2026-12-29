import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';
import '../themes.dart';
import '../utils/friendly_date.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  final Patient patient;
  const ProfilePage({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, locale, _) {
        final s = S.of(context);
        final labs = PatientDb.labs
            .where((l) => l.patientId == patient.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final latestLab = labs.isEmpty ? null : labs.first;
        final classes = PatientDb.medClasses[patient.id] ?? [];
        final medLabel = [
          if (classes.contains('hypoglycemic')) s.medHypoglycemic,
          if (classes.contains('insulin')) s.medInsulin,
        ].join(' · ');
        final medText = medLabel.isEmpty ? s.noMeds : medLabel;
        final isEn = locale.languageCode == 'en';
        final initials = patient.name
            .split(' ')
            .where((p) => p.isNotEmpty)
            .take(2)
            .map((p) => p[0])
            .join();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        '${patient.mrn} · ${patient.diabetesType}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      Text(
                        '${s.physician}: ${patient.physician}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              s.myHealth,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.water_drop, color: AppColors.primary),
                    title: Text(s.bloodSugar),
                    subtitle: Text(
                      latestLab == null
                          ? s.noLabs
                          : '${latestLab.bloodSugar.toStringAsFixed(0)} mg/dL · ${s.hba1c} ${latestLab.hba1c.toStringAsFixed(1)}% · ${friendlyDay(latestLab.date, s)}',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.medication, color: AppColors.primary),
                    title: Text(s.medications),
                    subtitle: Text(medText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              s.settings,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(s.language),
                    subtitle: Text(isEn ? s.english : s.arabic),
                    trailing: Text(
                      isEn ? 'EN' : 'ع',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    onTap: () => AppLocale.setLocale(
                      Locale(isEn ? 'ar' : 'en'),
                    ),
                  ),
                  const Divider(height: 1),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: AppTheme.themeMode,
                    builder: (context, mode, _) {
                      final isDark = mode == ThemeMode.dark;
                      return SwitchListTile(
                        secondary: Icon(
                          isDark ? Icons.dark_mode : Icons.light_mode,
                        ),
                        title: Text(s.appearance),
                        subtitle: Text(isDark ? s.dark : s.light),
                        value: isDark,
                        onChanged: (_) => AppTheme.toggleTheme(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              ),
              icon: const Icon(Icons.logout),
              label: Text(s.logout),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';

class HealthPage extends StatelessWidget {
  final Patient patient;
  const HealthPage({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final labs = PatientDb.labs
        .where((l) => l.patientId == patient.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final meds = PatientDb.meds[patient.id] ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.labResults, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (labs.isEmpty)
          Text(s.noLabs, style: const TextStyle(color: Colors.grey))
        else
          ...labs.map(
            (l) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.biotech, color: AppColors.primary),
                title: Text(
                  '${s.bloodSugar}: ${l.bloodSugar.toStringAsFixed(0)} mg/dL',
                ),
                subtitle: Text(
                  '${s.hba1c}: ${l.hba1c.toStringAsFixed(1)}%\n'
                  '${s.dateLabel}: ${l.date.toLocal().toString().split(' ').first}\n'
                  '${l.notes}',
                ),
                isThreeLine: true,
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(s.mostRecentMeds, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(s.currentTherapy, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 8),
        Builder(
          builder: (_) {
            final classes = PatientDb.medClasses[patient.id] ?? [];
            final hypo = classes.contains('hypoglycemic');
            final insulin = classes.contains('insulin');
            final label = [
              if (hypo) s.medHypoglycemic,
              if (insulin) s.medInsulin,
            ].join(' · ');
            return Card(
              child: ListTile(
                leading: const Icon(Icons.vaccines, color: AppColors.primary),
                title: Text(label.isEmpty ? s.noMeds : label),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        if (meds.isEmpty)
          Text(s.noMeds, style: const TextStyle(color: Colors.grey))
        else
          ...meds.map(
            (m) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.medication, color: AppColors.logo),
                title: Text(m.name),
                subtitle: Text('${m.dose} · ${m.frequency}'),
              ),
            ),
          ),
      ],
    );
  }
}

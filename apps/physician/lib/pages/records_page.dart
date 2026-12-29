import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../model/user.dart';

class RecordsPage extends StatelessWidget {
  final User doctor;
  const RecordsPage({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: MockDb.dataVersion,
      builder: (context, _, _) {
        final checks =
            MockDb.checks.where((c) => c.doctorId == doctor.id).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              s.previousCheckups,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (checks.isEmpty)
              Text(s.noPreviousCheckups)
            else
              ...checks.map((c) {
                final result = MockDb.results.firstWhere(
                  (r) => r.checkId == c.id,
                  orElse: () => Result(
                    checkId: c.id,
                    risk: 'low',
                    recommendation: 'low',
                  ),
                );
                final labs = MockDb.labs
                    .where((l) => l.patientMrn == c.patientMrn)
                    .toList();

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ExpansionTile(
                    title: Text(c.patientName),
                    subtitle: Text(
                      '${c.patientMrn} · ${c.date.toLocal().toString().split('.').first}',
                    ),
                    children: [
                      ListTile(
                        title: Text(
                          '${s.painLevel}: ${c.painLevel} · ${s.riskLevelLabel}: ${s.risk(result.risk)}',
                        ),
                        subtitle: Text(
                          '${s.symptoms}: ${c.symptoms.map((e) => s.symptom(e)).join(', ')}\n'
                          '${s.medications}: ${c.medications.isEmpty ? s.medNone : c.medications.map(s.medication).join(', ')}\n'
                          '${s.images}: ${c.imageNote}',
                        ),
                        isThreeLine: true,
                      ),
                      if (labs.isNotEmpty)
                        ...labs.map(
                          (l) => ListTile(
                            leading: const Icon(Icons.biotech),
                            title: Text(
                              '${s.bloodSugar}: ${l.bloodSugar.toStringAsFixed(1)} mg/dL',
                            ),
                            subtitle: Text(
                              '${s.medications}: ${l.medications.join(', ')}',
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: () {
                              c.status = 'Reviewed';
                              MockDb.bump();
                            },
                            icon: const Icon(Icons.verified),
                            label: Text('${s.markReviewed} (${c.status})'),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

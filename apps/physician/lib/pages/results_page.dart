import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/user.dart';
import '../utils/horizons.dart';
import 'book_appointment_page.dart';

class ResultsPage extends StatelessWidget {
  final User doctor;
  const ResultsPage({super.key, required this.doctor});

  Color _riskColor(String risk) {
    switch (risk) {
      case 'emergency':
        return Colors.red.shade800;
      case 'high':
        return Colors.redAccent;
      case 'medium':
        return Colors.orange.shade600;
      default:
        return Colors.green;
    }
  }

  IconData _riskIcon(String risk) {
    switch (risk) {
      case 'emergency':
        return Icons.warning_amber_rounded;
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.report_problem;
      default:
        return Icons.check_circle;
    }
  }

  HorizonPredictions _horizonsFor(HealthCheck check, Result result) {
    return result.horizons ??
        HorizonMath.build(
          riskKey: result.risk,
          painLevel: check.painLevel,
          symptoms: check.symptoms,
        );
  }

  Widget _horizonChip(S s, String label, HorizonForecast f) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${f.probability}%',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.logo,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              s.risk(f.riskLevel),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _riskColor(f.riskLevel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: MockDb.dataVersion,
      builder: (context, _, _) {
        final checks = MockDb.checks
            .where((c) => c.doctorId == doctor.id)
            .toList()
          ..sort((a, b) {
            final ra = MockDb.results
                .firstWhere(
                  (r) => r.checkId == a.id,
                  orElse: () =>
                      Result(checkId: a.id, risk: 'low', recommendation: 'low'),
                )
                .risk;
            final rb = MockDb.results
                .firstWhere(
                  (r) => r.checkId == b.id,
                  orElse: () =>
                      Result(checkId: b.id, risk: 'low', recommendation: 'low'),
                )
                .risk;
            const order = ['emergency', 'high', 'medium', 'low'];
            return order.indexOf(ra).compareTo(order.indexOf(rb));
          });

        if (checks.isEmpty) {
          return Center(
            child: Text(
              s.noResultsYet,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: checks.length,
          itemBuilder: (_, i) {
            final check = checks[i];
            final result = MockDb.results.firstWhere(
              (r) => r.checkId == check.id,
              orElse: () =>
                  Result(checkId: check.id, risk: 'low', recommendation: 'low'),
            );
            final isEmergency = result.risk == 'emergency';
            final horizons = _horizonsFor(check, result);

            return Card(
              color: isEmergency ? Colors.red.shade50 : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0.5,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _riskIcon(result.risk),
                          color: _riskColor(result.risk),
                          size: 36,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${check.patientName} • ${s.risk(result.risk)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: _riskColor(result.risk),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${check.patientMrn} · ${s.dateLabel}: ${check.date.toLocal().toString().split('.').first}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${s.painLevel}: ${check.painLevel} · ${s.symptoms}: ${check.symptoms.map((e) => s.symptom(e)).join(', ')}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${s.medications}: ${check.medications.isEmpty ? s.medNone : check.medications.map(s.medication).join(', ')}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Text(s.riskRecommendation(result.risk)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.horizonForecasts,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.logo,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.progressionRisk,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _horizonChip(s, s.pred24h, horizons.h24),
                        const SizedBox(width: 8),
                        _horizonChip(s, s.pred48h, horizons.h48),
                        const SizedBox(width: 8),
                        _horizonChip(s, s.pred7d, horizons.d7),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          // Must use root navigator — tab bar nests its own Navigator
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => BookAppointmentPage(
                                patientName: check.patientName,
                                patientMrn: check.patientMrn,
                                urgent: isEmergency,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.event_available_rounded, size: 18),
                        label: Text(s.bookAppointment),
                        style: FilledButton.styleFrom(
                          backgroundColor: isEmergency
                              ? Colors.red.shade700
                              : AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

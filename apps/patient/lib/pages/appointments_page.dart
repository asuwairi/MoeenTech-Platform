import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';
import '../utils/friendly_date.dart';

class AppointmentsPage extends StatelessWidget {
  final Patient patient;
  const AppointmentsPage({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: PatientDb.dataVersion,
      builder: (context, _, _) {
        final all = PatientDb.appointments
            .where((a) => a.patientId == patient.id)
            .toList();
        final upcoming = all.where((a) => a.status == 'scheduled').toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        final previous = all.where((a) => a.status != 'scheduled').toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Text(
              s.myVisits,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              s.upcoming,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            if (upcoming.isEmpty)
              Text(
                s.noUpcoming,
                style: TextStyle(color: Theme.of(context).hintColor),
              )
            else
              ...upcoming.map((a) => _visitCard(context, s, a, upcoming: true)),
            const SizedBox(height: 20),
            Text(
              s.previous,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            if (previous.isEmpty)
              Text(
                s.noPrevious,
                style: TextStyle(color: Theme.of(context).hintColor),
              )
            else
              ...previous.map((a) => _visitCard(context, s, a, upcoming: false)),
          ],
        );
      },
    );
  }

  Widget _visitCard(
    BuildContext context,
    S s,
    Appointment a, {
    required bool upcoming,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: upcoming
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.grey.shade200,
          child: Icon(
            upcoming ? Icons.event : Icons.history,
            color: upcoming ? AppColors.primary : Colors.grey.shade700,
          ),
        ),
        title: Text(
          '${friendlyDay(a.date, s)} · ${clock(a.date)}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${a.clinic}\n${s.withDoctor} ${a.doctor}'
          '${!upcoming && a.result != null ? '\n${a.result}' : ''}',
        ),
        isThreeLine: !upcoming && a.result != null,
        trailing: upcoming
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.scheduled,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              )
            : null,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/patient.dart';
import '../utils/friendly_date.dart';

class UpdatesPage extends StatelessWidget {
  final Patient patient;
  final VoidCallback onSendPhoto;
  final VoidCallback onOpenVisits;
  final VoidCallback onOpenMe;
  final VoidCallback onOpenChat;

  const UpdatesPage({
    super.key,
    required this.patient,
    required this.onSendPhoto,
    required this.onOpenVisits,
    required this.onOpenMe,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: PatientDb.dataVersion,
      builder: (context, _, _) {
        final s = S.of(context);
        final theme = Theme.of(context);
        final upcoming = PatientDb.appointments
            .where((a) => a.patientId == patient.id && a.status == 'scheduled')
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        final next = upcoming.isEmpty ? null : upcoming.first;
        final doctorNotes = PatientDb.updates
            .where((u) => u.patientId == patient.id && u.source == 'doctor')
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final latestDoctor = doctorNotes.isEmpty ? null : doctorNotes.first;
        final labs = PatientDb.labs
            .where((l) => l.patientId == patient.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final lab = labs.isEmpty ? null : labs.first;
        final classes = PatientDb.medClasses[patient.id] ?? [];
        final medLabel = [
          if (classes.contains('hypoglycemic')) s.medHypoglycemic,
          if (classes.contains('insulin')) s.medInsulin,
        ].join(' · ');
        final medText = medLabel.isEmpty ? s.noMeds : medLabel;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Text(
              s.helloName(patient.name.split(' ').first),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${patient.diabetesType} · ${patient.physician}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _stat(
                    context,
                    s.nextAppointment,
                    next == null ? '—' : friendlyDay(next.date, s),
                    Icons.event,
                    onTap: onOpenVisits,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stat(
                    context,
                    s.medications,
                    medText,
                    Icons.vaccines,
                    onTap: onOpenMe,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stat(
                    context,
                    s.lastReading,
                    lab == null ? '—' : lab.bloodSugar.toStringAsFixed(0),
                    Icons.water_drop,
                    onTap: onOpenMe,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _tapCard(
              context,
              onTap: onOpenVisits,
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.event, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: next == null
                        ? Text(s.noUpcoming)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.nextAppointment,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                '${friendlyDay(next.date, s)} · ${clock(next.date)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${next.clinic} · ${next.doctor}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _tapCard(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.secondary,
                        child: Icon(
                          Icons.medical_services,
                          size: 16,
                          color: AppColors.logo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.latestFromDoctor,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (latestDoctor?.risk != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s.risk(latestDoctor!.risk!),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    latestDoctor?.detail ?? s.noDoctorMessage,
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (latestDoctor != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${friendlyDay(latestDoctor.date, s)} · ${clock(latestDoctor.date)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: onSendPhoto,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_camera, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.sendPhoto,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              s.sendPhotoHelp,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _tapCard(
              context,
              onTap: onOpenChat,
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.chatWithDoctor,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          s.requestChat,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tapCard(
    BuildContext context, {
    required Widget child,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

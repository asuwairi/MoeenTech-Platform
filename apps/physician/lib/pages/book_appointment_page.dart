import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';

class BookAppointmentPage extends StatefulWidget {
  final String patientName;
  final String patientMrn;
  final bool urgent;

  const BookAppointmentPage({
    super.key,
    required this.patientName,
    required this.patientMrn,
    this.urgent = false,
  });

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  int _selectedSlot = 0;

  List<String> _slots(S s) {
    if (widget.urgent) {
      return [
        s.slotTodayMorning,
        s.slotTodayAfternoon,
        s.slotTomorrowMorning,
      ];
    }
    return [
      s.slotTomorrowMorning,
      s.slotTomorrowAfternoon,
      s.slotInTwoDays,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final slots = _slots(s);
    final accent = widget.urgent ? Colors.red.shade700 : AppColors.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.bookAppointment),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            s.bookAppointmentSubtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.patientName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.logo,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.patientMrn,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (widget.urgent) ...[
                  const SizedBox(height: 10),
                  Text(
                    s.urgentAppointmentHint,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.chooseTimeSlot,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.logo,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(slots.length, (i) {
            final selected = _selectedSlot == i;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _selectedSlot = i),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? accent : Colors.grey.shade300,
                      width: selected ? 2 : 1,
                    ),
                    color: selected
                        ? accent.withValues(alpha: 0.08)
                        : Colors.white,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected ? accent : Colors.grey,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          slots[i],
                          style: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: AppColors.logo,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            onPressed: () {
              final messenger = ScaffoldMessenger.of(context);
              final message = s.appointmentBooked(widget.patientName);
              Navigator.of(context).pop(true);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: Text(s.confirmAppointment),
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';

class Patient {
  String id;
  String mrn;
  String name;
  String phone;
  String password;
  String diabetesType;
  String physician;
  DateTime lastVisit;

  Patient({
    required this.id,
    required this.mrn,
    required this.name,
    required this.phone,
    required this.password,
    required this.diabetesType,
    required this.physician,
    required this.lastVisit,
  });
}

class CareUpdate {
  String id;
  String patientId;
  String source; // doctor | patient
  String title;
  String detail;
  DateTime date;
  String? risk;
  Uint8List? imageBytes;

  CareUpdate({
    required this.id,
    required this.patientId,
    required this.source,
    required this.title,
    required this.detail,
    required this.date,
    this.risk,
    this.imageBytes,
  });
}

class Appointment {
  String id;
  String patientId;
  DateTime date;
  String doctor;
  String clinic;
  String status; // scheduled | completed | cancelled
  String? result;
  String? risk;

  Appointment({
    required this.id,
    required this.patientId,
    required this.date,
    required this.doctor,
    required this.clinic,
    required this.status,
    this.result,
    this.risk,
  });
}

class LabResult {
  String patientId;
  DateTime date;
  double bloodSugar;
  double hba1c;
  String notes;

  LabResult({
    required this.patientId,
    required this.date,
    required this.bloodSugar,
    required this.hba1c,
    required this.notes,
  });
}

class Medication {
  String name;
  String dose;
  String frequency;

  Medication({
    required this.name,
    required this.dose,
    required this.frequency,
  });
}

/// Sample data dates are relative to today so "upcoming" visits never go stale.
DateTime _d(int daysFromToday, [int hour = 0, int minute = 0]) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day + daysFromToday, hour, minute);
}

class PatientDb {
  static final ValueNotifier<int> dataVersion = ValueNotifier(0);
  static void bump() => dataVersion.value++;

  static List<Patient> patients = [
    Patient(
      id: 'P-10482',
      mrn: 'MRN-10482',
      name: 'Ahmed Al-Rashid',
      phone: '0551234567',
      password: '1234',
      diabetesType: 'Type 2',
      physician: 'Dr. Sara Al-Mutairi',
      lastVisit: _d(-17),
    ),
    Patient(
      id: 'P-20931',
      mrn: 'MRN-20931',
      name: 'Fatima Al-Qahtani',
      phone: '0559876543',
      password: '1234',
      diabetesType: 'Type 2',
      physician: 'Dr. Omar Al-Harbi',
      lastVisit: _d(-25),
    ),
  ];

  static List<CareUpdate> updates = [
    CareUpdate(
      id: 'u1',
      patientId: 'P-10482',
      source: 'doctor',
      title: 'Follow-up note',
      detail:
          'Wound looking cleaner. Continue daily dressing and keep the foot elevated. Recheck in clinic as scheduled.',
      date: _d(-17, 14, 20),
      risk: 'medium',
    ),
    CareUpdate(
      id: 'u2',
      patientId: 'P-10482',
      source: 'doctor',
      title: 'Assessment result',
      detail:
          'Moderate risk. Monitor redness and report if pain rises above 6/10.',
      date: _d(-25, 9, 5),
      risk: 'medium',
    ),
  ];

  static List<Appointment> appointments = [
    Appointment(
      id: 'a1',
      patientId: 'P-10482',
      date: _d(3, 10),
      doctor: 'Dr. Sara Al-Mutairi',
      clinic: 'Diabetic Foot Clinic',
      status: 'scheduled',
    ),
    Appointment(
      id: 'a2',
      patientId: 'P-10482',
      date: _d(10, 9),
      doctor: 'Dr. Sara Al-Mutairi',
      clinic: 'Wound Care',
      status: 'scheduled',
    ),
    Appointment(
      id: 'a3',
      patientId: 'P-10482',
      date: _d(-17, 14),
      doctor: 'Dr. Sara Al-Mutairi',
      clinic: 'Diabetic Foot Clinic',
      status: 'completed',
      result: 'Moderate risk — continue dressing, return in 1 week.',
      risk: 'medium',
    ),
    Appointment(
      id: 'a4',
      patientId: 'P-10482',
      date: _d(-25, 9),
      doctor: 'Dr. Sara Al-Mutairi',
      clinic: 'Diabetic Foot Clinic',
      status: 'completed',
      result: 'Early redness noted. Education provided.',
      risk: 'low',
    ),
  ];

  static List<LabResult> labs = [
    LabResult(
      patientId: 'P-20931',
      date: _d(-26),
      bloodSugar: 132,
      hba1c: 6.9,
      notes: 'Within personal target range.',
    ),
    LabResult(
      patientId: 'P-10482',
      date: _d(-18),
      bloodSugar: 145,
      hba1c: 7.4,
      notes: 'Fasting glucose slightly above target.',
    ),
    LabResult(
      patientId: 'P-10482',
      date: _d(-54),
      bloodSugar: 162,
      hba1c: 7.8,
      notes: 'Improved vs previous quarter.',
    ),
  ];

  /// Therapy classes recorded with the image assessment: hypoglycemic, insulin.
  static final Map<String, List<String>> medClasses = {
    'P-10482': ['hypoglycemic', 'insulin'],
    'P-20931': ['hypoglycemic'],
  };

  static final Map<String, List<Medication>> meds = {
    'P-10482': [
      Medication(
        name: 'Metformin',
        dose: '1000 mg',
        frequency: 'Twice daily · hypoglycemic agent',
      ),
      Medication(
        name: 'Insulin glargine',
        dose: '18 units',
        frequency: 'At bedtime · insulin',
      ),
    ],
    'P-20931': [
      Medication(
        name: 'Metformin',
        dose: '500 mg',
        frequency: 'Twice daily · hypoglycemic agent',
      ),
    ],
  };

  static Patient? findByLogin(String raw) {
    final q = raw.trim().toLowerCase();
    for (final p in patients) {
      if (p.mrn.toLowerCase() == q || p.id.toLowerCase() == q) return p;
    }
    return null;
  }
}

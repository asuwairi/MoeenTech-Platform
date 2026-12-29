import 'package:flutter/material.dart';

class User {
  String id;
  String name;
  String role;

  User({required this.id, required this.name, required this.role});
}

class HealthCheck {
  String id;
  String doctorId;
  String patientName;
  String patientMrn;
  DateTime date;
  int painLevel;
  List<String> symptoms;
  List<String> medications;
  String imageNote;
  String status;

  HealthCheck({
    required this.id,
    required this.doctorId,
    required this.patientName,
    required this.patientMrn,
    required this.date,
    required this.painLevel,
    required this.symptoms,
    this.medications = const [],
    required this.imageNote,
    this.status = 'Pending',
  });
}

class HorizonForecast {
  final int probability;
  final String riskLevel;

  const HorizonForecast({
    required this.probability,
    required this.riskLevel,
  });
}

class HorizonPredictions {
  final HorizonForecast h24;
  final HorizonForecast h48;
  final HorizonForecast d7;

  const HorizonPredictions({
    required this.h24,
    required this.h48,
    required this.d7,
  });
}

class Result {
  String checkId;
  String risk;
  String recommendation;
  HorizonPredictions? horizons;

  Result({
    required this.checkId,
    required this.risk,
    required this.recommendation,
    this.horizons,
  });
}

class Lab {
  String patientMrn;
  DateTime date;
  double bloodSugar;
  List<String> medications;

  Lab({
    required this.patientMrn,
    required this.date,
    required this.bloodSugar,
    required this.medications,
  });
}

class MockDb {
  static List<User> doctors = [
    User(id: 'd1', name: 'Dr. Sara Al-Mutairi', role: 'doctor'),
    User(id: 'd2', name: 'Dr. Omar Al-Harbi', role: 'doctor'),
  ];

  static List<HealthCheck> checks = [];
  static List<Result> results = [];
  static List<Lab> labs = [
    Lab(
      patientMrn: 'MRN-10482',
      date: DateTime(2026, 2, 1),
      bloodSugar: 145,
      medications: ['Metformin', 'Insulin'],
    ),
  ];

  static final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);
  static void bump() => dataVersion.value++;
}

import { buildHorizonPredictions } from "./horizons";
import type {
  AnalyticsDataPoint,
  AssessmentCase,
  LabResult,
  ModelMetrics,
  Patient,
  PlatformKPI,
} from "./types";

export const MOCK_PATIENTS: Patient[] = [
  {
    mrn: "MRN-10482",
    name: "Ahmed Al-Rashid",
    nameAr: "أحمد الرashid",
    age: 58,
    gender: "male",
    diabetesType: "type2",
    diabetesDurationYears: 12,
    hba1c: 8.4,
    medications: ["Metformin 1000mg", "Insulin Glargine", "Atorvastatin 20mg"],
    previousUlcerHistory: true,
    lastVisit: "2026-06-15",
    phone: "+966 50 123 4567",
  },
  {
    mrn: "MRN-20931",
    name: "Fatima Al-Qahtani",
    nameAr: "فاطمة القحطاني",
    age: 64,
    gender: "female",
    diabetesType: "type2",
    diabetesDurationYears: 18,
    hba1c: 9.1,
    medications: ["Insulin Lispro", "Empagliflozin", "Aspirin 81mg"],
    previousUlcerHistory: false,
    lastVisit: "2026-07-02",
    phone: "+966 55 987 6543",
  },
  {
    mrn: "MRN-31567",
    name: "Khalid Al-Otaibi",
    nameAr: "خالد العتيبي",
    age: 52,
    gender: "male",
    diabetesType: "type1",
    diabetesDurationYears: 28,
    hba1c: 7.6,
    medications: ["Insulin Pump", "Lisinopril 10mg"],
    previousUlcerHistory: true,
    lastVisit: "2026-05-28",
    phone: "+966 54 456 7890",
  },
  {
    mrn: "MRN-42108",
    name: "Noura Al-Dosari",
    nameAr: "نورة الدوسري",
    age: 71,
    gender: "female",
    diabetesType: "type2",
    diabetesDurationYears: 22,
    hba1c: 8.9,
    medications: ["Metformin", "Gliclazide", "Insulin NPH"],
    previousUlcerHistory: true,
    lastVisit: "2026-07-10",
    phone: "+966 56 321 0987",
  },
];

export const MOCK_LABS: Record<string, LabResult[]> = {
  "MRN-10482": [
    { name: "HbA1c", value: "8.4", unit: "%", flag: "high" },
    { name: "Fasting Glucose", value: "165", unit: "mg/dL", flag: "high" },
    { name: "Creatinine", value: "1.1", unit: "mg/dL", flag: "normal" },
    { name: "eGFR", value: "78", unit: "mL/min", flag: "normal" },
    { name: "CRP", value: "12.4", unit: "mg/L", flag: "high" },
  ],
  "MRN-20931": [
    { name: "HbA1c", value: "9.1", unit: "%", flag: "high" },
    { name: "Fasting Glucose", value: "188", unit: "mg/dL", flag: "high" },
    { name: "Creatinine", value: "0.9", unit: "mg/dL", flag: "normal" },
    { name: "eGFR", value: "92", unit: "mL/min", flag: "normal" },
    { name: "CRP", value: "3.2", unit: "mg/L", flag: "normal" },
  ],
};

const _seedCases: Omit<AssessmentCase, "horizons">[] = [
  {
    id: "CASE-2026-0142",
    patientMrn: "MRN-10482",
    patientName: "Ahmed Al-Rashid",
    physician: "Dr. Sara Al-Mutairi",
    department: "Endocrinology",
    status: "completed",
    riskLevel: "moderate",
    prediction: "ulcer",
    confidence: 0.87,
    imageQualityScore: 92,
    createdAt: "2026-07-18T08:30:00",
    completedAt: "2026-07-18T08:42:00",
    followUpDays: 5,
  },
  {
    id: "CASE-2026-0143",
    patientMrn: "MRN-20931",
    patientName: "Fatima Al-Qahtani",
    physician: "Dr. Omar Al-Harbi",
    department: "Diabetic Foot Clinic",
    status: "in_review",
    riskLevel: "high",
    prediction: "ulcer",
    confidence: 0.94,
    imageQualityScore: 88,
    createdAt: "2026-07-18T09:15:00",
  },
  {
    id: "CASE-2026-0144",
    patientMrn: "MRN-31567",
    patientName: "Khalid Al-Otaibi",
    physician: "Dr. Sara Al-Mutairi",
    department: "Endocrinology",
    status: "completed",
    riskLevel: "low",
    prediction: "normal",
    confidence: 0.91,
    imageQualityScore: 95,
    createdAt: "2026-07-18T07:45:00",
    completedAt: "2026-07-18T07:52:00",
    followUpDays: 14,
  },
  {
    id: "CASE-2026-0145",
    patientMrn: "MRN-42108",
    patientName: "Noura Al-Dosari",
    physician: "Dr. Fahad Al-Shehri",
    department: "Wound Care",
    status: "escalated",
    riskLevel: "critical",
    prediction: "ulcer",
    confidence: 0.96,
    imageQualityScore: 90,
    createdAt: "2026-07-18T10:00:00",
    followUpDays: 0,
  },
  {
    id: "CASE-2026-0138",
    patientMrn: "MRN-10482",
    patientName: "Ahmed Al-Rashid",
    physician: "Dr. Omar Al-Harbi",
    department: "Diabetic Foot Clinic",
    status: "completed",
    riskLevel: "moderate",
    prediction: "ulcer",
    confidence: 0.82,
    imageQualityScore: 86,
    createdAt: "2026-07-17T14:20:00",
    completedAt: "2026-07-17T14:35:00",
    followUpDays: 7,
  },
];

export const MOCK_CASES: AssessmentCase[] = _seedCases.map((c) => ({
  ...c,
  horizons: buildHorizonPredictions({
    riskLevel: c.riskLevel,
    confidence: c.confidence,
  }),
}));

export const PLATFORM_KPIS: PlatformKPI[] = [
  { label: "Total Assessments", value: 1247, change: 12.4, trend: "up" },
  { label: "Ulcers Detected", value: 342, change: 8.2, trend: "up" },
  { label: "Model Accuracy", value: "91.2", unit: "%", change: 1.8, trend: "up" },
  { label: "Sensitivity", value: "95.6", unit: "%", change: 0.4, trend: "up" },
  { label: "Avg. Assessment Time", value: "4.2", unit: "min", change: -18, trend: "down" },
  { label: "High-Risk Escalations", value: 89, change: 15.3, trend: "up" },
  { label: "Missed Diagnoses", value: "2.1", unit: "%", change: -0.8, trend: "down" },
  { label: "Physician Adoption", value: "87", unit: "%", change: 5.2, trend: "up" },
];

export const ANALYTICS_TIMELINE: AnalyticsDataPoint[] = [
  { date: "Jul 12", assessments: 142, ulcersDetected: 38, highRiskCases: 12 },
  { date: "Jul 13", assessments: 156, ulcersDetected: 41, highRiskCases: 15 },
  { date: "Jul 14", assessments: 168, ulcersDetected: 45, highRiskCases: 11 },
  { date: "Jul 15", assessments: 134, ulcersDetected: 36, highRiskCases: 9 },
  { date: "Jul 16", assessments: 189, ulcersDetected: 52, highRiskCases: 18 },
  { date: "Jul 17", assessments: 201, ulcersDetected: 58, highRiskCases: 21 },
  { date: "Jul 18", assessments: 98, ulcersDetected: 28, highRiskCases: 8 },
];

export const MODEL_METRICS: ModelMetrics = {
  accuracy: 91.2,
  sensitivity: 95.6,
  specificity: 88.4,
  precision: 89.7,
  f1Score: 92.5,
  aucRoc: 94.8,
};

export const DEPARTMENTS = [
  "Endocrinology",
  "Diabetic Foot Clinic",
  "Wound Care",
  "Internal Medicine",
];

export const PHYSICIANS = [
  "Dr. Sara Al-Mutairi",
  "Dr. Omar Al-Harbi",
  "Dr. Fahad Al-Shehri",
  "Dr. Layla Al-Ghamdi",
];

export function searchPatients(query: string): Patient[] {
  const q = query.toLowerCase().trim();
  if (!q) return MOCK_PATIENTS;
  return MOCK_PATIENTS.filter(
    (p) =>
      p.mrn.toLowerCase().includes(q) ||
      p.name.toLowerCase().includes(q) ||
      p.nameAr.includes(q)
  );
}

export function getPatientByMrn(mrn: string): Patient | undefined {
  return MOCK_PATIENTS.find((p) => p.mrn === mrn);
}

export function getLabsForPatient(mrn: string): LabResult[] {
  return MOCK_LABS[mrn] ?? [
    { name: "HbA1c", value: "7.8", unit: "%", flag: "high" },
    { name: "Fasting Glucose", value: "142", unit: "mg/dL", flag: "high" },
    { name: "Creatinine", value: "1.0", unit: "mg/dL", flag: "normal" },
  ];
}

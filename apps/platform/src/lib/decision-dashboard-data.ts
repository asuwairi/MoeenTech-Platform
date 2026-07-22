export type DashboardRange = "7d" | "30d" | "90d";

export type KpiDelta = {
  change: number | null;
  direction: "up" | "down" | "flat";
};

export type DashboardKpi = {
  id:
    | "totalCheckups"
    | "complianceIndex"
    | "criticalCases"
    | "highRiskForecast"
    | "regionsCovered"
    | "avgResponseTime";
  value: number;
  unit?: "%" | "h";
  decimals?: number;
  delta: KpiDelta;
};

export type NamedCount = { key: string; count: number };

export type RegionRow = {
  regionKey: string;
  totalPatients: number;
  urgentCases: number;
  criticalRate: number;
  avgResponseHours: number;
};

export type DoctorAlert = {
  id: string;
  severity: "critical" | "high" | "moderate";
  titleKey: string;
  detailKey: string;
  physician: string;
  patient: string;
  regionKey: string;
  sentAt: string;
  channel: "push" | "sms" | "in_app";
  status: "sent" | "acknowledged" | "pending";
};

export type DashboardSnapshot = {
  kpis: DashboardKpi[];
  ageGroups: NamedCount[];
  symptoms: NamedCount[];
  forecast: { label: string; lastMonth: number; nextMonth: number }[];
  riskFactors: NamedCount[];
  regions: RegionRow[];
};

const AGE_GROUPS: NamedCount[] = [
  { key: "ageOver70", count: 167 },
  { key: "age56to70", count: 598 },
  { key: "age40to55", count: 538 },
  { key: "ageUnder40", count: 179 },
];

const SYMPTOMS: NamedCount[] = [
  { key: "symptomPain", count: 1017 },
  { key: "symptomRedness", count: 861 },
  { key: "symptomSwelling", count: 777 },
  { key: "symptomNumbness", count: 478 },
  { key: "symptomWounds", count: 383 },
  { key: "symptomColorChange", count: 335 },
];

/** Radar-scale scores (0–100) for Riyadh risk-factor profile */
const RISK_FACTORS: NamedCount[] = [
  { key: "riskAgeOver60", count: 92 },
  { key: "riskPain", count: 78 },
  { key: "riskLowCompliance", count: 38 },
  { key: "riskSymptomRecurrence", count: 84 },
  { key: "riskDurationOver10y", count: 72 },
];

/**
 * All 13 administrative regions of the Kingdom of Saudi Arabia.
 * 30d totals align with dashboard KPIs: 2,572 exams / 103 critical cases.
 */
const REGIONS: RegionRow[] = [
  {
    regionKey: "regionRiyadh",
    totalPatients: 533,
    urgentCases: 18,
    criticalRate: 3.4,
    avgResponseHours: 4.4,
  },
  {
    regionKey: "regionMakkah",
    totalPatients: 450,
    urgentCases: 15,
    criticalRate: 3.3,
    avgResponseHours: 5.9,
  },
  {
    regionKey: "regionEastern",
    totalPatients: 415,
    urgentCases: 13,
    criticalRate: 3.1,
    avgResponseHours: 4.9,
  },
  {
    regionKey: "regionAsir",
    totalPatients: 214,
    urgentCases: 9,
    criticalRate: 4.2,
    avgResponseHours: 6.9,
  },
  {
    regionKey: "regionMadinah",
    totalPatients: 178,
    urgentCases: 6,
    criticalRate: 3.4,
    avgResponseHours: 5.4,
  },
  {
    regionKey: "regionJazan",
    totalPatients: 154,
    urgentCases: 11,
    criticalRate: 7.1,
    avgResponseHours: 7.9,
  },
  {
    regionKey: "regionQassim",
    totalPatients: 142,
    urgentCases: 7,
    criticalRate: 4.9,
    avgResponseHours: 4.9,
  },
  {
    regionKey: "regionTabuk",
    totalPatients: 114,
    urgentCases: 5,
    criticalRate: 4.4,
    avgResponseHours: 6.1,
  },
  {
    regionKey: "regionHail",
    totalPatients: 100,
    urgentCases: 4,
    criticalRate: 4.0,
    avgResponseHours: 5.7,
  },
  {
    regionKey: "regionNajran",
    totalPatients: 82,
    urgentCases: 6,
    criticalRate: 7.3,
    avgResponseHours: 8.2,
  },
  {
    regionKey: "regionAlBahah",
    totalPatients: 74,
    urgentCases: 4,
    criticalRate: 5.4,
    avgResponseHours: 6.4,
  },
  {
    regionKey: "regionNorthernBorders",
    totalPatients: 60,
    urgentCases: 3,
    criticalRate: 5.0,
    avgResponseHours: 7.2,
  },
  {
    regionKey: "regionAlJawf",
    totalPatients: 56,
    urgentCases: 2,
    criticalRate: 3.6,
    avgResponseHours: 6.8,
  },
];

const FORECAST_BASE = [
  18, 22, 19, 25, 28, 24, 31, 27, 33, 30, 35, 32, 38, 36, 40, 37, 42, 39, 44,
  41, 46, 43, 48, 45, 50, 47, 52, 49, 54, 51,
];

const DOCTOR_ALERTS: DoctorAlert[] = [
  {
    id: "ALT-1042",
    severity: "critical",
    titleKey: "alertCriticalTitle",
    detailKey: "alertCriticalDetail",
    physician: "Dr. Sara Al-Mutairi",
    patient: "Ahmed Al-Rashid",
    regionKey: "regionRiyadh",
    sentAt: "2026-07-18T09:12:00",
    channel: "push",
    status: "sent",
  },
  {
    id: "ALT-1041",
    severity: "high",
    titleKey: "alertWorseningTitle",
    detailKey: "alertWorseningDetail",
    physician: "Dr. Omar Al-Harbi",
    patient: "Fatima Al-Qahtani",
    regionKey: "regionMakkah",
    sentAt: "2026-07-18T08:40:00",
    channel: "sms",
    status: "acknowledged",
  },
  {
    id: "ALT-1040",
    severity: "high",
    titleKey: "alertDelayedTitle",
    detailKey: "alertDelayedDetail",
    physician: "Dr. Fahad Al-Shehri",
    patient: "Khalid Al-Otaibi",
    regionKey: "regionJazan",
    sentAt: "2026-07-18T07:55:00",
    channel: "in_app",
    status: "pending",
  },
  {
    id: "ALT-1039",
    severity: "moderate",
    titleKey: "alertComplianceTitle",
    detailKey: "alertComplianceDetail",
    physician: "Dr. Layla Al-Ghamdi",
    patient: "Noura Al-Dosari",
    regionKey: "regionEastern",
    sentAt: "2026-07-17T16:20:00",
    channel: "push",
    status: "sent",
  },
  {
    id: "ALT-1038",
    severity: "critical",
    titleKey: "alertEscalationTitle",
    detailKey: "alertEscalationDetail",
    physician: "Dr. Sara Al-Mutairi",
    patient: "Mohammed Al-Harthi",
    regionKey: "regionAsir",
    sentAt: "2026-07-17T14:05:00",
    channel: "sms",
    status: "acknowledged",
  },
];

function scaleCount(n: number, factor: number) {
  return Math.max(1, Math.round(n * factor));
}

function buildForecast(factor: number) {
  return FORECAST_BASE.map((v, i) => {
    const day = i + 1;
    const lastMonth = scaleCount(v, factor);
    const nextMonth = scaleCount(v * 1.12 + (i % 5), factor);
    return {
      label: String(day),
      lastMonth,
      nextMonth,
    };
  });
}

function buildSnapshot(factor: number, responseHours: number): DashboardSnapshot {
  return {
    kpis: [
      {
        id: "totalCheckups",
        value: scaleCount(2572, factor),
        delta: { change: 17.3, direction: "up" },
      },
      {
        id: "complianceIndex",
        value: 84.5,
        unit: "%",
        decimals: 1,
        delta: { change: 0.6, direction: "up" },
      },
      {
        id: "criticalCases",
        value: scaleCount(103, factor),
        delta: { change: 17.0, direction: "up" },
      },
      {
        id: "highRiskForecast",
        value: scaleCount(163, factor),
        delta: { change: 6.5, direction: "up" },
      },
      {
        id: "regionsCovered",
        value: 13,
        delta: { change: null, direction: "flat" },
      },
      {
        id: "avgResponseTime",
        value: responseHours,
        unit: "h",
        decimals: 1,
        delta: { change: 3.2, direction: "up" },
      },
    ],
    ageGroups: AGE_GROUPS.map((g) => ({
      ...g,
      count: scaleCount(g.count, factor),
    })),
    symptoms: SYMPTOMS.map((s) => ({
      ...s,
      count: scaleCount(s.count, factor),
    })),
    forecast: buildForecast(factor),
    riskFactors: RISK_FACTORS,
    regions: REGIONS.map((r) => ({
      ...r,
      totalPatients: scaleCount(r.totalPatients, factor),
      urgentCases: scaleCount(r.urgentCases, factor),
      avgResponseHours: Number(
        (r.avgResponseHours * (responseHours / 6.5)).toFixed(1)
      ),
    })),
  };
}

const SNAPSHOTS: Record<DashboardRange, DashboardSnapshot> = {
  "7d": buildSnapshot(0.28, 5.8),
  "30d": buildSnapshot(1, 6.5),
  "90d": buildSnapshot(2.75, 7.1),
};

export function getDecisionDashboard(range: DashboardRange): DashboardSnapshot {
  return SNAPSHOTS[range];
}

export function getDoctorAlerts(): DoctorAlert[] {
  return DOCTOR_ALERTS;
}

export function getUnreadAlertCount(): number {
  return DOCTOR_ALERTS.filter(
    (a) => a.status === "pending" || a.status === "sent"
  ).length;
}

export type RiskLevel = "low" | "moderate" | "high" | "critical";

export type CaseStatus =
  | "pending"
  | "in_review"
  | "completed"
  | "escalated";

export type PredictionLabel = "normal" | "ulcer";

export interface Patient {
  mrn: string;
  name: string;
  nameAr: string;
  age: number;
  gender: "male" | "female";
  diabetesType: "type1" | "type2";
  diabetesDurationYears: number;
  hba1c: number;
  medications: string[];
  previousUlcerHistory: boolean;
  lastVisit: string;
  phone: string;
}

export interface LabResult {
  name: string;
  value: string;
  unit: string;
  flag?: "normal" | "high" | "low";
}

/** Predicted ulcer progression risk at a clinical time horizon. */
export interface HorizonForecast {
  /** Ulcer / complication probability 0–100 */
  probability: number;
  riskLevel: RiskLevel;
  label: PredictionLabel;
}

export interface HorizonPredictions {
  h24: HorizonForecast;
  h48: HorizonForecast;
  d7: HorizonForecast;
}

export interface AssessmentCase {
  id: string;
  patientMrn: string;
  patientName: string;
  physician: string;
  department: string;
  status: CaseStatus;
  riskLevel: RiskLevel;
  prediction: PredictionLabel;
  confidence: number;
  imageQualityScore: number;
  createdAt: string;
  completedAt?: string;
  followUpDays?: number;
  /** Short-term forecasts: 24h, 48h, 7 days */
  horizons?: HorizonPredictions;
}

export interface PredictionResult {
  label: PredictionLabel;
  confidence: number;
  riskLevel: RiskLevel;
  imageQuality: {
    score: number;
    passed: boolean;
    issues: string[];
  };
  recommendation: ClinicalRecommendation;
  gradCamRegions: GradCamRegion[];
}

export interface GradCamRegion {
  x: number;
  y: number;
  width: number;
  height: number;
  intensity: number;
}

export interface ClinicalRecommendation {
  riskLevel: RiskLevel;
  interpretation: string;
  action: string;
  followUp: string;
  priority: number;
}

export interface PlatformKPI {
  label: string;
  value: string | number;
  change?: number;
  unit?: string;
  trend?: "up" | "down" | "neutral";
}

export interface AnalyticsDataPoint {
  date: string;
  assessments: number;
  ulcersDetected: number;
  highRiskCases: number;
}

export interface ModelMetrics {
  accuracy: number;
  sensitivity: number;
  specificity: number;
  precision: number;
  f1Score: number;
  aucRoc: number;
}

export const RISK_CONFIG: Record<
  RiskLevel,
  {
    label: string;
    labelAr: string;
    color: string;
    bgColor: string;
    interpretation: string;
    action: string;
    followUp: string;
  }
> = {
  low: {
    label: "Low Risk",
    labelAr: "خطر منخفض",
    color: "text-emerald-700",
    bgColor: "bg-emerald-50 border-emerald-200",
    interpretation: "No active ulcer or minor abnormality detected",
    action: "Preventive monitoring and patient education",
    followUp: "Within 2 weeks",
  },
  moderate: {
    label: "Moderate Risk",
    labelAr: "خطر متوسط",
    color: "text-amber-700",
    bgColor: "bg-amber-50 border-amber-200",
    interpretation: "Early ulcer indication or localized abnormality",
    action: "Physician reassessment and diabetic foot clinic referral",
    followUp: "Within 3–7 days",
  },
  high: {
    label: "High Risk",
    labelAr: "خطر مرتفع",
    color: "text-orange-700",
    bgColor: "bg-orange-50 border-orange-200",
    interpretation: "Clear ulcer presence with elevated complication risk",
    action: "Immediate wound care specialist consultation",
    followUp: "Within 24–48 hours",
  },
  critical: {
    label: "Critical Risk",
    labelAr: "خطر حرج",
    color: "text-red-700",
    bgColor: "bg-red-50 border-red-200",
    interpretation: "Severe ulcer suspicion, infection, or gangrene indicators",
    action: "Urgent escalation and emergency intervention",
    followUp: "Immediate",
  },
};

export const WORKFLOW_STEPS = [
  { step: 1, title: "Patient Encounter", description: "Initiate clinical assessment" },
  { step: 2, title: "Data Retrieval", description: "Fetch patient profile from BestCare HIS" },
  { step: 3, title: "Image Upload", description: "Acquire diabetic foot clinical image" },
  { step: 4, title: "Quality Validation", description: "Validate clarity, angle, and resolution" },
  { step: 5, title: "AI Analysis", description: "Run predictive model on validated image" },
  { step: 6, title: "Risk Stratification", description: "Assign clinical risk category" },
  { step: 7, title: "Explainability", description: "Review Grad-CAM heatmap regions" },
  { step: 8, title: "Clinical Decision", description: "Review AI recommendation" },
  { step: 9, title: "Documentation", description: "Save findings to BestCare HIS" },
  { step: 10, title: "Follow-Up", description: "Schedule referral or follow-up" },
] as const;

import type { AssessmentCase } from "@moeentech/shared";

export type StoredCase = AssessmentCase & {
  painLevel?: number;
  symptoms?: string[];
  source?: "seed" | "physician-app";
};

export type IncomingCase = {
  id?: string;
  patientName: string;
  patientMrn?: string;
  physician?: string;
  physicianName?: string;
  doctorId?: string;
  department?: string;
  pain?: number;
  painLevel?: number;
  symptoms?: string[];
  risk?: string;
  riskLevel?: string;
  imageCount?: number;
  prediction?: "normal" | "ulcer";
  confidence?: number;
};

import { promises as fs } from "fs";
import path from "path";
import {
  MOCK_CASES,
  buildHorizonPredictions,
  type AnalyticsDataPoint,
  type RiskLevel,
} from "@moeentech/shared";
import type { IncomingCase, StoredCase } from "@/lib/case-types";

export type { IncomingCase, StoredCase } from "@/lib/case-types";

type DbShape = {
  cases: StoredCase[];
};

const DATA_DIR = process.cwd().includes(`${path.sep}apps${path.sep}platform`)
  ? path.join(process.cwd(), "data")
  : path.join(process.cwd(), "apps", "platform", "data");
const DB_PATH = path.join(DATA_DIR, "local-db.json");

async function ensureDb(): Promise<DbShape> {
  try {
    const raw = await fs.readFile(DB_PATH, "utf8");
    const parsed = JSON.parse(raw) as DbShape;
    if (Array.isArray(parsed.cases)) return parsed;
  } catch {
    /* create below */
  }

  const seeded: DbShape = {
    cases: MOCK_CASES.map((c) => ({
      ...c,
      horizons:
        c.horizons ??
        buildHorizonPredictions({
          riskLevel: c.riskLevel,
          confidence: c.confidence,
        }),
      source: "seed" as const,
    })),
  };
  await fs.mkdir(DATA_DIR, { recursive: true });
  await fs.writeFile(DB_PATH, JSON.stringify(seeded, null, 2), "utf8");
  return seeded;
}

async function writeDb(db: DbShape) {
  await fs.mkdir(DATA_DIR, { recursive: true });
  await fs.writeFile(DB_PATH, JSON.stringify(db, null, 2), "utf8");
}

export async function listCases(): Promise<StoredCase[]> {
  const db = await ensureDb();
  return [...db.cases]
    .map((c) => ({
      ...c,
      horizons:
        c.horizons ??
        buildHorizonPredictions({
          riskLevel: c.riskLevel,
          painLevel: c.painLevel,
          symptoms: c.symptoms,
          confidence: c.confidence,
        }),
    }))
    .sort(
      (a, b) =>
        new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
}

export async function getCase(id: string): Promise<StoredCase | null> {
  const db = await ensureDb();
  return db.cases.find((c) => c.id === id) ?? null;
}

const RISK_MAP: Record<string, RiskLevel> = {
  low: "low",
  medium: "moderate",
  moderate: "moderate",
  high: "high",
  emergency: "critical",
  critical: "critical",
};

function mapRisk(raw?: string, pain = 0, symptoms: string[] = []): RiskLevel {
  if (raw && RISK_MAP[raw.toLowerCase()]) return RISK_MAP[raw.toLowerCase()];
  let score = pain;
  for (const sym of symptoms) {
    if (["fever", "open_wound", "redness"].includes(sym)) score += 3;
    if (["numbness", "swelling", "itching"].includes(sym)) score += 2;
  }
  if (score >= 12) return "critical";
  if (score >= 8) return "high";
  if (score >= 4) return "moderate";
  return "low";
}

export async function createCase(input: IncomingCase): Promise<StoredCase> {
  const db = await ensureDb();
  const pain = input.painLevel ?? input.pain ?? 0;
  const symptoms = input.symptoms ?? [];
  const riskLevel = mapRisk(input.riskLevel ?? input.risk, pain, symptoms);
  const prediction =
    input.prediction ??
    (riskLevel === "low" || riskLevel === "moderate" ? "normal" : "ulcer");
  const confidence =
    input.confidence ??
    Math.min(0.98, 0.75 + pain * 0.02 + symptoms.length * 0.01);

  const now = new Date().toISOString();
  const id =
    input.id?.trim() ||
    `CASE-${new Date().getFullYear()}-${String(db.cases.length + 200).padStart(4, "0")}`;

  const stored: StoredCase = {
    id,
    patientMrn:
      input.patientMrn?.trim() ||
      `MRN-${Date.now().toString().slice(-5)}`,
    patientName: input.patientName.trim(),
    physician:
      input.physicianName?.trim() ||
      input.physician?.trim() ||
      "Physician",
    department: input.department?.trim() || "Diabetic Foot Clinic",
    status:
      riskLevel === "critical" || riskLevel === "high"
        ? "escalated"
        : "pending",
    riskLevel,
    prediction,
    confidence: Number(confidence.toFixed(2)),
    imageQualityScore: Math.min(
      98,
      70 + (input.imageCount ?? 1) * 6
    ),
    createdAt: now,
    followUpDays:
      riskLevel === "critical"
        ? 0
        : riskLevel === "high"
          ? 2
          : riskLevel === "moderate"
            ? 7
            : 14,
    horizons: buildHorizonPredictions({
      riskLevel,
      painLevel: pain,
      symptoms,
      confidence,
    }),
    painLevel: pain,
    symptoms,
    medications: input.medications ?? [],
    source:
      input.source === "patient-app" ? "patient-app" : "physician-app",
  };

  db.cases.unshift(stored);
  await writeDb(db);
  return stored;
}

export async function buildAnalytics(): Promise<{
  timeline: AnalyticsDataPoint[];
  totals: {
    assessments: number;
    ulcers: number;
    highRisk: number;
    fromApp: number;
  };
}> {
  const cases = await listCases();
  const byDay = new Map<string, AnalyticsDataPoint>();

  for (const c of cases) {
    const d = new Date(c.createdAt);
    const key = d.toLocaleDateString("en-US", {
      month: "short",
      day: "numeric",
    });
    const row = byDay.get(key) ?? {
      date: key,
      assessments: 0,
      ulcersDetected: 0,
      highRiskCases: 0,
    };
    row.assessments += 1;
    if (c.prediction === "ulcer") row.ulcersDetected += 1;
    if (c.riskLevel === "high" || c.riskLevel === "critical") {
      row.highRiskCases += 1;
    }
    byDay.set(key, row);
  }

  const timeline = [...byDay.values()].slice(0, 14).reverse();
  return {
    timeline:
      timeline.length > 0
        ? timeline
        : [{ date: "—", assessments: 0, ulcersDetected: 0, highRiskCases: 0 }],
    totals: {
      assessments: cases.length,
      ulcers: cases.filter((c) => c.prediction === "ulcer").length,
      highRisk: cases.filter(
        (c) => c.riskLevel === "high" || c.riskLevel === "critical"
      ).length,
      fromApp: cases.filter(
        (c) => c.source === "physician-app" || c.source === "patient-app"
      ).length,
    },
  };
}

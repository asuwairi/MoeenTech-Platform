import type {
  HorizonForecast,
  HorizonPredictions,
  PredictionLabel,
  RiskLevel,
} from "./types";

const RISK_BASE: Record<RiskLevel, number> = {
  low: 12,
  moderate: 32,
  high: 58,
  critical: 82,
};

function clamp(n: number, min = 1, max = 99) {
  return Math.max(min, Math.min(max, Math.round(n)));
}

function toRisk(p: number): RiskLevel {
  if (p >= 75) return "critical";
  if (p >= 55) return "high";
  if (p >= 30) return "moderate";
  return "low";
}

function toLabel(p: number): PredictionLabel {
  return p >= 40 ? "ulcer" : "normal";
}

function forecast(probability: number): HorizonForecast {
  const p = clamp(probability);
  return {
    probability: p,
    riskLevel: toRisk(p),
    label: toLabel(p),
  };
}

/**
 * Build 24h / 48h / 7-day progression forecasts from current risk signals.
 * Probabilities rise over longer horizons (early detection window).
 */
export function buildHorizonPredictions(input: {
  riskLevel: RiskLevel;
  painLevel?: number;
  symptoms?: string[];
  confidence?: number;
}): HorizonPredictions {
  const pain = input.painLevel ?? 0;
  const symptoms = input.symptoms ?? [];
  const highSignals = symptoms.filter((s) =>
    ["fever", "open_wound", "redness", "swelling"].includes(s)
  ).length;

  const base = RISK_BASE[input.riskLevel];
  const adj = pain * 1.2 + highSignals * 4;
  const confBoost = ((input.confidence ?? 0.85) - 0.75) * 20;

  const h24 = forecast(base * 0.75 + adj * 0.35 + confBoost * 0.2);
  const h48 = forecast(base * 0.95 + adj * 0.55 + confBoost * 0.35);
  const d7 = forecast(base * 1.15 + adj * 0.85 + confBoost * 0.5 + 6);

  return { h24, h48, d7 };
}

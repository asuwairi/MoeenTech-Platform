"use client";

import type { HorizonPredictions, RiskLevel } from "@moeentech/shared";
import { usePreferences } from "@/lib/preferences";
import type { MessageKey } from "@/lib/i18n/messages";

const RISK_STYLE: Record<RiskLevel, string> = {
  low: "bg-mint-100 text-emerald-700 dark:bg-mint-200/15 dark:text-mint-200",
  moderate:
    "bg-amber-50 text-amber-700 dark:bg-amber-500/15 dark:text-amber-300",
  high: "bg-orange-50 text-orange-700 dark:bg-orange-500/15 dark:text-orange-300",
  critical: "bg-red-50 text-red-700 dark:bg-red-500/15 dark:text-red-300",
};

const RISK_LABEL: Record<RiskLevel, MessageKey> = {
  low: "riskLow",
  moderate: "riskModerate",
  high: "riskHigh",
  critical: "riskCritical",
};

export function HorizonForecasts({
  horizons,
  compact = false,
}: {
  horizons?: HorizonPredictions;
  compact?: boolean;
}) {
  const { t } = usePreferences();
  if (!horizons) return <span className="text-slate-400">—</span>;

  const items = [
    { key: "h24", label: t("pred24h"), short: "1d", f: horizons.h24 },
    { key: "h48", label: t("pred48h"), short: "2d", f: horizons.h48 },
    { key: "d7", label: t("pred7d"), short: "7d", f: horizons.d7 },
  ] as const;

  if (compact) {
    return (
      <div className="flex flex-wrap gap-1">
        {items.map((item) => (
          <span
            key={item.key}
            className={`rounded-md px-1.5 py-0.5 text-[10px] font-semibold ${RISK_STYLE[item.f.riskLevel]}`}
            title={`${item.label}: ${item.f.probability}%`}
          >
            {item.short} {item.f.probability}%
          </span>
        ))}
      </div>
    );
  }

  return (
    <div className="grid grid-cols-3 gap-2">
      {items.map((item) => (
        <div
          key={item.key}
          className="rounded-xl border border-brandgray-200 bg-white px-2.5 py-2 text-center dark:border-white/10 dark:bg-black/40"
        >
          <p className="text-[10px] font-medium uppercase tracking-wide text-slate-400">
            {item.label}
          </p>
          <p className="mt-1 text-lg font-bold heading">{item.f.probability}%</p>
          <p
            className={`mt-1 inline-block rounded-full px-2 py-0.5 text-[10px] font-semibold ${RISK_STYLE[item.f.riskLevel]}`}
          >
            {t(RISK_LABEL[item.f.riskLevel])}
          </p>
          <div className="mt-2 h-1.5 overflow-hidden rounded-full track">
            <div
              className="h-full rounded-full bg-brand-500"
              style={{ width: `${item.f.probability}%` }}
            />
          </div>
        </div>
      ))}
    </div>
  );
}

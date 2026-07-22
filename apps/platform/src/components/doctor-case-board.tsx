"use client";

import { useMemo, useState } from "react";
import { RISK_CONFIG, type RiskLevel } from "@moeentech/shared";
import type { StoredCase } from "@/lib/case-types";
import { HorizonForecasts } from "@/components/horizon-forecasts";
import { usePreferences } from "@/lib/preferences";

type Filter = "all" | "urgent" | "followup" | RiskLevel;

function isUrgent(risk: RiskLevel) {
  return risk === "critical" || risk === "high";
}

function relativeTime(iso: string, locale: string) {
  const diff = Date.now() - new Date(iso).getTime();
  const mins = Math.max(0, Math.floor(diff / 60000));
  if (mins < 60) {
    return locale === "ar" ? `منذ ${mins} دقيقة` : `${mins}m ago`;
  }
  const hours = Math.floor(mins / 60);
  if (hours < 48) {
    return locale === "ar" ? `منذ ${hours} ساعة` : `${hours}h ago`;
  }
  const days = Math.floor(hours / 24);
  return locale === "ar" ? `منذ ${days} يوم` : `${days}d ago`;
}

export function DoctorCaseBoard({
  cases,
  loading,
}: {
  cases: StoredCase[];
  loading?: boolean;
}) {
  const { t, locale, isArabic } = usePreferences();
  const [filter, setFilter] = useState<Filter>("all");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const counts = useMemo(() => {
    const next = {
      all: cases.length,
      urgent: 0,
      followup: 0,
      critical: 0,
      high: 0,
      moderate: 0,
      low: 0,
    };
    for (const c of cases) {
      next[c.riskLevel] += 1;
      if (isUrgent(c.riskLevel)) next.urgent += 1;
      else next.followup += 1;
    }
    return next;
  }, [cases]);

  const filtered = useMemo(() => {
    if (filter === "urgent") return cases.filter((c) => isUrgent(c.riskLevel));
    if (filter === "followup")
      return cases.filter((c) => !isUrgent(c.riskLevel));
    if (filter === "critical" || filter === "high" || filter === "moderate" || filter === "low") {
      return cases.filter((c) => c.riskLevel === filter);
    }
    return cases;
  }, [cases, filter]);

  const selected = cases.find((c) => c.id === selectedId) ?? null;

  if (selected) {
    const urgent = isUrgent(selected.riskLevel);
    return (
      <div className="flex h-full min-h-[520px] flex-col">
        <button
          type="button"
          onClick={() => setSelectedId(null)}
          className="mb-4 flex items-center gap-1 text-sm font-semibold text-brand-500 hover:underline"
        >
          {isArabic ? "→" : "←"} {t("backToCases")}
        </button>

        <div className="mb-4 rounded-xl border border-brandgray-200 bg-white p-4 dark:border-white/10 dark:bg-black/40">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h3 className="text-2xl font-bold heading">
                {selected.patientName}
              </h3>
              <div className="mt-1 flex flex-wrap gap-3 text-sm text-slate-500">
                <span>{selected.patientMrn}</span>
                <span>{selected.department}</span>
                <span>{selected.physician}</span>
              </div>
            </div>
            <span
              className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-sm font-bold ${
                urgent
                  ? "bg-red-100 text-red-700 dark:bg-red-500/15 dark:text-red-300"
                  : "bg-amber-100 text-amber-700 dark:bg-amber-500/15 dark:text-amber-300"
              }`}
            >
              {urgent ? t("filterUrgent") : t("filterFollowup")}
            </span>
          </div>
        </div>

        <div className="grid grid-cols-1 gap-4 lg:grid-cols-5">
          <div className="space-y-4 lg:col-span-3">
            <div className="rounded-xl border border-brandgray-200 bg-white p-4 dark:border-white/10 dark:bg-black/40">
              <h4 className="mb-3 font-semibold heading">{t("aiReport")}</h4>
              <div
                className={`rounded-lg border p-3 text-sm ${
                  urgent
                    ? "border-red-200 bg-red-50 text-red-800 dark:border-red-500/30 dark:bg-red-500/10 dark:text-red-200"
                    : "border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-500/30 dark:bg-amber-500/10 dark:text-amber-200"
                }`}
              >
                <p className="mb-2 flex justify-between gap-2">
                  <span className="font-semibold">{t("risk")}</span>
                  <span className="font-bold">
                    {RISK_CONFIG[selected.riskLevel].label} (
                    {Math.round(selected.confidence * 100)}%)
                  </span>
                </p>
                <p>
                  <span className="font-semibold">{t("prediction")}: </span>
                  {selected.prediction}
                </p>
              </div>
            </div>
            <div className="rounded-xl border border-brandgray-200 bg-white p-4 dark:border-white/10 dark:bg-black/40">
              <h4 className="mb-3 font-semibold heading">
                {t("horizonForecasts")}
              </h4>
              <HorizonForecasts horizons={selected.horizons} />
            </div>
          </div>
          <div className="space-y-4 lg:col-span-2">
            <div className="rounded-xl border border-brandgray-200 bg-white p-4 dark:border-white/10 dark:bg-black/40">
              <h4 className="mb-2 font-semibold heading">{t("symptoms")}</h4>
              <ul className="space-y-2 text-sm text-slate-600 dark:text-slate-300">
                {(selected.symptoms?.length
                  ? selected.symptoms
                  : [t("noSymptoms")]
                ).map((s) => (
                  <li key={s} className="flex items-center gap-2">
                    <span className="h-1.5 w-1.5 rounded-full bg-brand-500" />
                    {s}
                  </li>
                ))}
              </ul>
              {selected.painLevel != null && (
                <p className="mt-3 text-sm font-medium text-brand-600">
                  {t("painLevel")}: {selected.painLevel}/10
                </p>
              )}
            </div>
            <div className="rounded-xl border border-brandgray-200 bg-white p-4 dark:border-white/10 dark:bg-black/40">
              <h4 className="mb-2 font-semibold heading">{t("quality")}</h4>
              <p className="text-2xl font-bold heading">
                {selected.imageQualityScore}%
              </p>
              <p className="text-xs text-slate-400">{t("imageQuality")}</p>
            </div>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="flex h-full min-h-[520px] flex-col">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-3 border-b border-brandgray-200 pb-3 dark:border-white/10">
        <h3 className="text-lg font-bold heading">{t("incomingCases")}</h3>
        <div className="flex flex-wrap gap-2 text-xs font-bold">
          {(
            [
              ["all", t("filterAll"), counts.all],
              ["urgent", t("filterUrgent"), counts.urgent],
              ["critical", t("filterEmergency"), counts.critical],
              ["high", t("filterHigh"), counts.high],
              ["moderate", t("filterModerate"), counts.moderate],
              ["low", t("filterLow"), counts.low],
              ["followup", t("filterFollowup"), counts.followup],
            ] as const
          ).map(([key, label, count]) => (
            <button
              key={key}
              type="button"
              onClick={() => setFilter(key)}
              className={`rounded-full px-3 py-1 transition ${
                filter === key
                  ? "bg-brand-500 text-white shadow-sm"
                  : "border border-brandgray-200 bg-white text-slate-600 dark:border-white/10 dark:bg-black/40 dark:text-slate-300"
              }`}
            >
              {label} ({count})
            </button>
          ))}
        </div>
      </div>

      <div className="custom-scrollbar flex-grow space-y-3 overflow-y-auto pe-1">
        {loading && cases.length === 0 ? (
          <p className="py-16 text-center text-slate-400">{t("loadingCases")}</p>
        ) : filtered.length === 0 ? (
          <p className="py-16 text-center text-slate-400">{t("noMatchingCases")}</p>
        ) : (
          filtered.map((c) => {
            const urgent = isUrgent(c.riskLevel);
            return (
              <button
                key={c.id}
                type="button"
                onClick={() => setSelectedId(c.id)}
                className={`flex w-full items-center gap-4 rounded-xl border bg-white p-4 text-start transition hover:scale-[1.01] hover:shadow-lg dark:bg-black/40 ${
                  urgent
                    ? "border-s-4 border-s-red-500 border-brandgray-200 dark:border-white/10"
                    : "border-s-4 border-s-amber-500 border-brandgray-200 dark:border-white/10"
                }`}
              >
                <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-full bg-brand-50 text-sm font-bold text-brand-600 dark:bg-brand-500/20 dark:text-brand-300">
                  {c.patientName.slice(0, 1)}
                </div>
                <div className="min-w-0 flex-grow">
                  <div className="flex items-start justify-between gap-2">
                    <p
                      className={`truncate font-bold ${
                        urgent ? "text-red-800 dark:text-red-300" : "text-amber-800 dark:text-amber-300"
                      }`}
                    >
                      {c.patientName}
                    </p>
                    <span className="shrink-0 text-xs font-medium text-slate-400">
                      {relativeTime(c.createdAt, locale)}
                    </span>
                  </div>
                  <p className="mt-0.5 truncate text-sm text-slate-600 dark:text-slate-400">
                    AI: {RISK_CONFIG[c.riskLevel].label} · {c.prediction} ·{" "}
                    {c.department}
                  </p>
                </div>
              </button>
            );
          })
        )}
      </div>
    </div>
  );
}

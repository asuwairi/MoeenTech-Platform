"use client";

import { useMemo, useState } from "react";
import { RISK_CONFIG, type RiskLevel } from "@moeentech/shared";
import { HorizonForecasts } from "@/components/horizon-forecasts";
import { PlatformShell } from "@/components/sidebar";
import { usePreferences } from "@/lib/preferences";
import { useLiveCases } from "@/lib/use-live-data";
import type { MessageKey } from "@/lib/i18n/messages";

type SeverityFilter = "all" | RiskLevel;

const SEVERITY_FILTERS: {
  id: SeverityFilter;
  label: MessageKey;
  activeClass: string;
}[] = [
  {
    id: "all",
    label: "filterAll",
    activeClass: "bg-brand-500 text-white",
  },
  {
    id: "critical",
    label: "filterEmergency",
    activeClass: "bg-red-600 text-white",
  },
  {
    id: "high",
    label: "filterHigh",
    activeClass: "bg-orange-500 text-white",
  },
  {
    id: "moderate",
    label: "filterModerate",
    activeClass: "bg-amber-500 text-white",
  },
  {
    id: "low",
    label: "filterLow",
    activeClass: "bg-emerald-600 text-white",
  },
];

const RISK_BADGE: Record<RiskLevel, string> = {
  critical: "bg-red-100 text-red-700 dark:bg-red-500/20 dark:text-red-300",
  high: "bg-orange-100 text-orange-700 dark:bg-orange-500/20 dark:text-orange-300",
  moderate:
    "bg-amber-100 text-amber-700 dark:bg-amber-500/20 dark:text-amber-300",
  low: "bg-emerald-100 text-emerald-700 dark:bg-emerald-500/20 dark:text-emerald-300",
};

export default function PlatformCasesPage() {
  const { t, locale, isArabic } = usePreferences();
  const { cases, loading, error, refresh } = useLiveCases(3000);
  const [severity, setSeverity] = useState<SeverityFilter>("all");

  const counts = useMemo(() => {
    const base = {
      all: cases.length,
      critical: 0,
      high: 0,
      moderate: 0,
      low: 0,
    };
    for (const c of cases) {
      base[c.riskLevel] += 1;
    }
    return base;
  }, [cases]);

  const filtered = useMemo(() => {
    if (severity === "all") return cases;
    return cases.filter((c) => c.riskLevel === severity);
  }, [cases, severity]);

  function exportCsv() {
    const headers = [
      "Case ID",
      "Patient",
      "MRN",
      "Physician",
      "Department",
      "Risk",
      "Status",
      "Source",
      "Date",
      "Pain",
      "Symptoms",
      "Medications",
      "Confidence",
      "24h risk %",
      "48h risk %",
      "7d risk %",
    ];
    const rows = filtered.map((c) => [
      c.id,
      c.patientName,
      c.patientMrn,
      c.physician,
      c.department,
      c.riskLevel,
      c.status,
      c.source ?? "seed",
      c.createdAt,
      c.painLevel ?? "",
      (c.symptoms ?? []).join("; "),
      (c.medications ?? []).join("; "),
      c.confidence,
      c.horizons?.h24.probability ?? "",
      c.horizons?.h48.probability ?? "",
      c.horizons?.d7.probability ?? "",
    ]);
    const csv = [headers, ...rows]
      .map((row) =>
        row
          .map((cell) => {
            const value = String(cell ?? "");
            if (/[",\n]/.test(value)) return `"${value.replace(/"/g, '""')}"`;
            return value;
          })
          .join(",")
      )
      .join("\n");
    const blob = new Blob(["\uFEFF" + csv], {
      type: "text/csv;charset=utf-8;",
    });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    const stamp = new Date().toISOString().slice(0, 10);
    a.href = url;
    a.download = `moeentech-cases-${stamp}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <PlatformShell>
      <div className="px-8 py-8">
        <header className="mb-6 flex flex-wrap items-end justify-between gap-3">
          <div>
            <p className="eyebrow">{t("casesEyebrow")}</p>
            <h1 className="text-2xl font-bold heading">{t("casesTitle")}</h1>
            <p className="mt-1 muted">{t("casesDesc")}</p>
          </div>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={refresh}
              className="btn-outline text-xs"
            >
              {t("refresh")}
            </button>
            <button
              type="button"
              onClick={exportCsv}
              disabled={filtered.length === 0}
              className="rounded-full bg-brand-500 px-4 py-2 text-xs font-semibold text-white disabled:opacity-50"
            >
              {t("exportCsv")}
            </button>
          </div>
        </header>

        <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="mb-2 text-xs font-medium text-slate-400">
              {t("filterBySeverity")}
            </p>
            <div className="flex flex-wrap gap-2">
              {SEVERITY_FILTERS.map((opt) => {
                const count = counts[opt.id];
                const active = severity === opt.id;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    onClick={() => setSeverity(opt.id)}
                    className={`rounded-full px-3 py-1.5 text-xs font-semibold transition ${
                      active
                        ? opt.activeClass
                        : "border border-brandgray-200 bg-white text-slate-600 hover:border-brand-300 dark:border-white/10 dark:bg-[#161616] dark:text-slate-300"
                    }`}
                  >
                    {t(opt.label)}
                    <span className="ms-1 opacity-80">({count})</span>
                  </button>
                );
              })}
            </div>
          </div>
          <p className="text-xs text-slate-400">
            {t("showingCases", {
              n: filtered.length,
              total: cases.length,
            })}
          </p>
        </div>

        {error && (
          <p className="mb-4 text-sm text-red-600 dark:text-red-400">{error}</p>
        )}

        <div className="card overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[900px] text-sm">
              <thead className="border-b divider surface-soft">
                <tr>
                  <th className="px-4 py-3 text-start subtle">{t("caseId")}</th>
                  <th className="px-4 py-3 text-start subtle">{t("patient")}</th>
                  <th className="px-4 py-3 text-start subtle">{t("physician")}</th>
                  <th className="px-4 py-3 text-start subtle">
                    {t("department")}
                  </th>
                  <th className="px-4 py-3 text-start subtle">{t("risk")}</th>
                  <th className="px-4 py-3 text-start subtle min-w-[200px]">
                    {t("horizonForecasts")}
                  </th>
                  <th className="px-4 py-3 text-start subtle">{t("status")}</th>
                  <th className="px-4 py-3 text-start subtle">{t("source")}</th>
                  <th className="px-4 py-3 text-start subtle">{t("date")}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                {loading && cases.length === 0 ? (
                  <tr>
                    <td
                      colSpan={9}
                      className="px-4 py-8 text-center text-slate-400"
                    >
                      {t("loadingCases")}
                    </td>
                  </tr>
                ) : filtered.length === 0 ? (
                  <tr>
                    <td
                      colSpan={9}
                      className="px-4 py-8 text-center text-slate-400"
                    >
                      {t("noMatchingCases")}
                    </td>
                  </tr>
                ) : (
                  filtered.map((c) => {
                    const risk = RISK_CONFIG[c.riskLevel];
                    return (
                      <tr
                        key={c.id}
                        className="hover:bg-brand-50/40 dark:hover:bg-slate-800/40"
                      >
                        <td className="px-4 py-3 font-mono text-xs text-brand-500">
                          {c.id}
                        </td>
                        <td className="px-4 py-3">
                          <p className="text-slate-800 dark:text-slate-200">
                            {c.patientName}
                          </p>
                          <p className="text-xs text-slate-500">{c.patientMrn}</p>
                        </td>
                        <td className="px-4 py-3 text-slate-600 dark:text-slate-400">
                          {c.physician}
                        </td>
                        <td className="px-4 py-3 text-slate-600 dark:text-slate-400">
                          {c.department}
                        </td>
                        <td className="px-4 py-3">
                          <span
                            className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${RISK_BADGE[c.riskLevel]}`}
                          >
                            {isArabic ? risk.labelAr : risk.label}
                          </span>
                        </td>
                        <td className="px-4 py-3">
                          <HorizonForecasts horizons={c.horizons} compact />
                        </td>
                        <td className="px-4 py-3 capitalize text-slate-600 dark:text-slate-400">
                          {c.status.replace("_", " ")}
                        </td>
                        <td className="px-4 py-3">
                          <span
                            className={`rounded-full px-2 py-0.5 text-[10px] font-medium ${
                              c.source === "patient-app"
                                ? "bg-ribbon/20 text-sky-800 dark:text-sky-200"
                                : c.source === "physician-app"
                                  ? "bg-mint-100 text-emerald-700 dark:bg-mint-200/15 dark:text-mint-200"
                                  : "bg-slate-100 text-slate-500 dark:bg-slate-800"
                            }`}
                          >
                            {c.source === "patient-app"
                              ? t("fromPatientApp")
                              : c.source === "physician-app"
                                ? t("fromPhysicianApp")
                                : t("fromSeed")}
                          </span>
                        </td>
                        <td className="px-4 py-3 text-slate-500">
                          {new Date(c.createdAt).toLocaleString(
                            locale === "ar" ? "ar-SA" : "en-US",
                            {
                              month: "short",
                              day: "numeric",
                              hour: "2-digit",
                              minute: "2-digit",
                            }
                          )}
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </PlatformShell>
  );
}

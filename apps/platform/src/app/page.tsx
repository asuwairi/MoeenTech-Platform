"use client";

import { useMemo, useState } from "react";
import {
  AreaTrendChart,
  DotMeter,
  GroupedBars,
  RadarChart,
  SoftGauge,
  VerticalBars,
} from "@/components/charts";
import { SaudiRegionsMap } from "@/components/saudi-regions-map";
import { PlatformShell } from "@/components/sidebar";
import {
  getDecisionDashboard,
  type DashboardRange,
} from "@/lib/decision-dashboard-data";
import { usePreferences } from "@/lib/preferences";
import { useLiveAnalytics } from "@/lib/use-live-data";
import type { MessageKey } from "@/lib/i18n/messages";

const RANGE_OPTIONS: { id: DashboardRange; label: MessageKey }[] = [
  { id: "7d", label: "last7d" },
  { id: "30d", label: "last30d" },
  { id: "90d", label: "last90d" },
];

export default function PlatformOverview() {
  const { t, locale } = usePreferences();
  const [range, setRange] = useState<DashboardRange>("30d");
  const data = useMemo(() => getDecisionDashboard(range), [range]);
  const { totals } = useLiveAnalytics(4000);

  const fmt = (n: number, decimals = 0) =>
    n.toLocaleString(locale === "ar" ? "ar-SA" : "en-US", {
      maximumFractionDigits: decimals,
      minimumFractionDigits: decimals,
    });

  const totalExams = data.kpis.find((k) => k.id === "totalCheckups");
  const critical = data.kpis.find((k) => k.id === "criticalCases");
  const compliance = data.kpis.find((k) => k.id === "complianceIndex");
  const worsening = data.kpis.find((k) => k.id === "highRiskForecast");
  const response = data.kpis.find((k) => k.id === "avgResponseTime");

  const detectionRate =
    totals.assessments > 0
      ? (totals.ulcers / totals.assessments) * 100
      : 0;
  const escalationRate =
    totals.assessments > 0
      ? (totals.highRisk / totals.assessments) * 100
      : 0;

  const ageTotal = data.ageGroups.reduce((s, g) => s + g.count, 0) || 1;
  const ageOrder = ["ageUnder40", "age40to55", "age56to70", "ageOver70"];
  const ageDots = [...data.ageGroups]
    .sort((a, b) => ageOrder.indexOf(a.key) - ageOrder.indexOf(b.key))
    .map((g, i) => ({
      label: t(g.key as MessageKey),
      value: (g.count / ageTotal) * 100,
      color: ["#6BCFF0", "#A1E1C3", "#964CFF", "#3D248F"][i],
    }));

  const symptomTotal = data.symptoms.reduce((s, g) => s + g.count, 0) || 1;

  const riskAxes = data.riskFactors.map((r) => ({
    label: t(r.key as MessageKey),
    value: r.count,
  }));

  const forecastPoints = data.forecast
    .filter((_, i) => i % 3 === 0 || i === data.forecast.length - 1)
    .map((p) => ({
      label: p.label,
      a: p.lastMonth,
      b: p.nextMonth,
    }));

  const topRegions = [...data.regions]
    .sort((a, b) => b.totalPatients - a.totalPatients)
    .slice(0, 7);

  return (
    <PlatformShell>
      <div className="px-5 py-5 lg:px-7">
        <header className="mb-5 flex flex-wrap items-end justify-between gap-4">
          <div>
            <h1 className="text-2xl font-bold tracking-tight heading sm:text-3xl">
              {t("decisionDashboard")}
            </h1>
            <p className="mt-1 text-sm muted">{t("welcomeBack")}</p>
          </div>
          <div className="flex flex-wrap gap-1 rounded-2xl bg-white/80 p-1 shadow-[0_8px_30px_rgba(61,36,143,0.06)] dark:bg-white/5">
            {RANGE_OPTIONS.map((opt) => {
              const active = range === opt.id;
              return (
                <button
                  key={opt.id}
                  type="button"
                  onClick={() => setRange(opt.id)}
                  className={`rounded-xl px-3 py-1.5 text-sm font-medium transition ${
                    active
                      ? "bg-gradient-to-r from-brand-500 to-[#6B2FD6] text-white shadow-md shadow-brand-500/25"
                      : "text-slate-500 hover:text-brand-700 dark:hover:text-slate-200"
                  }`}
                >
                  {t(opt.label)}
                </button>
              );
            })}
          </div>
        </header>

        {/* Row 1 — hero KPIs stacked + soft gauges */}
        <div className="mb-4 grid grid-cols-1 gap-4 xl:grid-cols-12">
          <div className="flex flex-col gap-4 xl:col-span-2">
            <DashCard>
              <HeroStat
                label={t("totalCheckups")}
                value={fmt(totalExams?.value ?? 0)}
                sub={
                  totalExams?.delta.change != null
                    ? t("vsPreviousPeriod", {
                        n: fmt(totalExams.delta.change, 1),
                      })
                    : t("noChange")
                }
                up={totalExams?.delta.direction === "up"}
                compact
              />
            </DashCard>
            <DashCard>
              <HeroStat
                label={t("criticalCases")}
                value={fmt(critical?.value ?? 0)}
                sub={
                  critical?.delta.change != null
                    ? t("vsPreviousPeriod", {
                        n: fmt(critical.delta.change, 1),
                      })
                    : t("noChange")
                }
                up={critical?.delta.direction === "up"}
                compact
              />
            </DashCard>
          </div>
          <DashCard className="flex items-center justify-center xl:col-span-2">
            <SoftGauge
              value={compliance?.value ?? 0}
              label={t("complianceIndex")}
              color="#964CFF"
            />
          </DashCard>
          <DashCard className="flex items-center justify-center xl:col-span-2">
            <SoftGauge
              value={detectionRate}
              label={t("ulcerDetectionRate")}
              color="#6BCFF0"
            />
          </DashCard>
          <DashCard className="flex items-center justify-center xl:col-span-2">
            <SoftGauge
              value={escalationRate}
              label={t("highRiskEscalation")}
              color="#A1E1C3"
            />
          </DashCard>
          <DashCard className="xl:col-span-4">
            <p className="mb-3 text-sm font-semibold heading">
              {t("ageDistribution")}
            </p>
            <DotMeter rows={ageDots} dots={16} />
          </DashCard>
        </div>

        {/* Row 2 — area forecast + radar risk factors + mini KPIs */}
        <div className="mb-4 grid grid-cols-1 gap-4 xl:grid-cols-12">
          <DashCard className="xl:col-span-6">
            <p className="mb-1 text-sm font-semibold heading">
              {t("criticalForecast30d")}
            </p>
            <AreaTrendChart
              aLabel={t("lastMonth")}
              bLabel={t("nextMonth")}
              points={forecastPoints}
            />
          </DashCard>
          <DashCard className="xl:col-span-3">
            <p className="mb-1 text-sm font-semibold heading">
              {t("riskFactorsRiyadh")}
            </p>
            <RadarChart
              axes={riskAxes}
              max={100}
              stroke="#964CFF"
              fill="rgba(150, 76, 255, 0.32)"
              formatValue={(n) => fmt(n)}
            />
          </DashCard>
          <DashCard className="xl:col-span-3">
            <p className="mb-1 text-sm font-semibold heading">
              {t("analyticsTitle")}
            </p>
            <p className="mb-2 text-[11px] text-slate-400">
              {worsening?.delta.change != null
                ? `${t("highRiskForecast")} · ${t("vsPreviousPeriod", {
                    n: fmt(worsening.delta.change, 1),
                  })}`
                : t("noChange")}
            </p>
            <VerticalBars
              rows={[
                {
                  label: t("highRiskForecast"),
                  value: worsening?.value ?? 0,
                  display: fmt(worsening?.value ?? 0),
                  color: "#964CFF",
                },
                {
                  label: t("avgResponseTime"),
                  // scale hours so the bar is readable next to case counts
                  value: Math.max((response?.value ?? 0) * 20, 8),
                  display: t("hoursUnit", {
                    n: fmt(response?.value ?? 0, 1),
                  }),
                  color: "#6BCFF0",
                },
                {
                  label: t("regionsCovered"),
                  value: 13 * 8,
                  display: fmt(13),
                  color: "#A1E1C3",
                },
              ]}
            />
          </DashCard>
        </div>

        {/* Row 3 — grouped region bars + symptom dots */}
        <div className="mb-4 grid grid-cols-1 gap-4 xl:grid-cols-12">
          <DashCard className="xl:col-span-7">
            <p className="mb-3 text-sm font-semibold heading">
              {t("regionalPerformance")}
            </p>
            <GroupedBars
              groups={topRegions.map((r) => t(r.regionKey as MessageKey))}
              series={[
                {
                  key: "patients",
                  label: t("totalPatients"),
                  color: "#6BCFF0",
                  values: topRegions.map((r) => r.totalPatients),
                },
                {
                  key: "urgent",
                  label: t("urgentCasesCol"),
                  color: "#964CFF",
                  values: topRegions.map((r) => r.urgentCases),
                },
              ]}
              formatValue={(n) => fmt(n)}
            />
          </DashCard>
          <DashCard className="xl:col-span-5">
            <p className="mb-3 text-sm font-semibold heading">
              {t("commonSymptoms")}
            </p>
            <DotMeter
              rows={data.symptoms.slice(0, 5).map((s, i) => ({
                label: t(s.key as MessageKey),
                value: (s.count / symptomTotal) * 100,
                color: ["#964CFF", "#6BCFF0", "#A1E1C3", "#3D248F", "#B88AFF"][
                  i
                ],
              }))}
              dots={18}
            />
          </DashCard>
        </div>

        {/* Row 4 — Kingdom map */}
        <DashCard>
          <p className="mb-4 text-sm font-semibold heading">
            {t("regionalPerformance")}
          </p>
          <SaudiRegionsMap
            regions={data.regions}
            t={t}
            fmt={fmt}
            locale={locale}
          />
        </DashCard>
      </div>
    </PlatformShell>
  );
}

function DashCard({
  children,
  className = "",
}: {
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <div
      className={`rounded-[1.35rem] border border-white/60 bg-white/90 p-5 shadow-[0_10px_40px_rgba(61,36,143,0.07)] backdrop-blur dark:border-white/10 dark:bg-[#161616]/90 ${className}`}
    >
      {children}
    </div>
  );
}

function HeroStat({
  label,
  value,
  sub,
  up,
  flat,
  compact,
}: {
  label: string;
  value: string;
  sub: string;
  up: boolean;
  flat?: boolean;
  compact?: boolean;
}) {
  return (
    <div className={compact ? "" : "flex h-full flex-col justify-center"}>
      <p className="text-xs font-medium text-slate-500">{label}</p>
      <p
        className={`mt-1 font-bold tracking-tight heading ${
          compact ? "text-2xl" : "text-3xl sm:text-4xl"
        }`}
      >
        {value}
      </p>
      <p
        className={`mt-1 text-[11px] font-medium ${
          flat
            ? "text-slate-400"
            : up
              ? "text-emerald-600 dark:text-emerald-400"
              : "text-amber-600 dark:text-amber-400"
        }`}
      >
        {sub}
      </p>
    </div>
  );
}


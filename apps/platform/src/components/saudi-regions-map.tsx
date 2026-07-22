"use client";

import {
  SAUDI_MAP_VIEWBOX,
  SAUDI_REGION_PATHS,
} from "@/lib/saudi-region-paths";
import type { RegionRow } from "@/lib/decision-dashboard-data";
import type { MessageKey } from "@/lib/i18n/messages";

type Props = {
  regions: RegionRow[];
  t: (key: MessageKey, vars?: Record<string, string | number>) => string;
  fmt: (n: number, decimals?: number) => string;
  locale: string;
  metric?: "criticalRate" | "urgentCases" | "totalPatients";
};

/** Brand purple choropleth scale (light → deep) */
const BRAND_SCALE = [
  "#EDE4FF",
  "#D4B8FF",
  "#B88AFF",
  "#964CFF",
  "#6B2FD6",
  "#3D248F",
];

/** English short names for bilingual map labels */
const REGION_EN: Record<string, string> = {
  regionRiyadh: "Riyadh",
  regionMakkah: "Makkah",
  regionMadinah: "Madinah",
  regionEastern: "Eastern",
  regionAsir: "Asir",
  regionTabuk: "Tabuk",
  regionHail: "Hail",
  regionNorthernBorders: "Northern Borders",
  regionJazan: "Jazan",
  regionNajran: "Najran",
  regionAlBahah: "Al-Bahah",
  regionAlJawf: "Al-Jawf",
  regionQassim: "Qassim",
};

function colorForValue(value: number, min: number, max: number) {
  if (max <= min) return BRAND_SCALE[2];
  const t = Math.min(1, Math.max(0, (value - min) / (max - min)));
  const idx = Math.min(
    BRAND_SCALE.length - 1,
    Math.floor(t * (BRAND_SCALE.length - 1))
  );
  return BRAND_SCALE[idx];
}

function metricValue(
  row: RegionRow,
  metric: NonNullable<Props["metric"]>
): number {
  if (metric === "urgentCases") return row.urgentCases;
  if (metric === "totalPatients") return row.totalPatients;
  return row.criticalRate;
}

export function SaudiRegionsMap({
  regions,
  t,
  fmt,
  locale,
  metric = "criticalRate",
}: Props) {
  const byKey = Object.fromEntries(regions.map((r) => [r.regionKey, r]));
  const values = regions.map((r) => metricValue(r, metric));
  const min = Math.min(...values);
  const max = Math.max(...values);

  const totalPatients = regions.reduce((s, r) => s + r.totalPatients, 0);
  const totalUrgent = regions.reduce((s, r) => s + r.urgentCases, 0);
  const hottest = [...regions].sort(
    (a, b) => b.criticalRate - a.criticalRate
  )[0];
  const fastest = [...regions].sort(
    (a, b) => a.avgResponseHours - b.avgResponseHours
  )[0];

  const maxPatients = Math.max(...regions.map((r) => r.totalPatients), 1);
  const maxUrgent = Math.max(...regions.map((r) => r.urgentCases), 1);

  const legendLabels =
    metric === "criticalRate"
      ? [fmt(min, 1) + "%", fmt((min + max) / 2, 1) + "%", fmt(max, 1) + "%"]
      : [fmt(min), fmt(Math.round((min + max) / 2)), fmt(max)];

  const isArabic = locale === "ar";

  return (
    <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
      <aside className="space-y-4 xl:col-span-3">
        <div className="rounded-2xl bg-brand-500/10 p-4 dark:bg-brand-500/15">
          <p className="text-xs font-medium text-brand-600 dark:text-brand-300">
            {t("totalPatients")}
          </p>
          <p className="mt-1 text-3xl font-bold heading">{fmt(totalPatients)}</p>
          <p className="mt-1 text-[11px] text-slate-500">
            {t("regionsCovered")}: {fmt(13)}
          </p>
        </div>
        <div className="rounded-2xl surface-soft p-4">
          <p className="text-xs font-medium text-slate-500">
            {t("urgentCasesCol")}
          </p>
          <p className="mt-1 text-3xl font-bold text-brand-500">
            {fmt(totalUrgent)}
          </p>
        </div>
        <div className="rounded-2xl border border-brandgray-100 p-4 dark:border-white/10">
          <p className="text-xs text-slate-500">{t("criticalRateCol")}</p>
          <p className="mt-1 text-lg font-bold heading">
            {t(hottest.regionKey as MessageKey)}
          </p>
          <p className="text-sm font-semibold text-brand-500">
            {fmt(hottest.criticalRate, 1)}%
          </p>
        </div>
        <div className="rounded-2xl border border-brandgray-100 p-4 dark:border-white/10">
          <p className="text-xs text-slate-500">{t("avgResponseCol")}</p>
          <p className="mt-1 text-lg font-bold heading">
            {t(fastest.regionKey as MessageKey)}
          </p>
          <p className="text-sm font-semibold text-emerald-600 dark:text-emerald-400">
            {t("hoursUnit", { n: fmt(fastest.avgResponseHours, 1) })}
          </p>
        </div>
      </aside>

      <div className="xl:col-span-9">
        <div className="mb-3 flex flex-wrap items-center justify-between gap-3">
          <p className="text-xs font-medium text-slate-500">
            {t("criticalRateCol")}
          </p>
          <div className="flex items-center gap-2">
            <span className="text-[10px] text-slate-400">{legendLabels[0]}</span>
            <div className="flex h-2.5 w-40 overflow-hidden rounded-full">
              {BRAND_SCALE.map((c) => (
                <span
                  key={c}
                  className="h-full flex-1"
                  style={{ background: c }}
                />
              ))}
            </div>
            <span className="text-[10px] text-slate-400">{legendLabels[2]}</span>
          </div>
        </div>

        <div className="rounded-2xl bg-slate-50 p-2 dark:bg-white/[0.03] sm:p-4">
          <svg
            viewBox={SAUDI_MAP_VIEWBOX}
            className="mx-auto h-auto w-full max-w-3xl"
            role="img"
            aria-label={t("regionalPerformance")}
          >
            {/* soft land shadow */}
            <rect
              x="0"
              y="0"
              width="720"
              height="640"
              fill="transparent"
            />

            {Object.entries(SAUDI_REGION_PATHS).map(([key, geo]) => {
              const row = byKey[key];
              if (!row) return null;
              const value = metricValue(row, metric);
              const fill = colorForValue(value, min, max);
              const ar = t(key as MessageKey);
              const en = REGION_EN[key] ?? key;
              const rateLabel = `${fmt(row.criticalRate, 1)}%`;
              const isDark = value >= (min + max) * 0.55;
              const primary = isArabic ? ar : en;
              const secondary = isArabic ? en : ar;

              return (
                <g key={key} className="cursor-default">
                  <path
                    d={geo.d}
                    fill={fill}
                    stroke="#ffffff"
                    strokeWidth="1.8"
                    className="transition hover:brightness-105 dark:stroke-black/30"
                  >
                    <title>
                      {ar} / {en} — {rateLabel} · {fmt(row.totalPatients)}{" "}
                      {t("totalPatients")} · {fmt(row.urgentCases)}{" "}
                      {t("urgentCasesCol")} ·{" "}
                      {t("hoursUnit", {
                        n: fmt(row.avgResponseHours, 1),
                      })}
                    </title>
                  </path>

                  {/* bilingual label + critical rate */}
                  <text
                    x={geo.labelX}
                    y={geo.labelY - 10}
                    textAnchor="middle"
                    className={
                      isDark ? "fill-white" : "fill-brand-900 dark:fill-white"
                    }
                    fontSize="11"
                    fontWeight="700"
                  >
                    {primary}
                  </text>
                  <text
                    x={geo.labelX}
                    y={geo.labelY + 3}
                    textAnchor="middle"
                    className={
                      isDark
                        ? "fill-white/80"
                        : "fill-slate-600 dark:fill-slate-300"
                    }
                    fontSize="8.5"
                    fontWeight="500"
                  >
                    {secondary}
                  </text>
                  <text
                    x={geo.labelX}
                    y={geo.labelY + 16}
                    textAnchor="middle"
                    className={
                      isDark
                        ? "fill-mint-200"
                        : "fill-brand-600 dark:fill-mint-200"
                    }
                    fontSize="10"
                    fontWeight="700"
                  >
                    {rateLabel}
                  </text>
                </g>
              );
            })}
          </svg>
        </div>

        <div className="mt-5 overflow-x-auto">
          <div className="mb-2 flex flex-wrap gap-4 text-[11px] text-slate-500">
            <span className="flex items-center gap-1.5">
              <span className="h-2.5 w-2.5 rounded-sm bg-slate-300 dark:bg-slate-600" />
              {t("totalPatients")}
            </span>
            <span className="flex items-center gap-1.5">
              <span className="h-2.5 w-2.5 rounded-sm bg-brand-500" />
              {t("urgentCasesCol")}
            </span>
          </div>
          <div
            className="grid min-w-[640px] gap-1.5"
            style={{ gridTemplateColumns: "repeat(13, minmax(0, 1fr))" }}
          >
            {[...regions]
              .sort((a, b) => b.totalPatients - a.totalPatients)
              .map((row) => (
                <div key={row.regionKey} className="flex flex-col items-center">
                  <div className="flex h-24 w-full items-end justify-center gap-0.5">
                    <div
                      className="w-[45%] rounded-t-sm bg-slate-300 dark:bg-slate-600"
                      style={{
                        height: `${(row.totalPatients / maxPatients) * 100}%`,
                        minHeight: 4,
                      }}
                      title={`${t("totalPatients")}: ${fmt(row.totalPatients)}`}
                    />
                    <div
                      className="w-[45%] rounded-t-sm bg-brand-500"
                      style={{
                        height: `${(row.urgentCases / maxUrgent) * 100}%`,
                        minHeight: 4,
                      }}
                      title={`${t("urgentCasesCol")}: ${fmt(row.urgentCases)}`}
                    />
                  </div>
                  <p className="mt-1.5 w-full truncate text-center text-[9px] text-slate-500">
                    {t(row.regionKey as MessageKey)}
                  </p>
                </div>
              ))}
          </div>
        </div>
      </div>
    </div>
  );
}

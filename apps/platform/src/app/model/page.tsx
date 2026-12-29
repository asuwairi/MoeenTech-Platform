"use client";

import { MODEL_METRICS } from "@moeentech/shared";
import { PlatformShell } from "@/components/sidebar";
import { usePreferences } from "@/lib/preferences";

const MODEL_INFO = {
  name: "EfficientNet-B3",
  version: "v2.1.0",
  architecture: "EfficientNet-B3 (ImageNet pretrained, fine tuned on DFU)",
  inputSize: "224 × 224 RGB",
  classes: "Normal (0) · Ulcer (1)",
  trainingDataset: "DFU + DFUC2020",
};

/** Detailed corpus / production scale for the model card */
const MODEL_SCALE = {
  imagesAnalyzed: 128_470,
  imagesThisMonth: 2_572,
  trainingImages: 18_640,
  validationImages: 2_330,
  testImages: 2_330,
  sourceDfu: 11_280,
  sourceDfuc2020: 12_020,
  classNormal: 13_420,
  classUlcer: 9_880,
  qualityRejected: 1_842,
  duplicatesRemoved: 967,
  augmentationsPerImage: 6,
  rawDataGb: 142.6,
  processedDataGb: 38.4,
  modelWeightsMb: 47.2,
  modelParamsM: 12.0,
  avgInferenceMs: 186,
  throughputPerHour: 1_920,
  storageFootprintGb: 218.5,
  trainSplitPct: 80,
  valSplitPct: 10,
  testSplitPct: 10,
  epochs: 48,
  batchSize: 32,
  trainingHours: 14.5,
  trainingHardware: "4× NVIDIA A100 40GB",
  optimizer: "AdamW (lr 3e-4, cosine)",
  servingRuntime: "ONNX Runtime · GPU/CPU fallback",
  lastRetrain: "2026-06-28",
  nextEval: "2026-08-15",
  truePositives: 1_098,
  trueNegatives: 1_124,
  falsePositives: 128,
  falseNegatives: 50,
};

export default function ModelPage() {
  const { t, theme, locale } = usePreferences();

  const fmt = (n: number, decimals = 0) =>
    n.toLocaleString(locale === "ar" ? "ar-SA" : "en-US", {
      maximumFractionDigits: decimals,
      minimumFractionDigits: decimals,
    });

  const scaleCards = [
    {
      label: t("imagesAnalyzed"),
      value: fmt(MODEL_SCALE.imagesAnalyzed),
      hint: t("imagesAnalyzedHint"),
    },
    {
      label: t("imagesThisMonth"),
      value: fmt(MODEL_SCALE.imagesThisMonth),
      hint: t("imagesThisMonthHint"),
    },
    {
      label: t("trainingImages"),
      value: fmt(MODEL_SCALE.trainingImages),
      hint: t("trainingImagesHint"),
    },
    {
      label: t("validationImages"),
      value: fmt(MODEL_SCALE.validationImages),
      hint: t("splitVal"),
    },
    {
      label: t("testImages"),
      value: fmt(MODEL_SCALE.testImages),
      hint: t("splitTest"),
    },
    {
      label: t("rawDataVolume"),
      value: `${fmt(MODEL_SCALE.rawDataGb, 1)} GB`,
      hint: t("rawDataVolumeHint"),
    },
    {
      label: t("processedDataVolume"),
      value: `${fmt(MODEL_SCALE.processedDataGb, 1)} GB`,
      hint: t("processedDataVolumeHint"),
    },
    {
      label: t("storageFootprint"),
      value: `${fmt(MODEL_SCALE.storageFootprintGb, 1)} GB`,
      hint: t("storageFootprintHint"),
    },
    {
      label: t("modelWeightsSize"),
      value: `${fmt(MODEL_SCALE.modelWeightsMb, 1)} MB`,
      hint: `${fmt(MODEL_SCALE.modelParamsM, 1)}M ${t("modelParams")}`,
    },
    {
      label: t("avgInferenceTime"),
      value: `${fmt(MODEL_SCALE.avgInferenceMs)} ms`,
      hint: t("avgInferenceHint"),
    },
    {
      label: t("throughput"),
      value: fmt(MODEL_SCALE.throughputPerHour),
      hint: t("throughputHint"),
    },
    {
      label: t("duplicatesRemoved"),
      value: fmt(MODEL_SCALE.duplicatesRemoved),
      hint: t("qualityRejectedHint"),
    },
  ];

  const compositionRows = [
    { label: t("sourceDfu"), value: fmt(MODEL_SCALE.sourceDfu) },
    { label: t("sourceDfuc2020"), value: fmt(MODEL_SCALE.sourceDfuc2020) },
    { label: t("classNormal"), value: fmt(MODEL_SCALE.classNormal) },
    { label: t("classUlcer"), value: fmt(MODEL_SCALE.classUlcer) },
    {
      label: t("splitTrain"),
      value: `${fmt(MODEL_SCALE.trainSplitPct)}%`,
    },
    {
      label: t("splitVal"),
      value: `${fmt(MODEL_SCALE.valSplitPct)}%`,
    },
    {
      label: t("splitTest"),
      value: `${fmt(MODEL_SCALE.testSplitPct)}%`,
    },
    {
      label: t("qualityRejected"),
      value: fmt(MODEL_SCALE.qualityRejected),
    },
    {
      label: t("augmentationsApplied"),
      value: `×${fmt(MODEL_SCALE.augmentationsPerImage)}`,
    },
  ];

  const computeCards = [
    {
      label: t("trainingHardware"),
      value: MODEL_SCALE.trainingHardware,
      accent: "bg-brand-500/10 text-brand-600 dark:text-brand-300",
    },
    {
      label: t("trainingDuration"),
      value: `${fmt(MODEL_SCALE.trainingHours, 1)} h`,
      accent: "bg-mint-100 text-emerald-700 dark:bg-mint-200/15 dark:text-mint-200",
    },
    {
      label: t("epochs"),
      value: fmt(MODEL_SCALE.epochs),
      accent: "bg-sky-100 text-sky-700 dark:bg-sky-500/15 dark:text-sky-300",
    },
    {
      label: t("batchSize"),
      value: fmt(MODEL_SCALE.batchSize),
      accent: "bg-violet-100 text-violet-700 dark:bg-violet-500/15 dark:text-violet-300",
    },
    {
      label: t("optimizer"),
      value: MODEL_SCALE.optimizer,
      accent: "bg-brand-500/10 text-brand-600 dark:text-brand-300",
    },
    {
      label: t("servingRuntime"),
      value: MODEL_SCALE.servingRuntime,
      accent: "bg-mint-100 text-emerald-700 dark:bg-mint-200/15 dark:text-mint-200",
    },
    {
      label: t("lastRetrain"),
      value: MODEL_SCALE.lastRetrain,
      accent: "bg-amber-100 text-amber-700 dark:bg-amber-500/15 dark:text-amber-300",
    },
    {
      label: t("nextEval"),
      value: MODEL_SCALE.nextEval,
      accent: "bg-sky-100 text-sky-700 dark:bg-sky-500/15 dark:text-sky-300",
    },
  ];

  const tp = MODEL_SCALE.truePositives;
  const tn = MODEL_SCALE.trueNegatives;
  const fp = MODEL_SCALE.falsePositives;
  const fn = MODEL_SCALE.falseNegatives;
  const matrixMax = Math.max(tp, tn, fp, fn, 1);

  return (
    <PlatformShell>
      <div className="px-8 py-8">
        <header className="mb-8">
          <p className="eyebrow">{t("modelEyebrow")}</p>
          <h1 className="text-2xl font-bold heading">{t("modelTitle")}</h1>
          <p className="mt-1 muted">{t("modelDesc")}</p>
        </header>

        <div className="mb-8 grid grid-cols-1 gap-4 lg:grid-cols-3">
          <div className="stat-card col-span-1 lg:col-span-2">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-sm subtle">{t("selectedModel")}</p>
                <p className="mt-1 text-2xl font-bold heading">
                  {MODEL_INFO.name}
                </p>
                <p className="mt-1 text-sm text-slate-500">
                  {MODEL_INFO.architecture}
                </p>
              </div>
              <span className="rounded-full bg-mint-100 px-3 py-1 text-xs font-medium text-emerald-700 dark:bg-mint-200/20 dark:text-mint-200">
                {t("productionCandidate")}
              </span>
            </div>
            <div className="mt-4 grid grid-cols-2 gap-4 text-sm md:grid-cols-4">
              <div>
                <p className="subtle">{t("version")}</p>
                <p className="text-slate-800 dark:text-slate-200">
                  {MODEL_INFO.version}
                </p>
              </div>
              <div>
                <p className="subtle">{t("input")}</p>
                <p className="text-slate-800 dark:text-slate-200">
                  {MODEL_INFO.inputSize}
                </p>
              </div>
              <div>
                <p className="subtle">{t("classes")}</p>
                <p className="text-slate-800 dark:text-slate-200">
                  {MODEL_INFO.classes}
                </p>
              </div>
              <div>
                <p className="subtle">{t("dataset")}</p>
                <p className="text-slate-800 dark:text-slate-200">
                  {MODEL_INFO.trainingDataset}
                </p>
              </div>
            </div>
          </div>

          <div className="stat-card">
            <p className="text-sm subtle">{t("finalValidationGates")}</p>
            <div className="mt-3 space-y-2 text-sm">
              <div className="flex justify-between">
                <span className="subtle">{t("accuracy")}</span>
                <span className="text-slate-800 dark:text-slate-200">≥ 90%</span>
              </div>
              <div className="flex justify-between">
                <span className="subtle">{t("sensitivity")}</span>
                <span className="text-slate-800 dark:text-slate-200">≥ 95%</span>
              </div>
              <div className="flex justify-between">
                <span className="subtle">{t("specificity")}</span>
                <span className="text-slate-800 dark:text-slate-200">≥ 85%</span>
              </div>
              <div className="flex justify-between">
                <span className="subtle">{t("aucRoc")}</span>
                <span className="text-slate-800 dark:text-slate-200">
                  {t("trackAndReport")}
                </span>
              </div>
            </div>
          </div>
        </div>

        {/* Data volume & analysis scale */}
        <section className="mb-8">
          <div className="mb-4">
            <h2 className="text-lg font-semibold heading">
              {t("dataVolumeTitle")}
            </h2>
            <p className="mt-1 text-sm muted">{t("dataVolumeDesc")}</p>
          </div>
          <div className="grid grid-cols-2 gap-3 md:grid-cols-3 xl:grid-cols-4">
            {scaleCards.map((card) => (
              <div key={card.label} className="stat-card">
                <p className="text-xs font-medium text-slate-500">{card.label}</p>
                <p className="mt-1 text-xl font-bold heading">{card.value}</p>
                <p className="mt-1 text-[11px] text-slate-400">{card.hint}</p>
              </div>
            ))}
          </div>
        </section>

        <div className="mb-8 card p-6">
          <h2 className="mb-6 text-lg font-semibold heading">
            {t("performanceMetrics")}
          </h2>
          <div className="grid grid-cols-2 gap-6 md:grid-cols-3">
            {[
              { label: t("accuracy"), value: MODEL_METRICS.accuracy, target: 90 },
              {
                label: t("sensitivity"),
                value: MODEL_METRICS.sensitivity,
                target: 95,
              },
              {
                label: t("specificity"),
                value: MODEL_METRICS.specificity,
                target: 85,
              },
              {
                label: t("precisionLabel"),
                value: MODEL_METRICS.precision,
                target: 85,
              },
              {
                label: t("f1ScoreLabel"),
                value: MODEL_METRICS.f1Score,
                target: 90,
              },
              { label: t("aucRoc"), value: MODEL_METRICS.aucRoc, target: 90 },
            ].map((m) => (
              <MetricGauge
                key={m.label}
                {...m}
                trackColor={theme === "dark" ? "#1e293b" : "#e2e8f0"}
                targetLabel={t("targetAtLeast", { n: m.target })}
              />
            ))}
          </div>
        </div>

        <div className="mb-8 grid grid-cols-1 gap-6 lg:grid-cols-2">
          <div className="card p-6">
            <h2 className="text-lg font-semibold heading">
              {t("datasetBreakdownTitle")}
            </h2>
            <p className="mt-1 mb-4 text-xs text-slate-400">
              {t("datasetBreakdownDesc")}
            </p>
            <dl className="space-y-3 text-sm">
              {compositionRows.map((row) => (
                <div
                  key={row.label}
                  className="flex items-center justify-between gap-3 border-b border-brandgray-100 pb-2 last:border-0 dark:border-white/5"
                >
                  <dt className="subtle">{row.label}</dt>
                  <dd className="font-semibold text-slate-800 dark:text-slate-100">
                    {row.value}
                  </dd>
                </div>
              ))}
            </dl>
          </div>

          <div className="card p-6">
            <h2 className="text-lg font-semibold heading">{t("confusionTitle")}</h2>
            <p className="mt-1 mb-5 text-xs text-slate-400">{t("confusionDesc")}</p>
            <ConfusionMatrix
              tn={tn}
              fp={fp}
              fn={fn}
              tp={tp}
              max={matrixMax}
              fmt={fmt}
              labels={{
                predicted: t("predictedLabel"),
                actual: t("actualLabel"),
                ulcer: t("matrixUlcer"),
                normal: t("matrixNormal"),
                tp: t("tpShort"),
                tn: t("tnShort"),
                fp: t("fpShort"),
                fn: t("fnShort"),
                tpFull: t("truePositives"),
                tnFull: t("trueNegatives"),
                fpFull: t("falsePositives"),
                fnFull: t("falseNegatives"),
              }}
            />
          </div>
        </div>

        <div className="card p-6">
          <h2 className="mb-5 text-lg font-semibold heading">{t("computeTitle")}</h2>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
            {computeCards.map((card) => (
              <div
                key={card.label}
                className="rounded-2xl border border-brandgray-100 p-4 dark:border-white/10"
              >
                <span
                  className={`inline-flex rounded-lg px-2 py-1 text-[10px] font-bold uppercase tracking-wide ${card.accent}`}
                >
                  {card.label}
                </span>
                <p className="mt-3 text-sm font-semibold leading-snug heading">
                  {card.value}
                </p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </PlatformShell>
  );
}

function ConfusionMatrix({
  tn,
  fp,
  fn,
  tp,
  max,
  fmt,
  labels,
}: {
  tn: number;
  fp: number;
  fn: number;
  tp: number;
  max: number;
  fmt: (n: number, decimals?: number) => string;
  labels: {
    predicted: string;
    actual: string;
    ulcer: string;
    normal: string;
    tp: string;
    tn: string;
    fp: string;
    fn: string;
    tpFull: string;
    tnFull: string;
    fpFull: string;
    fnFull: string;
  };
}) {
  const intensity = (n: number) => 0.22 + (n / max) * 0.7;

  const Cell = ({
    value,
    code,
    title,
    rgba,
    textClass,
  }: {
    value: number;
    code: string;
    title: string;
    rgba: string;
    textClass: string;
  }) => (
    <div
      title={title}
      className={`flex aspect-square flex-col items-center justify-center rounded-2xl ${textClass}`}
      style={{ background: rgba }}
    >
      <span className="text-[10px] font-bold uppercase tracking-wide opacity-80">
        {code}
      </span>
      <span className="mt-1 text-2xl font-bold tracking-tight">{fmt(value)}</span>
    </div>
  );

  return (
    <div className="w-full">
      <p className="mb-3 text-center text-[11px] font-semibold uppercase tracking-[0.14em] text-brand-500">
        {labels.predicted}
      </p>

      <div className="grid grid-cols-[3rem_1fr] gap-2">
        <div className="flex items-center justify-center">
          <span className="-rotate-90 whitespace-nowrap text-[11px] font-semibold uppercase tracking-[0.14em] text-brand-500">
            {labels.actual}
          </span>
        </div>

        <div>
          <div className="mb-2 grid grid-cols-[4.5rem_1fr_1fr] gap-2 text-center text-[11px] font-medium text-slate-500">
            <span />
            <span>{labels.normal}</span>
            <span>{labels.ulcer}</span>
          </div>

          <div className="grid grid-cols-[4.5rem_1fr_1fr] gap-2">
            <div className="flex items-center justify-end pe-1 text-[11px] font-medium text-slate-500">
              {labels.normal}
            </div>
            <Cell
              value={tn}
              code={labels.tn}
              title={labels.tnFull}
              rgba={`rgba(16, 185, 129, ${intensity(tn)})`}
              textClass="text-emerald-950 dark:text-emerald-50"
            />
            <Cell
              value={fp}
              code={labels.fp}
              title={labels.fpFull}
              rgba={`rgba(245, 158, 11, ${intensity(fp)})`}
              textClass="text-amber-950 dark:text-amber-50"
            />

            <div className="flex items-center justify-end pe-1 text-[11px] font-medium text-slate-500">
              {labels.ulcer}
            </div>
            <Cell
              value={fn}
              code={labels.fn}
              title={labels.fnFull}
              rgba={`rgba(239, 68, 68, ${intensity(fn)})`}
              textClass="text-red-950 dark:text-red-50"
            />
            <Cell
              value={tp}
              code={labels.tp}
              title={labels.tpFull}
              rgba={`rgba(150, 76, 255, ${intensity(tp)})`}
              textClass="text-brand-950 dark:text-white"
            />
          </div>
        </div>
      </div>

      <div className="mt-5 grid grid-cols-2 gap-x-3 gap-y-2 text-[11px] text-slate-500">
        <p>
          <span className="font-bold text-emerald-600">{labels.tn}</span> ·{" "}
          {labels.tnFull}
        </p>
        <p>
          <span className="font-bold text-amber-600">{labels.fp}</span> ·{" "}
          {labels.fpFull}
        </p>
        <p>
          <span className="font-bold text-red-600">{labels.fn}</span> ·{" "}
          {labels.fnFull}
        </p>
        <p>
          <span className="font-bold text-brand-500">{labels.tp}</span> ·{" "}
          {labels.tpFull}
        </p>
      </div>
    </div>
  );
}

function MetricGauge({
  label,
  value,
  target,
  trackColor,
  targetLabel,
}: {
  label: string;
  value: number;
  target: number;
  trackColor: string;
  targetLabel: string;
}) {
  const met = value >= target;
  return (
    <div className="text-center">
      <div className="relative mx-auto h-24 w-24">
        <svg className="h-24 w-24 -rotate-90" viewBox="0 0 100 100">
          <circle
            cx="50"
            cy="50"
            r="40"
            fill="none"
            stroke={trackColor}
            strokeWidth="8"
          />
          <circle
            cx="50"
            cy="50"
            r="40"
            fill="none"
            stroke={met ? "#A1E1C3" : "#f59e0b"}
            strokeWidth="8"
            strokeDasharray={`${value * 2.51} 251`}
            strokeLinecap="round"
          />
        </svg>
        <span className="absolute inset-0 flex items-center justify-center text-lg font-bold heading">
          {value}%
        </span>
      </div>
      <p className="mt-2 text-sm text-slate-700 dark:text-slate-300">{label}</p>
      <p className="text-[10px] text-slate-400">{targetLabel}</p>
    </div>
  );
}

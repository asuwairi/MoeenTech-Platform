"use client";

import { PlatformShell } from "@/components/sidebar";
import { usePreferences } from "@/lib/preferences";
import type { MessageKey } from "@/lib/i18n/messages";

export default function IntegrationPage() {
  const { t } = usePreferences();

  const endpoints: {
    name: MessageKey;
    endpoint: string;
    status: string;
    latency: string;
  }[] = [
    {
      name: "epDemographics",
      endpoint: "GET /api/bestcare/patients/{mrn}",
      status: "disconnected",
      latency: "—",
    },
    {
      name: "epLabs",
      endpoint: "GET /api/bestcare/labs/{mrn}",
      status: "disconnected",
      latency: "—",
    },
    {
      name: "epHistory",
      endpoint: "GET /api/bestcare/history/{mrn}",
      status: "disconnected",
      latency: "—",
    },
    {
      name: "epSaveAssessment",
      endpoint: "POST /api/bestcare/assessments",
      status: "disconnected",
      latency: "—",
    },
    {
      name: "epDocumentation",
      endpoint: "POST /api/bestcare/documentation",
      status: "disconnected",
      latency: "—",
    },
    {
      name: "epOfflineSync",
      endpoint: "POST /api/bestcare/sync",
      status: "disconnected",
      latency: "—",
    },
  ];

  const syncLog: {
    time: string;
    action: MessageKey;
    mrn: string;
    status: "success" | "warning";
  }[] = [];

  return (
    <PlatformShell>
      <div className="px-8 py-8">
        <header className="mb-8">
          <p className="eyebrow">{t("integrationEyebrow")}</p>
          <h1 className="text-2xl font-bold heading">{t("integrationTitle")}</h1>
          <p className="mt-1 muted">{t("integrationDesc")}</p>
        </header>

        <div className="mb-8 grid grid-cols-1 gap-4 md:grid-cols-3">
          <div className="stat-card">
            <p className="text-sm subtle">{t("connectionStatus")}</p>
            <div className="mt-2 flex items-center gap-2">
              <span className="h-3 w-3 rounded-full bg-slate-400" />
              <span className="text-xl font-bold text-slate-500 dark:text-slate-400">
                {t("disconnected")}
              </span>
            </div>
          </div>
          <div className="stat-card">
            <p className="text-sm subtle">{t("avgLatency")}</p>
            <p className="mt-2 text-xl font-bold heading">—</p>
          </div>
          <div className="stat-card">
            <p className="text-sm subtle">{t("syncSuccessRate")}</p>
            <p className="mt-2 text-xl font-bold heading">0%</p>
          </div>
        </div>

        <div className="mb-8 card p-6">
          <h2 className="mb-4 text-lg font-semibold heading">
            {t("mediationEndpoints")}
          </h2>
          <div className="space-y-3">
            {endpoints.map((ep) => (
              <div
                key={ep.name}
                className="flex flex-col gap-2 rounded-lg surface-soft px-4 py-3 sm:flex-row sm:items-center sm:justify-between"
              >
                <div>
                  <p className="text-sm font-medium text-slate-800 dark:text-slate-200">
                    {t(ep.name)}
                  </p>
                  <p className="font-mono text-xs text-slate-500">
                    {ep.endpoint}
                  </p>
                </div>
                <div className="flex items-center gap-4">
                  <span className="text-xs text-slate-500">{ep.latency}</span>
                  <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-600 dark:bg-white/10 dark:text-slate-300">
                    {t("disconnected")}
                  </span>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="card p-6">
          <h2 className="mb-4 text-lg font-semibold heading">{t("syncLog")}</h2>
          <p className="mb-3 text-xs text-slate-500">{t("syncLogNote")}</p>
          <div className="space-y-2">
            {syncLog.length === 0 && (
              <p className="rounded-lg bg-slate-50 px-4 py-3 text-sm text-slate-500 dark:bg-slate-800/40">
                {t("noRecentSync")}
              </p>
            )}
            {syncLog.map((log, i) => (
              <div
                key={i}
                className="flex flex-wrap items-center gap-3 rounded-lg bg-slate-50 px-4 py-2 text-sm dark:bg-slate-800/40"
              >
                <span className="font-mono text-xs text-slate-500">
                  {log.time}
                </span>
                <span className="flex-1 text-slate-700 dark:text-slate-300">
                  {t(log.action)}
                </span>
                <span className="font-mono text-xs text-slate-500">
                  {log.mrn}
                </span>
                <span
                  className={`rounded px-2 py-0.5 text-xs ${
                    log.status === "success"
                      ? "bg-mint-100 text-emerald-700 dark:bg-mint-200/20 dark:text-mint-200"
                      : "bg-amber-50 text-amber-700 dark:bg-amber-500/15 dark:text-amber-300"
                  }`}
                >
                  {t(log.status)}
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </PlatformShell>
  );
}

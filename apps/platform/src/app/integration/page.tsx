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
      status: "connected",
      latency: "124ms",
    },
    {
      name: "epLabs",
      endpoint: "GET /api/bestcare/labs/{mrn}",
      status: "connected",
      latency: "98ms",
    },
    {
      name: "epHistory",
      endpoint: "GET /api/bestcare/history/{mrn}",
      status: "connected",
      latency: "112ms",
    },
    {
      name: "epSaveAssessment",
      endpoint: "POST /api/bestcare/assessments",
      status: "connected",
      latency: "156ms",
    },
    {
      name: "epDocumentation",
      endpoint: "POST /api/bestcare/documentation",
      status: "connected",
      latency: "143ms",
    },
    {
      name: "epOfflineSync",
      endpoint: "POST /api/bestcare/sync",
      status: "connected",
      latency: "—",
    },
  ];

  const syncLog: {
    time: string;
    action: MessageKey;
    mrn: string;
    status: "success" | "warning";
  }[] = [
    {
      time: "10:42:15",
      action: "logSaveInsights",
      mrn: "MRN-10482",
      status: "success",
    },
    {
      time: "10:30:08",
      action: "logDemographics",
      mrn: "MRN-20931",
      status: "success",
    },
    {
      time: "10:15:44",
      action: "logDocSynced",
      mrn: "MRN-31567",
      status: "success",
    },
    {
      time: "09:58:22",
      action: "logAssessmentSaved",
      mrn: "MRN-42108",
      status: "success",
    },
    {
      time: "09:45:01",
      action: "logTimeout",
      mrn: "MRN-10482",
      status: "warning",
    },
    {
      time: "09:44:58",
      action: "logOffline",
      mrn: "—",
      status: "warning",
    },
    {
      time: "09:45:12",
      action: "logSyncResumed",
      mrn: "MRN-10482",
      status: "success",
    },
  ];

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
              <span className="h-3 w-3 rounded-full bg-mint-300" />
              <span className="text-xl font-bold text-emerald-700 dark:text-emerald-400">
                {t("connected")}
              </span>
            </div>
          </div>
          <div className="stat-card">
            <p className="text-sm subtle">{t("avgLatency")}</p>
            <p className="mt-2 text-xl font-bold heading">127ms</p>
          </div>
          <div className="stat-card">
            <p className="text-sm subtle">{t("syncSuccessRate")}</p>
            <p className="mt-2 text-xl font-bold heading">99.2%</p>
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
                  <span className="rounded-full bg-mint-100 px-2.5 py-0.5 text-xs font-medium text-emerald-700 dark:bg-mint-200/20 dark:text-mint-200">
                    {t("connected")}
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

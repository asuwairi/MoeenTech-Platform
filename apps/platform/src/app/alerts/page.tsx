"use client";

import { useMemo, useState } from "react";
import { PlatformShell } from "@/components/sidebar";
import {
  getDoctorAlerts,
  type DoctorAlert,
} from "@/lib/decision-dashboard-data";
import { usePreferences } from "@/lib/preferences";
import type { MessageKey } from "@/lib/i18n/messages";

type SeverityFilter = "all" | DoctorAlert["severity"];

const SEVERITY_OPTIONS: { id: SeverityFilter; label: MessageKey }[] = [
  { id: "all", label: "filterAll" },
  { id: "critical", label: "filterCritical" },
  { id: "high", label: "filterHigh" },
  { id: "moderate", label: "filterModerate" },
];

export default function AlertsPage() {
  const { t, locale } = usePreferences();
  const alerts = useMemo(() => getDoctorAlerts(), []);
  const [severity, setSeverity] = useState<SeverityFilter>("all");

  const filtered = useMemo(() => {
    if (severity === "all") return alerts;
    return alerts.filter((a) => a.severity === severity);
  }, [alerts, severity]);

  const counts = useMemo(() => {
    const next = { all: alerts.length, critical: 0, high: 0, moderate: 0 };
    for (const a of alerts) next[a.severity] += 1;
    return next;
  }, [alerts]);

  return (
    <PlatformShell>
      <div className="px-6 py-6 lg:px-8">
        <header className="mb-6">
          <h1 className="text-3xl font-bold tracking-tight heading">
            {t("doctorAlerts")}
          </h1>
          <p className="mt-1 text-sm muted">{t("doctorAlertsDesc")}</p>
        </header>

        <div className="mb-4 flex flex-wrap gap-2">
          {SEVERITY_OPTIONS.map((opt) => {
            const active = severity === opt.id;
            return (
              <button
                key={opt.id}
                type="button"
                onClick={() => setSeverity(opt.id)}
                className={`rounded-full px-3 py-1.5 text-xs font-semibold transition ${
                  active
                    ? "bg-brand-500 text-white"
                    : "border border-brandgray-200 bg-white text-slate-600 dark:border-white/10 dark:bg-[#161616] dark:text-slate-300"
                }`}
              >
                {t(opt.label)}
                <span className="ms-1 opacity-80">({counts[opt.id]})</span>
              </button>
            );
          })}
        </div>

        <div className="card overflow-hidden">
          {filtered.length === 0 ? (
            <p className="px-6 py-12 text-center text-sm text-slate-400">
              {t("noMatchingCases")}
            </p>
          ) : (
            <div className="divide-y divide-brandgray-100 dark:divide-white/5">
              {filtered.map((alert) => (
                <DoctorAlertRow
                  key={alert.id}
                  alert={alert}
                  t={t}
                  locale={locale}
                />
              ))}
            </div>
          )}
        </div>
      </div>
    </PlatformShell>
  );
}

function DoctorAlertRow({
  alert,
  t,
  locale,
}: {
  alert: DoctorAlert;
  t: (key: MessageKey, vars?: Record<string, string | number>) => string;
  locale: string;
}) {
  const severityTone: Record<DoctorAlert["severity"], string> = {
    critical: "bg-red-100 text-red-700 dark:bg-red-500/20 dark:text-red-300",
    high: "bg-orange-100 text-orange-700 dark:bg-orange-500/20 dark:text-orange-300",
    moderate:
      "bg-amber-100 text-amber-700 dark:bg-amber-500/20 dark:text-amber-300",
  };

  const statusTone: Record<DoctorAlert["status"], string> = {
    sent: "text-brand-500",
    acknowledged: "text-emerald-600 dark:text-emerald-400",
    pending: "text-amber-600 dark:text-amber-400",
  };

  const statusKey: Record<DoctorAlert["status"], MessageKey> = {
    sent: "alertStatusSent",
    acknowledged: "alertStatusAck",
    pending: "alertStatusPending",
  };

  const channelKey: Record<DoctorAlert["channel"], MessageKey> = {
    push: "alertChannelPush",
    sms: "alertChannelSms",
    in_app: "alertChannelInApp",
  };

  const time = new Date(alert.sentAt).toLocaleString(
    locale === "ar" ? "ar-SA" : "en-US",
    { dateStyle: "medium", timeStyle: "short" }
  );

  return (
    <div className="flex flex-col gap-3 px-6 py-4 sm:flex-row sm:items-start sm:justify-between">
      <div className="min-w-0 flex-1">
        <div className="mb-1.5 flex flex-wrap items-center gap-2">
          <span
            className={`rounded-full px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wide ${severityTone[alert.severity]}`}
          >
            {alert.severity}
          </span>
          <span className="text-sm font-semibold heading">
            {t(alert.titleKey as MessageKey)}
          </span>
        </div>
        <p className="text-sm text-slate-600 dark:text-slate-300">
          {t(alert.detailKey as MessageKey)}
        </p>
        <p className="mt-2 text-xs text-slate-400">
          {t("alertPhysician")}: {alert.physician} · {t("alertPatient")}:{" "}
          {alert.patient} · {t(alert.regionKey as MessageKey)}
        </p>
      </div>
      <div className="shrink-0 text-start sm:text-end">
        <p className={`text-xs font-semibold ${statusTone[alert.status]}`}>
          {t(statusKey[alert.status])}
        </p>
        <p className="mt-1 text-xs text-slate-500">
          {t(channelKey[alert.channel])}
        </p>
        <p className="mt-1 text-[11px] text-slate-400">{time}</p>
      </div>
    </div>
  );
}

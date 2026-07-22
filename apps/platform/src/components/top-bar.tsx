"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { PreferenceIconBar } from "@/components/preference-icons";
import { useAuth } from "@/lib/auth";
import { getUnreadAlertCount } from "@/lib/decision-dashboard-data";
import { usePreferences } from "@/lib/preferences";

export function TopBar() {
  const { t } = usePreferences();
  const { user } = useAuth();
  const pathname = usePathname();
  const unread = getUnreadAlertCount();
  const onAlerts = pathname.startsWith("/alerts");

  if (!user) return null;

  const initials = user.name
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((p) => p[0]?.toUpperCase())
    .join("");

  return (
    <header className="sticky top-0 z-20 border-b border-brandgray-200/80 bg-brandgray-100/90 px-6 py-4 backdrop-blur dark:border-white/10 dark:bg-black/90">
      <div className="flex items-center gap-4">
        <div className="relative min-w-0 flex-1">
          <span className="pointer-events-none absolute inset-y-0 start-3 flex items-center text-slate-400">
            <SearchIcon />
          </span>
          <input
            type="search"
            placeholder={t("searchPlaceholder")}
            className="w-full max-w-xl rounded-2xl border-0 bg-white py-2.5 ps-10 pe-4 text-sm text-slate-700 shadow-[0_4px_20px_rgba(15,23,42,0.04)] outline-none ring-brand-500/20 placeholder:text-slate-400 focus:ring-2 dark:bg-slate-900 dark:text-slate-200"
          />
        </div>

        <div className="flex shrink-0 items-center gap-2" dir="ltr">
          <PreferenceIconBar />

          <Link
            href="/alerts"
            title={t("doctorAlerts")}
            aria-label={t("doctorAlerts")}
            className={`relative flex h-10 w-10 items-center justify-center rounded-full shadow-[0_4px_20px_rgba(15,23,42,0.04)] transition ${
              onAlerts
                ? "bg-brand-500 text-white"
                : "bg-white text-slate-500 hover:text-brand-500 dark:bg-slate-900 dark:text-slate-400"
            }`}
          >
            <BellIcon />
            {unread > 0 && !onAlerts ? (
              <span className="absolute end-1.5 top-1.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-brand-500 px-1 text-[9px] font-bold text-white ring-2 ring-white dark:ring-slate-900">
                {unread > 9 ? "9+" : unread}
              </span>
            ) : null}
          </Link>

          <div className="flex h-10 w-10 items-center justify-center rounded-full bg-brand-500 text-xs font-bold text-white shadow-sm">
            {initials}
          </div>
        </div>
      </div>
    </header>
  );
}

function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" aria-hidden>
      <circle cx="11" cy="11" r="7" stroke="currentColor" strokeWidth="2" />
      <path
        d="M20 20l-3.5-3.5"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
      />
    </svg>
  );
}

function BellIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" aria-hidden>
      <path
        d="M6 9a6 6 0 1 1 12 0c0 3.5 1.5 5 2 6H4c.5-1 2-2.5 2-6Z"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinejoin="round"
      />
      <path
        d="M10 19a2 2 0 0 0 4 0"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
      />
    </svg>
  );
}

"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect } from "react";
import { BrandAppIcon } from "@/components/brand-logo";
import { TopBar } from "@/components/top-bar";
import {
  IconCases,
  IconIntegration,
  IconModel,
  IconOverview,
} from "@/components/icons";
import { usePreferences } from "@/lib/preferences";
import { useAuth } from "@/lib/auth";
import type { MessageKey } from "@/lib/i18n/messages";

const navItems: {
  href: string;
  labelKey: MessageKey;
  Icon: React.ComponentType<{ className?: string }>;
}[] = [
  { href: "/", labelKey: "navOverview", Icon: IconOverview },
  { href: "/model", labelKey: "navModel", Icon: IconModel },
  { href: "/cases", labelKey: "navCases", Icon: IconCases },
  { href: "/integration", labelKey: "navIntegration", Icon: IconIntegration },
];

export function PlatformSidebar() {
  const pathname = usePathname();
  const router = useRouter();
  const { t, isArabic } = usePreferences();
  const { user, logout } = useAuth();

  const initials =
    user?.name
      .split(" ")
      .filter(Boolean)
      .slice(0, 2)
      .map((p) => p[0]?.toUpperCase())
      .join("") || "U";

  return (
    <aside
      className={`fixed inset-y-0 z-30 flex w-[260px] flex-col bg-white dark:bg-black ${
        isArabic ? "right-0" : "left-0"
      }`}
    >
      <div className="border-b border-brandgray-200 px-5 py-5 dark:border-white/10">
        <div className="flex items-center gap-3">
          <BrandAppIcon size={44} />
          <div className="min-w-0">
            <p className="text-sm font-bold heading">معينتك</p>
            <p className="mt-0.5 text-[11px] text-slate-400">PrevenTech</p>
          </div>
        </div>
        <p className="mt-3 text-[11px] leading-relaxed text-slate-500 dark:text-slate-400">
          {t("tagline")}
        </p>
      </div>

      <nav className="flex-1 space-y-1 overflow-y-auto px-3 pb-4">
        {navItems.map((item) => {
          const active =
            item.href === "/"
              ? pathname === "/"
              : pathname.startsWith(item.href);
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`flex items-center gap-3 rounded-2xl px-4 py-3 text-sm font-medium transition ${
                active
                  ? "bg-brand-500 text-white shadow-md shadow-brand-500/25"
                  : "text-slate-500 hover:bg-brandgray-100 hover:text-brand-800 dark:text-slate-400 dark:hover:bg-white/5 dark:hover:text-white"
              }`}
            >
              <item.Icon className="shrink-0 opacity-90" />
              {t(item.labelKey)}
            </Link>
          );
        })}
      </nav>

      <div className="space-y-3 border-t border-brandgray-200 p-4 dark:border-white/10">
        {user && (
          <div className="rounded-2xl bg-brandgray-100 p-3 dark:bg-white/5">
            <div className="flex items-center gap-3">
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-brand-500 text-xs font-bold text-white">
                {initials}
              </div>
              <div className="min-w-0">
                <p className="truncate text-sm font-semibold text-brand-800 dark:text-white">
                  {user.name}
                </p>
                <p className="truncate text-xs text-slate-500">{user.position}</p>
              </div>
            </div>
            <button
              type="button"
              onClick={() => {
                logout();
                router.replace("/login");
              }}
              className="mt-3 flex w-full items-center justify-center gap-2 rounded-xl bg-white px-3 py-2 text-xs font-semibold text-red-500 shadow-sm transition hover:bg-red-50 dark:bg-black dark:hover:bg-red-500/10"
            >
              <LogoutIcon />
              {t("logout")}
            </button>
          </div>
        )}
        <a
          href="/apps/physician/index.html"
          target="_blank"
          rel="noopener noreferrer"
          className="btn-primary w-full text-xs"
        >
          {t("openPhysicianApp")}
        </a>
        <a
          href="/apps/patient/index.html"
          target="_blank"
          rel="noopener noreferrer"
          className="btn-primary mt-2 w-full text-xs"
        >
          {t("openPatientApp")}
        </a>
      </div>
    </aside>
  );
}

export function PlatformShell({ children }: { children: React.ReactNode }) {
  const { isArabic } = usePreferences();
  const { user, ready } = useAuth();
  const router = useRouter();

  useEffect(() => {
    if (ready && !user) {
      router.replace("/login");
    }
  }, [ready, user, router]);

  if (!ready || !user) {
    return (
      <div className="flex min-h-screen items-center justify-center page-shell">
        <div className="h-8 w-8 animate-pulse rounded-full bg-brand-500/40" />
      </div>
    );
  }

  return (
    <div className="page-shell">
      <PlatformSidebar />
      <main className={isArabic ? "pr-[260px]" : "pl-[260px]"}>
        <TopBar />
        {children}
      </main>
    </div>
  );
}

function LogoutIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" aria-hidden>
      <path
        d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
      />
      <path
        d="M16 17l5-5-5-5M21 12H9"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}

"use client";

import { FormEvent, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { BrandAppIcon } from "@/components/brand-logo";
import { PreferenceIconBar } from "@/components/preference-icons";
import { useAuth } from "@/lib/auth";
import { usePreferences } from "@/lib/preferences";

export default function LoginPage() {
  const { t } = usePreferences();
  const { user, ready, login } = useAuth();
  const router = useRouter();
  const [name, setName] = useState("Dr. Sara Al-Mutairi");
  const [position, setPosition] = useState("Clinical Data Analyst");
  const [email, setEmail] = useState("sara@preventechsa.com");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");

  useEffect(() => {
    if (ready && user) router.replace("/");
  }, [ready, user, router]);

  function onSubmit(e: FormEvent) {
    e.preventDefault();
    const trimmedName = name.trim();
    const trimmedPosition = position.trim();
    const trimmedEmail = email.trim();
    if (!trimmedName || !trimmedPosition || !trimmedEmail) {
      setError(t("loginError"));
      return;
    }
    login({
      name: trimmedName,
      position: trimmedPosition,
      email: trimmedEmail,
    });
    router.replace("/");
  }

  if (!ready || user) {
    return (
      <div className="flex min-h-screen items-center justify-center page-shell">
        <div className="h-8 w-8 animate-pulse rounded-full bg-brand-500/40" />
      </div>
    );
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-brandgray-100 px-4 dark:bg-black">
      <div className="w-full max-w-md">
        <div className="mb-4 flex justify-end" dir="ltr">
          <PreferenceIconBar />
        </div>

        <div className="card p-8">
          <div className="mb-6 flex flex-col items-center text-center">
            <BrandAppIcon size={72} className="mb-4" />
            <h1 className="text-2xl font-bold heading">{t("loginWelcome")}</h1>
            <p className="mt-2 text-sm muted">{t("loginSubtitle")}</p>
          </div>

          <form onSubmit={onSubmit} className="space-y-4">
            <div>
              <label className="mb-1.5 block text-sm font-medium text-slate-700 dark:text-slate-300">
                {t("loginName")}
              </label>
              <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder={t("loginNameHint")}
                className="w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-900 outline-none ring-brand-500/30 focus:ring-2 dark:border-slate-700 dark:bg-slate-950 dark:text-white"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-sm font-medium text-slate-700 dark:text-slate-300">
                {t("loginPosition")}
              </label>
              <input
                type="text"
                value={position}
                onChange={(e) => setPosition(e.target.value)}
                placeholder={t("loginPositionHint")}
                className="w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-900 outline-none ring-brand-500/30 focus:ring-2 dark:border-slate-700 dark:bg-slate-950 dark:text-white"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-sm font-medium text-slate-700 dark:text-slate-300">
                {t("loginEmail")}
              </label>
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder={t("loginEmailHint")}
                className="w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-900 outline-none ring-brand-500/30 focus:ring-2 dark:border-slate-700 dark:bg-slate-950 dark:text-white"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-sm font-medium text-slate-700 dark:text-slate-300">
                {t("loginPassword")}
              </label>
              <input
                type="password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder={t("loginPasswordHint")}
                className="w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-sm text-slate-900 outline-none ring-brand-500/30 focus:ring-2 dark:border-slate-700 dark:bg-slate-950 dark:text-white"
              />
            </div>

            {error && (
              <p className="text-sm text-red-600 dark:text-red-400">{error}</p>
            )}

            <button
              type="submit"
              className="w-full rounded-xl bg-brand-500 px-4 py-3 text-sm font-semibold text-white transition hover:bg-brand-600"
            >
              {t("loginButton")}
            </button>
          </form>

          <p className="mt-5 text-center text-[11px] text-slate-400">
            {t("loginDemoNote")}
          </p>
        </div>
      </div>
    </div>
  );
}

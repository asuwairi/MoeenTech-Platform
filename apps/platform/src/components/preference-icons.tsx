"use client";

import { usePreferences } from "@/lib/preferences";

type Props = {
  className?: string;
  showLanguage?: boolean;
  showTheme?: boolean;
};

export function PreferenceIconBar({
  className = "",
  showLanguage = true,
  showTheme = true,
}: Props) {
  const { locale, setLocale, theme, setTheme, t } = usePreferences();

  const btn =
    "flex h-10 w-10 items-center justify-center rounded-full bg-brand-500 text-white shadow-sm transition hover:bg-brand-600";

  return (
    <div className={`flex items-center gap-1.5 ${className}`}>
      {showLanguage && (
        <button
          type="button"
          title={locale === "en" ? t("arabic") : t("english")}
          aria-label={locale === "en" ? t("arabic") : t("english")}
          onClick={() => setLocale(locale === "en" ? "ar" : "en")}
          className={`${btn} text-[11px] font-bold ${
            locale === "ar" ? "font-arabic text-sm" : ""
          }`}
        >
          {locale === "en" ? "EN" : "ع"}
        </button>
      )}

      {showTheme && (
        <button
          type="button"
          title={theme === "light" ? t("dark") : t("light")}
          aria-label={theme === "light" ? t("dark") : t("light")}
          onClick={() => setTheme(theme === "light" ? "dark" : "light")}
          className={btn}
        >
          {theme === "light" ? <SunIcon /> : <MoonIcon />}
        </button>
      )}
    </div>
  );
}

function SunIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" aria-hidden>
      <circle cx="12" cy="12" r="4" stroke="currentColor" strokeWidth="2" />
      <path
        d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
      />
    </svg>
  );
}

function MoonIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" aria-hidden>
      <path
        d="M21 14.5A8.5 8.5 0 0 1 9.5 3a7 7 0 1 0 11.5 11.5Z"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}

import Link from "next/link";

export default function NotFound() {
  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-4 bg-[#F4F6F9] px-4 dark:bg-slate-950">
      <p className="text-4xl font-bold text-brand-500">404</p>
      <h1 className="text-lg font-semibold text-slate-900 dark:text-white">
        This page could not be found.
      </h1>
      <Link
        href="/"
        className="rounded-xl bg-brand-500 px-4 py-2.5 text-sm font-semibold text-white hover:bg-brand-600"
      >
        Back to Overview
      </Link>
    </div>
  );
}

"use client";

import { useCallback, useEffect, useState } from "react";
import type { AnalyticsDataPoint } from "@moeentech/shared";
import type { StoredCase } from "@/lib/case-types";

export function useLiveCases(pollMs = 4000) {
  const [cases, setCases] = useState<StoredCase[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const refresh = useCallback(async () => {
    try {
      const res = await fetch("/api/cases", { cache: "no-store" });
      if (!res.ok) throw new Error("Failed to load cases");
      const data = (await res.json()) as { cases: StoredCase[] };
      setCases(data.cases ?? []);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Failed to load cases");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    refresh();
    const id = setInterval(refresh, pollMs);
    return () => clearInterval(id);
  }, [refresh, pollMs]);

  return { cases, loading, error, refresh };
}

export function useLiveAnalytics(pollMs = 5000) {
  const [timeline, setTimeline] = useState<AnalyticsDataPoint[]>([]);
  const [totals, setTotals] = useState({
    assessments: 0,
    ulcers: 0,
    highRisk: 0,
    fromApp: 0,
  });
  const [loading, setLoading] = useState(true);

  const refresh = useCallback(async () => {
    try {
      const res = await fetch("/api/analytics", { cache: "no-store" });
      if (!res.ok) throw new Error("Failed to load analytics");
      const data = await res.json();
      setTimeline(data.timeline ?? []);
      setTotals(
        data.totals ?? {
          assessments: 0,
          ulcers: 0,
          highRisk: 0,
          fromApp: 0,
        }
      );
    } catch {
      /* keep last good data */
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    refresh();
    const id = setInterval(refresh, pollMs);
    return () => clearInterval(id);
  }, [refresh, pollMs]);

  return { timeline, totals, loading, refresh };
}

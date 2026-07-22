"use client";

type Point = { label: string; a: number; b: number; c?: number };

export function AreaTrendChart({
  points,
  aLabel,
  bLabel,
  cLabel,
}: {
  points: Point[];
  aLabel: string;
  bLabel: string;
  cLabel?: string;
}) {
  const w = 640;
  const h = 240;
  const pad = { t: 16, r: 12, b: 28, l: 36 };
  const innerW = w - pad.l - pad.r;
  const innerH = h - pad.t - pad.b;
  const max = Math.max(...points.flatMap((p) => [p.a, p.b, p.c ?? 0]), 1);

  const x = (i: number) =>
    pad.l + (points.length <= 1 ? 0 : (i / (points.length - 1)) * innerW);
  const y = (v: number) => pad.t + innerH - (v / max) * innerH;

  const line = (key: "a" | "b" | "c") =>
    points
      .map((p, i) => `${i === 0 ? "M" : "L"} ${x(i)} ${y(p[key] ?? 0)}`)
      .join(" ");

  const area = (key: "a" | "b") => {
    const top = points
      .map((p, i) => `${i === 0 ? "M" : "L"} ${x(i)} ${y(p[key])}`)
      .join(" ");
    return `${top} L ${x(points.length - 1)} ${pad.t + innerH} L ${x(0)} ${pad.t + innerH} Z`;
  };

  const gridYs = [0.25, 0.5, 0.75, 1].map((f) => pad.t + innerH * (1 - f));

  return (
    <div className="w-full">
      <svg viewBox={`0 0 ${w} ${h}`} className="h-64 w-full" role="img">
        <defs>
          <linearGradient id="fillA" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#964CFF" stopOpacity="0.28" />
            <stop offset="100%" stopColor="#964CFF" stopOpacity="0.02" />
          </linearGradient>
          <linearGradient id="fillB" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#A1E1C3" stopOpacity="0.45" />
            <stop offset="100%" stopColor="#A1E1C3" stopOpacity="0.02" />
          </linearGradient>
        </defs>

        {gridYs.map((gy) => (
          <line
            key={gy}
            x1={pad.l}
            x2={w - pad.r}
            y1={gy}
            y2={gy}
            stroke="currentColor"
            className="text-slate-200 dark:text-slate-800"
            strokeDasharray="4 4"
          />
        ))}

        <path d={area("a")} fill="url(#fillA)" />
        <path d={area("b")} fill="url(#fillB)" />
        <path
          d={line("a")}
          fill="none"
          stroke="#964CFF"
          strokeWidth="2.5"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
        <path
          d={line("b")}
          fill="none"
          stroke="#A1E1C3"
          strokeWidth="2.5"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
        {cLabel && (
          <path
            d={line("c")}
            fill="none"
            stroke="#6BCFF0"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeDasharray="5 4"
          />
        )}

        {points.map((p, i) => (
          <g key={p.label}>
            <circle cx={x(i)} cy={y(p.a)} r="3.5" fill="#964CFF" />
            <text
              x={x(i)}
              y={h - 8}
              textAnchor="middle"
              className="fill-slate-400"
              fontSize="10"
            >
              {p.label}
            </text>
          </g>
        ))}
      </svg>
      <div className="mt-1 flex flex-wrap gap-4 text-xs text-slate-500">
        <LegendDot color="bg-brand-500" label={aLabel} />
        <LegendDot color="bg-mint-400" label={bLabel} />
        {cLabel && <LegendDot color="bg-amber-500" label={cLabel} dashed />}
      </div>
    </div>
  );
}

export function DonutChart({
  segments,
  centerValue,
  centerLabel,
}: {
  segments: { label: string; value: number; color: string }[];
  centerValue: string;
  centerLabel: string;
}) {
  const size = 180;
  const stroke = 22;
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const total = segments.reduce((s, seg) => s + seg.value, 0) || 1;
  let offset = 0;

  return (
    <div className="flex flex-col items-center gap-4 sm:flex-row sm:items-center">
      <div className="relative shrink-0">
        <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke="currentColor"
            className="text-slate-100 dark:text-slate-800"
            strokeWidth={stroke}
          />
          {segments.map((seg) => {
            const len = (seg.value / total) * c;
            const el = (
              <circle
                key={seg.label}
                cx={size / 2}
                cy={size / 2}
                r={r}
                fill="none"
                stroke={seg.color}
                strokeWidth={stroke}
                strokeDasharray={`${len} ${c - len}`}
                strokeDashoffset={-offset}
                strokeLinecap="butt"
                transform={`rotate(-90 ${size / 2} ${size / 2})`}
              />
            );
            offset += len;
            return el;
          })}
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <p className="text-2xl font-bold heading">{centerValue}</p>
          <p className="text-[11px] text-slate-400">{centerLabel}</p>
        </div>
      </div>
      <ul className="w-full space-y-2 text-sm">
        {segments.map((seg) => (
          <li key={seg.label} className="flex items-center justify-between gap-3">
            <span className="flex items-center gap-2 text-slate-600 dark:text-slate-300">
              <span
                className="h-2.5 w-2.5 rounded-full"
                style={{ background: seg.color }}
              />
              {seg.label}
            </span>
            <span className="font-semibold text-slate-800 dark:text-slate-100">
              {seg.value}
              <span className="ms-1 text-xs font-normal text-slate-400">
                ({Math.round((seg.value / total) * 100)}%)
              </span>
            </span>
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Thick soft donut gauge — Joint-Payroll style, brand colors */
export function SoftGauge({
  value,
  label,
  color = "#964CFF",
  trackColor,
  size = 120,
  stroke = 14,
}: {
  value: number;
  label: string;
  color?: string;
  trackColor?: string;
  size?: number;
  stroke?: number;
}) {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const pct = Math.min(Math.max(value, 0), 100) / 100;
  const gradId = `sg-${color.replace("#", "")}-${size}`;

  return (
    <div className="flex flex-col items-center text-center">
      <div className="relative" style={{ width: size, height: size }}>
        <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
          <defs>
            <linearGradient id={gradId} x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stopColor={color} />
              <stop offset="100%" stopColor="#6BCFF0" />
            </linearGradient>
          </defs>
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke={trackColor ?? "currentColor"}
            className={trackColor ? undefined : "text-slate-100 dark:text-white/10"}
            strokeWidth={stroke}
          />
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke={`url(#${gradId})`}
            strokeWidth={stroke}
            strokeDasharray={`${pct * c} ${c}`}
            strokeLinecap="round"
            transform={`rotate(-90 ${size / 2} ${size / 2})`}
            style={{ filter: "drop-shadow(0 0 6px rgba(150,76,255,0.35))" }}
          />
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <p className="text-2xl font-bold heading">{Math.round(value)}%</p>
        </div>
      </div>
      <p className="mt-3 text-sm font-medium text-slate-600 dark:text-slate-300">
        {label}
      </p>
    </div>
  );
}

/** Horizontal dotted progress rows — "Positions" style */
export function DotMeter({
  rows,
  dots = 20,
}: {
  rows: { label: string; value: number; color: string }[];
  dots?: number;
}) {
  return (
    <div className="space-y-4">
      {rows.map((row) => {
        const filled = Math.round((Math.min(row.value, 100) / 100) * dots);
        return (
          <div key={row.label}>
            <div className="mb-1.5 flex items-center justify-between gap-2 text-xs">
              <span className="truncate font-medium text-slate-600 dark:text-slate-300">
                {row.label}
              </span>
              <span className="font-bold heading">{Math.round(row.value)}%</span>
            </div>
            <div className="flex flex-wrap gap-1">
              {Array.from({ length: dots }, (_, i) => (
                <span
                  key={i}
                  className="h-2 w-2 rounded-full"
                  style={{
                    background:
                      i < filled ? row.color : "rgba(148, 163, 184, 0.25)",
                  }}
                />
              ))}
            </div>
          </div>
        );
      })}
    </div>
  );
}

/** Grouped vertical bars — each series scaled independently so small metrics stay readable */
export function GroupedBars({
  groups,
  series,
  formatValue,
}: {
  groups: string[];
  series: { key: string; label: string; color: string; values: number[] }[];
  formatValue?: (value: number) => string;
}) {
  const chartH = 140;
  const maxByKey = Object.fromEntries(
    series.map((s) => [s.key, Math.max(...s.values, 1)])
  );
  return (
    <div className="w-full">
      <div className="mb-3 flex flex-wrap gap-3 text-[11px] text-slate-500">
        {series.map((s) => (
          <span key={s.key} className="flex items-center gap-1.5">
            <span
              className="h-2.5 w-2.5 rounded-sm"
              style={{ background: s.color }}
            />
            {s.label}
          </span>
        ))}
      </div>
      <div className="flex items-end justify-between gap-1.5 sm:gap-2">
        {groups.map((g, gi) => (
          <div
            key={g}
            className="flex min-w-0 flex-1 flex-col items-center"
          >
            <div
              className="flex w-full items-end justify-center gap-0.5"
              style={{ height: chartH }}
            >
              {series.map((s) => {
                const v = s.values[gi] ?? 0;
                const max = maxByKey[s.key] ?? 1;
                const h = Math.max(10, Math.round((v / max) * (chartH - 16)));
                const label = formatValue ? formatValue(v) : String(v);
                return (
                  <div
                    key={s.key}
                    className="flex w-[38%] max-w-[18px] flex-col items-center justify-end"
                    style={{ height: chartH }}
                    title={`${s.label}: ${label}`}
                  >
                    <span className="mb-0.5 text-[8px] font-semibold tabular-nums text-slate-500">
                      {label}
                    </span>
                    <div
                      className="w-full rounded-t-lg"
                      style={{
                        height: h,
                        background: `linear-gradient(180deg, ${s.color}, ${s.color}99)`,
                      }}
                    />
                  </div>
                );
              })}
            </div>
            <p className="mt-2 w-full truncate text-center text-[9px] font-medium text-slate-500">
              {g}
            </p>
          </div>
        ))}
      </div>
    </div>
  );
}

export function GaugeRing({
  value,
  label,
  target,
  color = "#9750FF",
}: {
  value: number;
  label: string;
  target: number;
  color?: string;
}) {
  const size = 120;
  const stroke = 10;
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const pct = Math.min(value, 100) / 100;
  const met = value >= target;

  return (
    <div className="flex flex-col items-center text-center">
      <div className="relative">
        <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke="currentColor"
            className="text-slate-100 dark:text-slate-800"
            strokeWidth={stroke}
          />
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke={met ? color : "#f59e0b"}
            strokeWidth={stroke}
            strokeDasharray={`${pct * c} ${c}`}
            strokeLinecap="round"
            transform={`rotate(-90 ${size / 2} ${size / 2})`}
          />
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <p className="text-xl font-bold heading">{value}%</p>
        </div>
      </div>
      <p className="mt-2 text-sm font-medium text-slate-700 dark:text-slate-200">
        {label}
      </p>
      <p className="text-[11px] text-slate-400">≥{target}%</p>
    </div>
  );
}

export function HorizontalBars({
  rows,
  formatValue,
}: {
  rows: { label: string; value: number; max: number; color: string }[];
  formatValue?: (value: number) => string;
}) {
  return (
    <div className="space-y-4">
      {rows.map((row) => (
        <div key={row.label}>
          <div className="mb-1.5 flex justify-between text-sm">
            <span className="text-slate-500">{row.label}</span>
            <span className="font-semibold text-slate-800 dark:text-slate-100">
              {formatValue ? formatValue(row.value) : row.value}
            </span>
          </div>
          <div className="h-3 overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
            <div
              className="h-full rounded-full transition-all"
              style={{
                width: `${(row.value / row.max) * 100}%`,
                background: row.color,
              }}
            />
          </div>
        </div>
      ))}
    </div>
  );
}

/** Vertical column chart — good for age bands / discrete categories */
export function VerticalBars({
  rows,
  formatValue,
}: {
  rows: {
    label: string;
    value: number;
    /** Optional display string above the bar (e.g. "6.5 hours") */
    display?: string;
    color?: string;
  }[];
  formatValue?: (value: number) => string;
}) {
  const max = Math.max(...rows.map((r) => r.value), 1);
  const palette = ["#6BCFF0", "#A1E1C3", "#964CFF", "#3D248F"];

  return (
    <div className="flex h-56 items-end justify-between gap-3 px-1 pt-6 sm:gap-4">
      {rows.map((row, i) => {
        const h = Math.max(8, (row.value / max) * 100);
        const color = row.color ?? palette[i % palette.length];
        const top =
          row.display ??
          (formatValue ? formatValue(row.value) : String(row.value));
        return (
          <div
            key={row.label}
            className="flex h-full min-w-0 flex-1 flex-col items-center justify-end"
          >
            <span className="mb-2 text-center text-sm font-bold heading">
              {top}
            </span>
            <div className="relative flex w-full max-w-[4.5rem] flex-1 items-end">
              <div
                className="w-full rounded-t-xl transition-all"
                style={{
                  height: `${h}%`,
                  background: `linear-gradient(180deg, ${color} 0%, ${color}cc 100%)`,
                }}
                title={`${row.label}: ${top}`}
              />
            </div>
            <p className="mt-2 w-full truncate text-center text-xs font-medium text-slate-500">
              {row.label}
            </p>
          </div>
        );
      })}
    </div>
  );
}

/**
 * Radar / spider chart — purple HUD style (clear grid + scale ticks + values).
 * Inspired by classic pentagon radar dashboards for multi-factor profiles.
 */
export function RadarChart({
  axes,
  max = 100,
  stroke = "#964CFF",
  fill = "rgba(150, 76, 255, 0.35)",
  formatValue,
}: {
  axes: { label: string; value: number }[];
  max?: number;
  stroke?: string;
  fill?: string;
  formatValue?: (value: number) => string;
}) {
  const size = 360;
  const cx = size / 2;
  const cy = size / 2 + 4;
  const radius = 112;
  const levels = 5;
  const n = axes.length || 1;

  const angleAt = (i: number) => -Math.PI / 2 + (i * 2 * Math.PI) / n;
  const pointAt = (i: number, r: number) => {
    const a = angleAt(i);
    return { x: cx + Math.cos(a) * r, y: cy + Math.sin(a) * r };
  };

  const gridPolygons = Array.from({ length: levels }, (_, li) => {
    const r = (radius * (li + 1)) / levels;
    return axes
      .map((_, i) => {
        const p = pointAt(i, r);
        return `${p.x},${p.y}`;
      })
      .join(" ");
  });

  const dataPoints = axes.map((axis, i) => {
    const r = (Math.min(axis.value, max) / max) * radius;
    return pointAt(i, r);
  });
  const dataPolygon = dataPoints.map((p) => `${p.x},${p.y}`).join(" ");

  const labelOffset = 36;
  const fmt = formatValue ?? ((v: number) => String(v));

  // Scale labels along the first axis (top → outward), like the reference "20"
  const scaleTicks = Array.from({ length: levels }, (_, li) => {
    const level = li + 1;
    const value = Math.round((max * level) / levels);
    const p = pointAt(0, (radius * level) / levels);
    return { value, x: p.x + 8, y: p.y + 3 };
  });

  return (
    <div className="flex w-full flex-col items-center">
      <svg
        viewBox={`0 0 ${size} ${size}`}
        className="h-80 w-full max-w-md"
        role="img"
      >
        <defs>
          <radialGradient id="radarGlow" cx="50%" cy="50%" r="55%">
            <stop offset="0%" stopColor="#964CFF" stopOpacity="0.18" />
            <stop offset="100%" stopColor="#964CFF" stopOpacity="0" />
          </radialGradient>
        </defs>

        <circle cx={cx} cy={cy} r={radius + 8} fill="url(#radarGlow)" />

        {gridPolygons.map((pts, i) => (
          <polygon
            key={i}
            points={pts}
            fill={i === levels - 1 ? "rgba(150, 76, 255, 0.04)" : "none"}
            stroke="#964CFF"
            strokeOpacity={0.28 + i * 0.08}
            strokeWidth={i === levels - 1 ? 1.6 : 1}
          />
        ))}

        {axes.map((_, i) => {
          const tip = pointAt(i, radius);
          return (
            <line
              key={`axis-${i}`}
              x1={cx}
              y1={cy}
              x2={tip.x}
              y2={tip.y}
              stroke="#964CFF"
              strokeOpacity="0.35"
              strokeWidth="1"
            />
          );
        })}

        {scaleTicks.map((tick) => (
          <text
            key={tick.value}
            x={tick.x}
            y={tick.y}
            className="fill-slate-400 dark:fill-slate-500"
            fontSize="9"
            fontWeight="600"
          >
            {tick.value}
          </text>
        ))}

        <polygon
          points={dataPolygon}
          fill={fill}
          stroke={stroke}
          strokeWidth="2.5"
          strokeLinejoin="round"
        />

        {dataPoints.map((p, i) => (
          <g key={`dot-${i}`}>
            <circle cx={p.x} cy={p.y} r="5" fill={stroke} fillOpacity="0.25" />
            <circle cx={p.x} cy={p.y} r="3.5" fill={stroke} />
            <circle cx={p.x} cy={p.y} r="1.5" fill="#fff" />
          </g>
        ))}

        {axes.map((axis, i) => {
          const tip = pointAt(i, radius + labelOffset);
          const a = angleAt(i);
          let anchor: "start" | "middle" | "end" = "middle";
          if (Math.cos(a) > 0.4) anchor = "start";
          if (Math.cos(a) < -0.4) anchor = "end";
          const dy = Math.sin(a) > 0.5 ? 6 : Math.sin(a) < -0.5 ? -2 : 4;

          return (
            <g key={`label-${i}`}>
              <text
                x={tip.x}
                y={tip.y + dy}
                textAnchor={anchor}
                className="fill-slate-700 dark:fill-slate-200"
                fontSize="11"
                fontWeight="600"
              >
                {axis.label}
              </text>
              <text
                x={tip.x}
                y={tip.y + dy + 13}
                textAnchor={anchor}
                fill={stroke}
                fontSize="11"
                fontWeight="700"
              >
                {fmt(axis.value)}
              </text>
            </g>
          );
        })}
      </svg>
    </div>
  );
}

function LegendDot({
  color,
  label,
  dashed,
}: {
  color: string;
  label: string;
  dashed?: boolean;
}) {
  return (
    <span className="flex items-center gap-1.5">
      <span
        className={`h-2.5 w-2.5 rounded-full ${color} ${dashed ? "ring-1 ring-offset-1" : ""}`}
      />
      {label}
    </span>
  );
}

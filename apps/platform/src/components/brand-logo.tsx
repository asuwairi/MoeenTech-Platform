"use client";

import Image from "next/image";

export function BrandAppIcon({
  size = 48,
  className = "",
}: {
  size?: number;
  className?: string;
}) {
  return (
    <Image
      src="/brand/app-icon.png"
      alt="معينتك"
      width={size}
      height={size}
      className={`rounded-2xl object-cover shadow-md shadow-brand-500/20 ${className}`}
      priority
    />
  );
}

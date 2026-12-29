/** @type {import('next').NextConfig} */
const nextConfig = {
  transpilePackages: ["@moeentech/shared"],
  skipTrailingSlashRedirect: true,
  images: {
    unoptimized: true,
  },
  async redirects() {
    return [
      { source: "/roadmap", destination: "/", permanent: false },
      { source: "/roadmap/:path*", destination: "/", permanent: false },
      { source: "/project", destination: "/", permanent: false },
      { source: "/project/:path*", destination: "/", permanent: false },
    ];
  },
  async headers() {
    return [
      {
        source: "/apps/:path*",
        headers: [
          { key: "Cache-Control", value: "no-store" },
        ],
      },
    ];
  },
};

module.exports = nextConfig;

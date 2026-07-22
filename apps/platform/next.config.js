/** @type {import('next').NextConfig} */
const nextConfig = {
  transpilePackages: ["@moeentech/shared"],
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
};

module.exports = nextConfig;

import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  typescript: {
    ignoreBuildErrors: false,
  },
  eslint: {
    ignoreDuringBuilds: false,
    dirs: ['src'], // Only lint src directory
  },
  // Ensure images and assets work with different hostnames
  images: {
    unoptimized: true,
  },
};

export default nextConfig;

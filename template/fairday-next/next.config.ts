import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  // STATIC_EXPORT=1 builds a folder of plain files in out/ for hosts without Node.js.
  output: process.env.STATIC_EXPORT ? 'export' : undefined,
  // The page only uses SVG drawings. Remove this line when you add photos and host on Vercel.
  images: { unoptimized: true },
  // Set BASE_PATH only when the site does not live at the root of its domain.
  basePath: process.env.BASE_PATH || undefined,
};

export default nextConfig;

/** Address of the site. Vercel sets VERCEL_PROJECT_PRODUCTION_URL by itself, other hosts need SITE_URL. */
export function getSiteUrl(): URL {
  const { SITE_URL, VERCEL_PROJECT_PRODUCTION_URL, BASE_PATH = '' } = process.env;
  const vercelUrl = VERCEL_PROJECT_PRODUCTION_URL && `https://${VERCEL_PROJECT_PRODUCTION_URL}`;
  return new URL(BASE_PATH, SITE_URL || vercelUrl || 'http://localhost:3000');
}

import type { Metadata, Viewport } from 'next';
import type { ReactNode } from 'react';
import { event } from '@/event.config';
import { getSiteUrl } from '@/lib/siteUrl';
import './globals.css';

export const metadata: Metadata = {
  metadataBase: getSiteUrl(),
  title: event.title,
  description: event.description,
  openGraph: { title: event.title, description: event.description, siteName: event.name, type: 'website' },
  twitter: { card: 'summary_large_image' },
};

export const viewport: Viewport = { themeColor: '#f3f7f6' };

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}

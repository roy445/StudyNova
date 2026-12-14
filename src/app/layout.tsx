import type { Metadata, Viewport } from "next";
import "./globals.css";
import Providers from "./providers";

export const metadata: Metadata = {
  title: {
    default: "StudyNova 高中英文題庫",
    template: "%s｜StudyNova 高中英文題庫",
  },
  description: "專為高中生打造的英文題庫與刷題練習",
  applicationName: "StudyNova",
  manifest: "/manifest.webmanifest",
  icons: {
    icon: [
      { url: "/favicon.ico", type: "image/x-icon", sizes: "32x32" },
      { url: "/icon-192.png", type: "image/png", sizes: "192x192" },
      { url: "/icon-512.png", type: "image/png", sizes: "512x512" },
    ],
    apple: [{ url: "/apple-touch-icon.png?v=sn-logo-2026-12-15", type: "image/png", sizes: "180x180" }],
  },
  appleWebApp: { capable: true, title: "StudyNova", statusBarStyle: "black-translucent" },
  openGraph: {
    title: "StudyNova 高中英文題庫",
    description: "專為高中生打造的英文題庫與刷題練習",
    type: "website",
    images: [{ url: "/brand/studynova-og.png", width: 1200, height: 630, alt: "StudyNova 高中英文題庫" }],
  },
  twitter: {
    card: "summary_large_image",
    title: "StudyNova 高中英文題庫",
    description: "專為高中生打造的英文題庫與刷題練習",
    images: ["/brand/studynova-og.png"],
  },
  robots: { index: true, follow: true },
};

export const viewport: Viewport = {
  themeColor: "#FFFFFF",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="zh-Hant-TW" suppressHydrationWarning>
      <head>
        <script
          dangerouslySetInnerHTML={{
            __html: `(function(){try{var t=localStorage.getItem('sn-theme');document.documentElement.dataset.theme=t||'light';var m=localStorage.getItem('sn-motion');if(m)document.documentElement.dataset.motion=m;}catch(e){}})();`,
          }}
        />
      </head>
      <body className="antialiased">
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}

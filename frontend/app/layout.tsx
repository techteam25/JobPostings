import { ReactNode } from "react";
import { cn } from "@/lib/utils";

import type { Metadata } from "next";

import Script from "next/script";
import { Montserrat, Poppins } from "next/font/google";

import Providers from "@/providers";
import { WebVitalsReporter } from "@/components/common/WebVitalsReporter";

import { Toaster } from "@/components/ui/sonner";
import "./globals.css";

const poppins = Poppins({
  subsets: ["latin"],
  weight: ["400", "500", "700", "900"],
  variable: "--font-poppins",
});

const montserrat = Montserrat({
  subsets: ["latin"],
  weight: ["400", "500", "700", "900"],
  variable: "--font-montserrat",
});

export const metadata: Metadata = {
  title: {
    template: "%s | getINvolved",
    absolute: "getINvolved - Helping Missions Find Talent",
  },
  description: "getINvolved - Connecting Missions with Passionate Volunteers",
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html
      lang="en"
      className={cn(poppins.variable, montserrat.variable)}
      suppressHydrationWarning
    >
      <body className="bg-background min-h-screen">
        <Providers>{children}</Providers>
        <WebVitalsReporter />
        <Toaster position="bottom-right" />
        <Script
          src="https://bugpin.ttapps.org/widget.js"
          data-api-key="proj_7e2aa150116743fab600a8ea3e356153"
          strategy="afterInteractive"
        />
      </body>
    </html>
  );
}

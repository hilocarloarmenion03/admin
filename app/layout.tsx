import type { Metadata } from "next";
import "./globals.css";

import "./workspace-quality.css";
export const metadata: Metadata = {
 title: "Loxada | Loxada Headquarters",
 description: "Loxada Headquarters staff area",
 robots: { index: false, follow: false },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
 return <html lang="en"><body>{children}</body></html>;
}

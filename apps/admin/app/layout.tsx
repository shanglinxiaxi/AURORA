import type { Metadata } from "next";
export const metadata: Metadata = {
  title: "AURORA Admin",
  description: "AURORA development administration console",
};
export default function RootLayout({children}:{children:React.ReactNode}) {
  return <html lang="en"><body style={{margin:0,background:"#f8fafc",color:"#0f172a"}}>{children}</body></html>;
}

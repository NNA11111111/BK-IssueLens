import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "BK-IssueLens",
  description: "Báo hỏng thiết bị phòng học, Trường Đại học Bách khoa, Đại học Đà Nẵng",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="vi">
      <body>{children}</body>
    </html>
  );
}

import { ReportForm } from "./report-form";

export const metadata = { title: "Báo lỗi mới · BK-IssueLens" };

export default async function ReportPage({ params }: PageProps<"/r/[code]/bao">) {
  return <ReportForm code={(await params).code} />;
}

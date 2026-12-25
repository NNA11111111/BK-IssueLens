import { SentView } from "./sent-view";

export const metadata = { title: "Đã gửi phiếu · BK-IssueLens" };

export default async function SentPage({ params }: PageProps<"/p/[code]/da-gui">) {
  return <SentView code={(await params).code} />;
}

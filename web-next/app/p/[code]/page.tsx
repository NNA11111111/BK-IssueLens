import { TrackingView } from "./tracking-view";

export async function generateMetadata({ params }: PageProps<"/p/[code]">) {
  return { title: `Phiếu ${(await params).code} · BK-IssueLens` };
}

export default async function TrackingPage({ params }: PageProps<"/p/[code]">) {
  return <TrackingView code={(await params).code} />;
}

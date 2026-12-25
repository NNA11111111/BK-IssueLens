import type { Metadata } from "next";
import { HotSpots } from "./hot-spots";

export const metadata: Metadata = { title: "Điểm nóng · BK-IssueLens" };

export default function HotSpotsPage() {
  return <HotSpots />;
}

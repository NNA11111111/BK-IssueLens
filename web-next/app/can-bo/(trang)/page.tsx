import type { Metadata } from "next";
import { Queue } from "./queue";

export const metadata: Metadata = { title: "Hàng đợi · BK-IssueLens" };

export default function QueuePage() {
  return <Queue />;
}

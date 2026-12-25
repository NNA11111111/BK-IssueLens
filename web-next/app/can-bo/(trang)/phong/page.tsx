import type { Metadata } from "next";
import { Rooms } from "./rooms";

export const metadata: Metadata = { title: "Phòng và mã QR · BK-IssueLens" };

export default function RoomsPage() {
  return <Rooms />;
}

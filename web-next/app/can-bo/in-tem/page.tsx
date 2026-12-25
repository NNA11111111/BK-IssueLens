import type { Metadata } from "next";
import { LabelSheets } from "./label-sheets";

export const metadata: Metadata = { title: "In tem phòng · BK-IssueLens" };

export default function LabelSheetsPage() {
  return <LabelSheets />;
}

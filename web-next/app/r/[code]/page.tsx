import { RoomView } from "./room-view";

export async function generateMetadata({ params }: PageProps<"/r/[code]">) {
  return { title: `Phòng ${(await params).code} · BK-IssueLens` };
}

export default async function RoomPage({ params }: PageProps<"/r/[code]">) {
  return <RoomView code={(await params).code} />;
}

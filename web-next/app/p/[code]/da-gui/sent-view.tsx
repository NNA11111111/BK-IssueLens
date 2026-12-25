"use client";

import Link from "next/link";
import { CopyButton } from "@/app/ui/copy-button";
import { HeroHeader } from "@/app/ui/headers";
import { MessagePage } from "@/app/ui/message-page";
import ui from "@/app/ui/ui.module.css";
import { type Ticket, useApi } from "@/lib/api";
import { riskOf } from "@/lib/catalog";
import { time } from "@/lib/text";
import styles from "./sent.module.css";

const warnings = {
  fire: "Có dấu hiệu cháy. Nhớ báo giảng viên hoặc bảo vệ, đừng để ai dùng thiết bị này.",
  shock: "Có nguy cơ điện giật. Nhớ báo giảng viên hoặc bảo vệ, đừng để ai lại gần.",
};

const queueNotes = {
  fire: "Phiếu có dấu hiệu cháy được đưa lên đầu hàng đợi.",
  shock: "Phiếu có nguy cơ điện giật được đưa lên đầu hàng đợi.",
};

export function SentView({ code }: { code: string }) {
  const { data: ticket, error } = useApi<Ticket>(
    `/tickets/${encodeURIComponent(code)}/status`,
  );

  if (error) return <MessagePage title="Phiếu" message={error.message} />;
  if (!ticket) return <MessagePage title="Phiếu" />;

  const risk = riskOf(ticket.device, ticket.symptom);
  const steps = [
    [
      "Cán bộ xem phiếu",
      risk ? queueNotes[risk] : "Cán bộ xếp mức ưu tiên và chuyển cho đúng tổ.",
    ],
    ["Tổ kỹ thuật đến sửa", "Bạn thấy tiến độ ở trang theo dõi."],
    ["Phiếu được đóng", "Trang theo dõi hiện giờ sửa xong và vật tư đã thay."],
  ];

  return (
    <div className={ui.page}>
      <HeroHeader
        trailing={`Phòng ${ticket.roomCode}`}
        title="Đã gửi phiếu"
        subtitle={`${ticket.name}, gửi lúc ${time(ticket.reportedAt)}`}
      />
      <main className={ui.main}>
        {risk && (
          <p role="alert" className={ui.danger}>
            {warnings[risk]}
          </p>
        )}
        <section className={ui.card}>
          <p className={ui.small}>Mã phiếu của bạn</p>
          <strong className={styles.code}>{ticket.code}</strong>
          <CopyButton label="Sao chép mã" text={() => ticket.code} />
        </section>
        <h2 className={ui.heading}>Tiếp theo</h2>
        <ol className={styles.steps}>
          {steps.map(([title, body], index) => (
            <li key={title}>
              <span>{index + 1}</span>
              <div>
                <strong>{title}</strong>
                <p className={ui.small}>{body}</p>
              </div>
            </li>
          ))}
        </ol>
      </main>
      <footer className={ui.footer}>
        <Link href={`/p/${ticket.code}`} className={ui.primary}>
          Theo dõi phiếu
        </Link>
        <Link href={`/r/${ticket.roomCode}`} className={ui.link}>
          Về trang phòng {ticket.roomCode}
        </Link>
      </footer>
    </div>
  );
}

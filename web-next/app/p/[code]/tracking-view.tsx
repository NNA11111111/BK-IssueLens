"use client";

import Link from "next/link";
import { CopyButton } from "@/app/ui/copy-button";
import { HeroHeader } from "@/app/ui/headers";
import { Icon, icons } from "@/app/ui/icons";
import { MessagePage } from "@/app/ui/message-page";
import ui from "@/app/ui/ui.module.css";
import { type Ticket, useApi } from "@/lib/api";
import {
  dateTime,
  priorityLabel,
  relative,
  statusLabel,
  usedPartsLabel,
} from "@/lib/text";
import styles from "./tracking.module.css";

type Step = {
  title: string;
  detail: string;
  state: "done" | "current" | "upcoming";
};

function stepsOf(ticket: Ticket): Step[] {
  const { status, team, assignedAt, startedAt, closedAt } = ticket;
  const received: Step = {
    title: "Đã nhận phiếu",
    detail: dateTime(ticket.reportedAt),
    state: "done",
  };
  if (status === "dropped") {
    return [
      received,
      {
        title: "Cán bộ không xử lý phiếu này",
        detail: `Lý do: ${ticket.dropReason}`,
        state: "current",
      },
    ];
  }
  const review: Step =
    status === "waiting"
      ? {
          title: "Chờ cán bộ xem phiếu",
          detail: "Phiếu sẽ được chuyển cho tổ phụ trách",
          state: "current",
        }
      : {
          title: `Cán bộ đã xác nhận mức ${priorityLabel[ticket.priority]}`,
          detail: `${assignedAt ? `${dateTime(assignedAt)}, ` : ""}chuyển Tổ ${team}`,
          state: "done",
        };
  const repair: Step = {
    waiting: {
      title: "Sửa chữa",
      detail: "Bắt đầu sau khi có tổ nhận",
      state: "upcoming" as const,
    },
    assigned: {
      title: "Chờ kỹ thuật viên nhận",
      detail: `Tổ ${team} đã có phiếu này`,
      state: "current" as const,
    },
    doing: {
      title: "Kỹ thuật viên đang sửa",
      detail: startedAt ? `Bắt đầu ${dateTime(startedAt)}` : `Tổ ${team}`,
      state: "current" as const,
    },
    paused: {
      title: "Tạm dừng sửa",
      detail: `Lý do: ${ticket.pauseReason}`,
      state: "current" as const,
    },
    done: {
      title: "Kỹ thuật viên đã sửa",
      detail: startedAt ? `Bắt đầu ${dateTime(startedAt)}` : `Tổ ${team}`,
      state: "done" as const,
    },
  }[status];
  const finished: Step =
    status === "done"
      ? {
          title: "Sửa xong",
          detail: `${dateTime(closedAt!)}. ${usedPartsLabel(ticket.usedParts)}`,
          state: "done",
        }
      : {
          title: "Sửa xong",
          detail: "Phiếu đóng khi tổ kỹ thuật sửa xong",
          state: "upcoming",
        };
  return [received, review, repair, finished];
}

export function TrackingView({ code }: { code: string }) {
  const { data: ticket, error } = useApi<Ticket>(
    `/tickets/${encodeURIComponent(code)}/status`,
  );

  if (error) return <MessagePage title="Phiếu" message={error.message} />;
  if (!ticket) return <MessagePage title="Phiếu" />;

  return (
    <div className={ui.page}>
      <HeroHeader
        leading={`Phiếu ${ticket.code}`}
        trailing={`Gửi ${relative(ticket.reportedAt)}`}
        title={statusLabel(ticket)}
        subtitle={`${ticket.name}, phòng ${ticket.roomCode}`}
      />
      <main className={ui.main}>
        <ol>
          {stepsOf(ticket).map((step) => (
            <li
              key={step.title}
              className={`${styles.step} ${styles[step.state]}`}
              aria-current={step.state === "current" ? "step" : undefined}
            >
              <span className={styles.dot}>
                {step.state === "done" && <Icon path={icons.check} size={16} stroke={3} />}
              </span>
              <div>
                <strong>{step.title}</strong>
                <p className={ui.small}>{step.detail}</p>
              </div>
            </li>
          ))}
        </ol>
        <section className={ui.card}>
          <div>
            <h2 className={ui.heading}>Xem lại phiếu này</h2>
            <p className={ui.small}>Lưu đường dẫn để theo dõi tiến độ, không cần tài khoản.</p>
          </div>
          <CopyButton
            label="Sao chép đường dẫn"
            text={() => `${location.origin}/p/${ticket.code}`}
          />
        </section>
      </main>
      <footer className={ui.footer}>
        <Link href={`/r/${ticket.roomCode}`} className={ui.link}>
          Về phòng {ticket.roomCode}
        </Link>
      </footer>
    </div>
  );
}

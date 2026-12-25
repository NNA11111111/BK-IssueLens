"use client";

import Link from "next/link";
import { useState } from "react";
import { Icon, icons } from "@/app/ui/icons";
import { MessagePage } from "@/app/ui/message-page";
import ui from "@/app/ui/ui.module.css";
import { api, ApiError, type Room, type Ticket, useApi } from "@/lib/api";
import { devices } from "@/lib/catalog";
import { relative, roomStatusLabel } from "@/lib/text";
import styles from "./room.module.css";

export function RoomView({ code }: { code: string }) {
  const { data: room, error, setData } = useApi<Room>(`/rooms/${encodeURIComponent(code)}`);

  if (error) {
    return (
      <MessagePage
        title="Trang phòng"
        message={
          error.status === 404 ? "Chưa có phòng này trong đợt thí điểm." : error.message
        }
      />
    );
  }
  if (!room) return <MessagePage title="Trang phòng" />;

  function replace(changed: Ticket) {
    setData({
      ...room!,
      tickets: room!.tickets.map((t) => (t.code === changed.code ? changed : t)),
    });
  }

  const empty = room.tickets.length === 0;
  return (
    <div className={ui.page}>
      <header className={ui.hero}>
        <div className={ui.width}>
          <div className={ui.heroTop}>BK-IssueLens</div>
          <h1 className={styles.code}>{room.code}</h1>
          <p>
            Khu {room.block}, tầng {room.floor}, {room.kind}
          </p>
        </div>
      </header>
      {empty ? (
        <main className={`${ui.main} ${ui.centered}`}>
          <span className={styles.check}>
            <Icon path={icons.check} size={44} stroke={2.6} />
          </span>
          <h2 className={styles.emptyTitle}>Phòng này chưa có lỗi nào</h2>
          <p className={ui.muted}>Thấy thiết bị hỏng? Báo ngay, chỉ mất vài giây.</p>
        </main>
      ) : (
        <main className={ui.main}>
          <div>
            <h2 className={styles.listTitle}>Lỗi đang chờ sửa</h2>
            <p className={ui.small}>Bấm xác nhận nếu bạn gặp đúng lỗi này.</p>
          </div>
          {room.tickets.map((ticket) => (
            <IssueCard key={ticket.code} ticket={ticket} onChange={replace} />
          ))}
        </main>
      )}
      <footer className={ui.footer}>
        <Link href={`/r/${room.code}/bao`} className={ui.primary}>
          <Icon path={icons.plus} size={22} stroke={2.4} />
          {empty ? "Báo lỗi" : "Báo lỗi khác"}
        </Link>
        <Link href="/du-lieu" className={ui.link}>
          Dữ liệu của bạn được dùng thế nào?
        </Link>
      </footer>
    </div>
  );
}

function IssueCard({
  ticket,
  onChange,
}: {
  ticket: Ticket;
  onChange: (ticket: Ticket) => void;
}) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string>();
  const confirmed = ticket.confirmedByMe;

  async function toggle() {
    setBusy(true);
    setError(undefined);
    try {
      onChange(
        await api<Ticket>(`/tickets/${ticket.code}/confirm`, {
          method: confirmed ? "DELETE" : "POST",
        }),
      );
    } catch (reason) {
      setError((reason as ApiError).message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <article className={ui.card}>
      <div className={styles.issue}>
        <span className={styles.icon}>
          <Icon path={devices[ticket.device].icon} size={28} stroke={1.8} />
        </span>
        <div>
          <h3 className={ui.heading}>{ticket.name}</h3>
          <p className={ui.small}>Báo {relative(ticket.reportedAt)}</p>
          <p className={styles.status}>{roomStatusLabel(ticket)}</p>
        </div>
      </div>
      {ticket.mine ? (
        <Link href={`/p/${ticket.code}`} className={ui.secondary}>
          Theo dõi phiếu của bạn
        </Link>
      ) : (
        <button
          type="button"
          aria-pressed={confirmed}
          disabled={busy}
          className={ui.secondary}
          onClick={toggle}
        >
          {confirmed
            ? `Đã xác nhận, ${ticket.confirmCount} người`
            : `Tôi cũng gặp (${ticket.confirmCount} người)`}
        </button>
      )}
      {error && (
        <p role="alert" className={ui.danger}>
          {error}
        </p>
      )}
    </article>
  );
}

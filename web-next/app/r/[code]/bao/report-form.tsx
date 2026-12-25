"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { CompactHeader } from "@/app/ui/headers";
import { Icon } from "@/app/ui/icons";
import { MessagePage } from "@/app/ui/message-page";
import ui from "@/app/ui/ui.module.css";
import { api, ApiError, type Room, type Ticket, useApi } from "@/lib/api";
import { devices, riskOf } from "@/lib/catalog";
import { relative, roomStatusLabel } from "@/lib/text";
import styles from "./report.module.css";

export function ReportForm({ code }: { code: string }) {
  const router = useRouter();
  const { data: room, error, setData } = useApi<Room>(`/rooms/${encodeURIComponent(code)}`);
  const [device, setDevice] = useState("electric");
  const [symptom, setSymptom] = useState<string>();
  const [note, setNote] = useState("");
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<string>();

  if (error) {
    return (
      <MessagePage
        title="Báo lỗi mới"
        message={
          error.status === 404 ? "Chưa có phòng này trong đợt thí điểm." : error.message
        }
      />
    );
  }
  if (!room) return <MessagePage title="Báo lỗi mới" />;

  const duplicate = room.tickets.find((t) => t.device === device && t.symptom === symptom);

  function remember(ticket: Ticket) {
    setData({
      ...room!,
      tickets: [...room!.tickets.filter((t) => t.code !== ticket.code), ticket],
    });
  }

  async function run(action: () => Promise<void>) {
    setBusy(true);
    setFailure(undefined);
    try {
      await action();
    } catch (reason) {
      setFailure((reason as ApiError).message);
    } finally {
      setBusy(false);
    }
  }

  const send = () =>
    run(async () => {
      const body = new FormData();
      body.set("roomCode", room.code);
      body.set("device", device);
      body.set("symptom", symptom!);
      body.set("note", note);
      const sent = await api<{ duplicate: boolean; ticket: Ticket }>("/tickets", {
        method: "POST",
        body,
      });
      if (sent.duplicate) remember(sent.ticket);
      else router.replace(`/p/${sent.ticket.code}/da-gui`);
    });

  const confirm = (ticket: Ticket) =>
    run(async () =>
      remember(await api<Ticket>(`/tickets/${ticket.code}/confirm`, { method: "POST" })),
    );

  return (
    <div className={ui.page}>
      <CompactHeader
        title="Báo lỗi mới"
        back={`/r/${room.code}`}
        trailing={<strong>{room.code}</strong>}
      />
      <main className={ui.main}>
        <section className={styles.section}>
          <h2>Thiết bị nào hỏng?</h2>
          <div className={styles.devices}>
            {Object.entries(devices).map(([key, item]) => (
              <button
                key={key}
                type="button"
                aria-pressed={key === device}
                className={`${styles.tile} ${styles.device}`}
                onClick={() => {
                  setDevice(key);
                  setSymptom(undefined);
                }}
              >
                <Icon path={item.icon} size={28} stroke={1.8} />
                {item.label}
              </button>
            ))}
          </div>
        </section>
        <section className={styles.section}>
          <h2>Bị làm sao?</h2>
          <div className={styles.symptoms}>
            {devices[device].symptoms.map(({ label }) => (
              <button
                key={label}
                type="button"
                aria-pressed={label === symptom}
                className={styles.tile}
                onClick={() => setSymptom(label)}
              >
                {label}
              </button>
            ))}
          </div>
          {symptom && riskOf(device, symptom) && (
            <p role="alert" className={ui.danger}>
              Đừng chạm vào thiết bị. Báo ngay giảng viên hoặc bảo vệ, rồi gửi phiếu này.
            </p>
          )}
        </section>
        {duplicate ? (
          <DuplicateCard ticket={duplicate} />
        ) : (
          <label className={ui.field}>
            Ghi chú (không bắt buộc)
            <textarea
              rows={2}
              maxLength={120}
              value={note}
              onChange={(event) => setNote(event.target.value)}
              placeholder="Ví dụ: ổ cắm cạnh bàn giảng viên"
            />
          </label>
        )}
        {failure && (
          <p role="alert" className={ui.danger}>
            {failure}
          </p>
        )}
      </main>
      <footer className={ui.footer}>
        {!duplicate ? (
          <button
            type="button"
            className={ui.primary}
            disabled={!symptom || busy}
            onClick={send}
          >
            {!symptom ? "Chọn triệu chứng để gửi" : busy ? "Đang gửi…" : "Gửi phiếu"}
          </button>
        ) : duplicate.confirmedByMe ? (
          <Link href={`/r/${room.code}`} className={ui.primary}>
            Về trang phòng
          </Link>
        ) : (
          <button
            type="button"
            className={ui.primary}
            disabled={busy}
            onClick={() => confirm(duplicate)}
          >
            Tôi cũng gặp
          </button>
        )}
      </footer>
    </div>
  );
}

function DuplicateCard({ ticket }: { ticket: Ticket }) {
  return (
    <section className={ui.card}>
      <h2 className={ui.heading}>Lỗi này đã có người báo</h2>
      <p className={ui.muted}>
        {ticket.name}, báo {relative(ticket.reportedAt)}, {ticket.confirmCount} người xác
        nhận. {roomStatusLabel(ticket)}.
      </p>
      {ticket.mine ? (
        <p className={styles.done}>Đây là phiếu bạn đã gửi. Bạn không cần gửi lại.</p>
      ) : ticket.confirmedByMe ? (
        <p role="status" className={styles.done}>
          Đã thêm xác nhận của bạn.
        </p>
      ) : (
        <p className={ui.muted}>
          Bấm &quot;Tôi cũng gặp&quot; để thêm một lượt xác nhận. Bạn không cần gửi phiếu mới.
        </p>
      )}
    </section>
  );
}

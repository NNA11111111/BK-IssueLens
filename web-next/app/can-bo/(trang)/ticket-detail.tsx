"use client";

import Image from "next/image";
import { useState } from "react";
import ui from "@/app/ui/ui.module.css";
import {
  type Change,
  dropReasons,
  type Reading,
  type StaffTicket,
  teamFor,
  teams,
} from "@/lib/staff";
import { priorityLabel, usedPartsLabel } from "@/lib/text";
import { PriorityPicker } from "./priority";
import styles from "./queue.module.css";

type Props = {
  ticket: StaffTicket;
  busy: boolean;
  onChange: (code: string, change: Change, message: string) => void;
};

function statusText(ticket: StaffTicket) {
  return {
    waiting: "Chờ giao việc",
    assigned: `Đã giao Tổ ${ticket.team}, chờ nhận`,
    doing: `Tổ ${ticket.team} đang sửa`,
    paused: `Tổ ${ticket.team} tạm dừng: ${ticket.pauseReason}`,
    done: "Đã sửa xong",
    dropped: `Đã bỏ: ${ticket.dropReason}`,
  }[ticket.status];
}

export function TicketDetail({ ticket, busy, onChange }: Props) {
  const { code, status } = ticket;
  const [menu, setMenu] = useState<"team" | "drop">();
  const [picked, setPicked] = useState<string>();
  const team = picked ?? teamFor(ticket);
  const waiting = status === "waiting";
  const active = ["assigned", "doing", "paused"].includes(status);

  function assign(name: string) {
    onChange(code, { action: "assign", team: name }, `Đã giao ${code} cho Tổ ${name}`);
  }

  function pickTeam(name: string) {
    setMenu(undefined);
    if (waiting) setPicked(name);
    else assign(name);
  }

  return (
    <>
      <div className={styles.heading}>
        <div>
          <span>
            Phiếu {code}, {ticket.confirmCount} người xác nhận
          </span>
          <h2>
            {ticket.roomCode}: {ticket.name}
          </h2>
          <span>
            Khu {ticket.block}, tầng {ticket.floor}, {ticket.roomKind.toLowerCase()}
          </span>
        </div>
        <strong>{statusText(ticket)}</strong>
      </div>

      <div className={styles.evidence}>
        <Photos ticket={ticket} />
        <div className={styles.reading}>
          {ticket.note && (
            <section>
              <h3>Người báo ghi</h3>
              <p>{ticket.note}</p>
            </section>
          )}
          <AiReading reading={ticket.ai} />
          {status === "done" && (
            <section>
              <h3>Vật tư đã thay</h3>
              <p>{usedPartsLabel(ticket.usedParts)}</p>
              {ticket.closeNote && <p>{ticket.closeNote}</p>}
            </section>
          )}
        </div>
      </div>

      {(waiting || active) && (
        <PriorityPicker
          ticket={ticket}
          busy={busy}
          onPick={(priority) =>
            onChange(
              code,
              { action: "setPriority", priority },
              `Đã đặt mức ${priorityLabel[priority]} cho ${code}`,
            )
          }
        />
      )}

      {menu === "team" && (
        <Choices title="Chọn tổ xử lý" options={teams} picked={team} busy={busy} onPick={pickTeam} />
      )}
      {menu === "drop" && (
        <Choices
          title="Vì sao bỏ phiếu này?"
          options={dropReasons}
          busy={busy}
          onPick={(reason) => onChange(code, { action: "drop", reason }, `Đã bỏ ${code}`)}
        />
      )}

      <div className={styles.actions}>
        {waiting && (
          <button
            type="button"
            className={ui.primary}
            disabled={busy}
            onClick={() => (team ? assign(team) : setMenu("team"))}
          >
            {team ? `Giao Tổ ${team}` : "Chọn tổ để giao"}
          </button>
        )}
        {(waiting || active) && (
          <button
            type="button"
            className={ui.secondary}
            aria-expanded={menu === "team"}
            onClick={() => setMenu(menu === "team" ? undefined : "team")}
          >
            Chuyển tổ khác
          </button>
        )}
        {waiting && (
          <button
            type="button"
            className={ui.secondary}
            aria-expanded={menu === "drop"}
            onClick={() => setMenu(menu === "drop" ? undefined : "drop")}
          >
            Bỏ phiếu
          </button>
        )}
        {status === "done" && (
          <button
            type="button"
            className={ui.secondary}
            disabled={busy}
            onClick={() => onChange(code, { action: "reopen" }, `${code} đã về mục Chờ giao`)}
          >
            Mở lại phiếu
          </button>
        )}
        {status === "dropped" && (
          <button
            type="button"
            className={ui.secondary}
            disabled={busy}
            onClick={() => onChange(code, { action: "restore" }, `${code} đã về mục Chờ giao`)}
          >
            Khôi phục phiếu
          </button>
        )}
      </div>
    </>
  );
}

function Photos({ ticket }: { ticket: StaffTicket }) {
  const base = `/api/tickets/${ticket.code}`;
  const photos = [
    ticket.hasPhoto && { src: `${base}/photo`, label: "Ảnh hiện trường do người báo gửi" },
    ticket.hasAfterPhoto && {
      src: `${base}/after-photo?${ticket.closedAt}`,
      label: "Ảnh sau khi sửa",
    },
  ].filter((photo) => photo !== false);

  if (photos.length === 0) {
    return <p className={styles.noPhoto}>Người báo không gửi ảnh.</p>;
  }
  return (
    <div className={styles.photos}>
      {photos.map(({ src, label }) => (
        <figure key={label}>
          <a href={src} target="_blank" aria-label={`Mở lớn: ${label}`}>
            <Image src={src} alt={label} width={640} height={480} unoptimized />
          </a>
          <figcaption>{label}</figcaption>
        </figure>
      ))}
    </div>
  );
}

function AiReading({ reading }: { reading: Reading | null }) {
  if (!reading) {
    return (
      <section>
        <h3>AI đọc từ ảnh</h3>
        <p>Chưa có gợi ý cho phiếu này.</p>
      </section>
    );
  }
  return (
    <>
      <section>
        <h3>AI đọc từ ảnh</h3>
        <p>{reading.summary}</p>
      </section>
      {reading.bring.length > 0 && (
        <section>
          <h3>Nên mang theo</h3>
          <ul>
            {reading.bring.map((item) => (
              <li key={item}>{item}</li>
            ))}
          </ul>
        </section>
      )}
      <p className={ui.small}>
        AI gợi ý mức {priorityLabel[reading.priority]}. Đây là gợi ý, cán bộ quyết định mức ưu
        tiên cuối cùng.
      </p>
    </>
  );
}

function Choices({
  title,
  options,
  picked,
  busy,
  onPick,
}: {
  title: string;
  options: string[];
  picked?: string;
  busy: boolean;
  onPick: (option: string) => void;
}) {
  return (
    <section className={styles.choices}>
      <h3>{title}</h3>
      <div>
        {options.map((option) => (
          <button
            key={option}
            type="button"
            disabled={busy}
            aria-pressed={option === picked}
            onClick={() => onPick(option)}
          >
            {option}
          </button>
        ))}
      </div>
    </section>
  );
}

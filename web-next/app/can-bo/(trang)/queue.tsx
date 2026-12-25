"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import ui from "@/app/ui/ui.module.css";
import type { ApiError, Status } from "@/lib/api";
import {
  type Change,
  sendJson,
  type StaffTicket,
  teamFor,
  teams,
  useStaffApi,
} from "@/lib/staff";
import { relative } from "@/lib/text";
import { PriorityBadge } from "./priority";
import styles from "./queue.module.css";
import staff from "./staff.module.css";
import { TicketDetail } from "./ticket-detail";

const REFRESH_MS = 15_000;
const ALL = "Tất cả";

const tabs: { label: string; title: string; statuses: Status[] }[] = [
  { label: "Chờ giao", title: "phiếu chờ giao", statuses: ["waiting"] },
  {
    label: "Đang xử lý",
    title: "phiếu đang xử lý",
    statuses: ["assigned", "doing", "paused"],
  },
  { label: "Đã xong", title: "phiếu đã xong", statuses: ["done"] },
  { label: "Đã bỏ", title: "phiếu đã bỏ", statuses: ["dropped"] },
];

type Toast = { message: string; undoCode?: string };

function meta(ticket: StaffTicket) {
  const when = ticket.closedAt && ticket.status === "done"
    ? `Xong ${relative(ticket.closedAt)}`
    : `Báo ${relative(ticket.reportedAt)}`;
  return `${ticket.reopened ? "Được mở lại. " : ""}${when}, ${ticket.confirmCount} người xác nhận`;
}

export function Queue() {
  const staffApi = useStaffApi();
  const [tickets, setTickets] = useState<StaffTicket[]>();
  const [offline, setOffline] = useState("");
  const [tab, setTab] = useState(tabs[0]);
  const [team, setTeam] = useState(ALL);
  const [selected, setSelected] = useState("");
  const [toast, setToast] = useState<Toast>();
  const [busy, setBusy] = useState(false);
  const latest = useRef(0);

  const refresh = useCallback(async () => {
    const request = ++latest.current;
    try {
      const list = await staffApi<StaffTicket[]>("/admin/tickets");
      if (request !== latest.current) return;
      setTickets(list);
      setOffline("");
    } catch (error) {
      if (request === latest.current) setOffline((error as ApiError).message);
    }
  }, [staffApi]);

  useEffect(() => {
    const first = setTimeout(refresh);
    const timer = setInterval(refresh, REFRESH_MS);
    return () => {
      clearTimeout(first);
      clearInterval(timer);
    };
  }, [refresh]);

  const inTab = (tickets ?? []).filter((t) => tab.statuses.includes(t.status));
  const shown = inTab.filter((t) => team === ALL || teamFor(t) === team);
  const current = shown.find((t) => t.code === selected) ?? shown[0];

  async function change(code: string, body: Change, message: string) {
    setBusy(true);
    try {
      const updated = await staffApi<StaffTicket>(
        `/admin/tickets/${code}`,
        sendJson("PATCH", body),
      );
      setTickets((list) => list?.map((t) => (t.code === code ? updated : t)));
      setToast({ message, undoCode: body.action === "undo" ? undefined : code });
      if (body.action === "undo") {
        setTab(tabs.find((t) => t.statuses.includes(updated.status))!);
        setTeam(ALL);
        setSelected(code);
      }
    } catch (error) {
      setToast({ message: (error as ApiError).message });
    }
    setBusy(false);
    refresh();
  }

  return (
    <div className={styles.columns}>
      <section className={styles.list}>
        <h1 className={staff.title}>
          {tickets ? `${shown.length} ${tab.title}` : "Đang tải phiếu"}
        </h1>
        {offline && (
          <p role="alert" className={ui.danger}>
            {offline}
          </p>
        )}
        <div className={styles.tabs}>
          {tabs.map((item) => (
            <button
              key={item.label}
              type="button"
              aria-pressed={item === tab}
              onClick={() => {
                setTab(item);
                setToast(undefined);
              }}
            >
              {item.label} ({tickets?.filter((t) => item.statuses.includes(t.status)).length ?? 0})
            </button>
          ))}
        </div>
        <div className={staff.pills}>
          {[ALL, ...teams].map((name) => (
            <button
              key={name}
              type="button"
              aria-pressed={name === team}
              onClick={() => setTeam(name)}
            >
              {name}
            </button>
          ))}
        </div>
        <ul className={styles.rows}>
          {shown.map((ticket) => (
            <li key={ticket.code}>
              <button
                type="button"
                aria-pressed={ticket === current}
                onClick={() => setSelected(ticket.code)}
              >
                <strong>{ticket.roomCode}</strong>
                <span>
                  <b>{ticket.name}</b>
                  <small>{meta(ticket)}</small>
                </span>
                <PriorityBadge priority={ticket.priority} />
              </button>
            </li>
          ))}
        </ul>
        {tickets && !current && (
          <p className={staff.empty}>Không có phiếu nào ở mục này.</p>
        )}
      </section>
      <main className={styles.detail}>
        {toast && (
          <div role="status" className={styles.toast}>
            <span>{toast.message}</span>
            {toast.undoCode && (
              <button
                type="button"
                disabled={busy}
                onClick={() =>
                  change(toast.undoCode!, { action: "undo" }, `Đã hoàn tác ${toast.undoCode}`)
                }
              >
                Hoàn tác
              </button>
            )}
          </div>
        )}
        {current ? (
          <TicketDetail key={current.code} ticket={current} busy={busy} onChange={change} />
        ) : (
          tickets && <p className={staff.empty}>Chọn mục khác ở bên trái để xem phiếu.</p>
        )}
      </main>
    </div>
  );
}

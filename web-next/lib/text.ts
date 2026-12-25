import type { Priority, Ticket } from "./api";

const zone = "Asia/Ho_Chi_Minh";
const clock = new Intl.DateTimeFormat("en-GB", {
  hour: "2-digit",
  minute: "2-digit",
  timeZone: zone,
});
const dayMonth = new Intl.DateTimeFormat("en-GB", {
  day: "2-digit",
  month: "2-digit",
  timeZone: zone,
});
const isoDay = new Intl.DateTimeFormat("en-CA", { timeZone: zone });

function daysAgo(at: Date) {
  const day = (date: Date) => Date.parse(isoDay.format(date));
  return (day(new Date()) - day(at)) / 86_400_000;
}

export function time(iso: string) {
  return clock.format(new Date(iso));
}

export function dateTime(iso: string) {
  return `${dayMonth.format(new Date(iso))}, ${time(iso)}`;
}

export function relative(iso: string) {
  const days = daysAgo(new Date(iso));
  if (days === 0) return `lúc ${time(iso)} hôm nay`;
  if (days === 1) return `hôm qua, ${time(iso)}`;
  return dateTime(iso);
}

export const priorityLabel: Record<Priority, string> = {
  urgent: "Khẩn",
  high: "Cao",
  normal: "Vừa",
  low: "Thấp",
};

export function statusLabel(ticket: Ticket) {
  if (ticket.reopened && ["waiting", "assigned"].includes(ticket.status)) {
    return "Đã mở lại";
  }
  return {
    waiting: "Chờ tiếp nhận",
    assigned: "Chờ sửa",
    doing: "Đang sửa",
    paused: "Tạm dừng",
    done: "Đã sửa xong",
    dropped: "Không xử lý",
  }[ticket.status];
}

export function roomStatusLabel(ticket: Ticket) {
  return {
    waiting: "Chờ tiếp nhận",
    assigned: `Đã giao Tổ ${ticket.team}`,
    doing: "Kỹ thuật viên đã nhận",
    paused: `Tạm dừng: ${ticket.pauseReason}`,
    done: "Đã sửa xong",
    dropped: `Không xử lý: ${ticket.dropReason}`,
  }[ticket.status];
}

export function usedPartsLabel(parts: Record<string, number>) {
  const used = Object.entries(parts).filter(([, count]) => count > 0);
  if (used.length === 0) return "Không thay vật tư";
  return used
    .map(([name, count]) => `${count} ${name[0].toLowerCase()}${name.slice(1)}`)
    .join(", ");
}

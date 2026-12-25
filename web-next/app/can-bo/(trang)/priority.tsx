import type { Priority } from "@/lib/api";
import type { StaffTicket } from "@/lib/staff";
import { priorityLabel } from "@/lib/text";
import styles from "./priority.module.css";

const levels: Priority[] = ["urgent", "high", "normal", "low"];

export function PriorityBadge({ priority }: { priority: Priority }) {
  return (
    <span className={`${styles.badge} ${styles[priority]}`}>{priorityLabel[priority]}</span>
  );
}

export function PriorityPicker({
  ticket,
  busy,
  onPick,
}: {
  ticket: StaffTicket;
  busy: boolean;
  onPick: (priority: Priority) => void;
}) {
  const label = priorityLabel[ticket.priority];
  const [source, explanation] = {
    default: ["Mức tạm", `Chưa ai xếp mức nên phiếu tạm để ${label}. Bấm một mức để quyết định.`],
    ai: ["Gợi ý của AI", `Cán bộ chưa quyết định. Bấm ${label} để đồng ý, hoặc chọn mức khác.`],
    rule: [
      "Luật an toàn",
      `Có dấu hiệu cháy, hở điện hoặc nước gần điện nên luôn xếp ${label}, dù AI gợi ý mức nào.`,
    ],
    staff: ["Cán bộ quyết định", "Đây là mức cuối cùng. AI không đổi được mức này."],
  }[ticket.priorityFrom];
  const decided = ticket.priorityFrom === "staff";

  return (
    <section className={styles.picker}>
      <h3>
        Mức ưu tiên
        <span className={decided ? styles.decided : styles.suggested}>{source}</span>
      </h3>
      <div className={styles.levels}>
        {levels.map((level) => (
          <button
            key={level}
            type="button"
            disabled={busy}
            aria-pressed={level === ticket.priority}
            className={
              level === ticket.priority
                ? `${styles[level]} ${decided ? "" : styles.pending}`
                : undefined
            }
            onClick={() => onPick(level)}
          >
            {priorityLabel[level]}
          </button>
        ))}
      </div>
      <p>{explanation}</p>
    </section>
  );
}

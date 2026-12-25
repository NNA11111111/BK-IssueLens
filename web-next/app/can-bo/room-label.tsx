import qrcode from "qrcode-generator";
import type { StaffRoom } from "@/lib/staff";
import styles from "./room-label.module.css";

const QUIET_ZONE = 4;

export function roomLink(code: string) {
  return `${location.origin}/r/${code}`;
}

function qrPath(text: string) {
  const qr = qrcode(0, "M");
  qr.addData(text);
  qr.make();
  const size = qr.getModuleCount();
  let path = "";
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      if (qr.isDark(y, x)) path += `M${x} ${y}h1v1h-1z`;
    }
  }
  return { size, path };
}

export function RoomLabel({ room }: { room: StaffRoom }) {
  const { size, path } = qrPath(roomLink(room.code));
  const side = size + 2 * QUIET_ZONE;
  return (
    <div className={styles.label}>
      <div>
        <strong>{room.code}</strong>
        <span>
          Khu {room.block}, tầng {room.floor}
        </span>
      </div>
      <svg
        role="img"
        aria-label={`Mã QR phòng ${room.code}`}
        viewBox={`${-QUIET_ZONE} ${-QUIET_ZONE} ${side} ${side}`}
        shapeRendering="crispEdges"
      >
        <path d={path} />
      </svg>
      <b>Thiết bị hỏng? Quét để báo</b>
    </div>
  );
}

export function LinkWarning() {
  if (!["localhost", "127.0.0.1"].includes(location.hostname)) return null;
  return (
    <p role="alert" className={styles.warning}>
      Trang đang mở từ {location.host} nên mã QR chỉ quét được trên máy này. Hãy mở trang bằng
      địa chỉ thật rồi mới in tem.
    </p>
  );
}

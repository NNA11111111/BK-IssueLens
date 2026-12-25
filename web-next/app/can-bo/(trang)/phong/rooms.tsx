"use client";

import Link from "next/link";
import { useState } from "react";
import ui from "@/app/ui/ui.module.css";
import { type ApiError, useApi } from "@/lib/api";
import { sendJson, type StaffRoom, useStaffApi } from "@/lib/staff";
import { LinkWarning, RoomLabel, roomLink } from "../../room-label";
import staff from "../staff.module.css";
import styles from "./rooms.module.css";

export function Rooms() {
  const staffApi = useStaffApi();
  const { data: rooms, error, setData } = useApi<StaffRoom[]>("/admin/rooms", staffApi);
  const [selected, setSelected] = useState("");
  const [problem, setProblem] = useState("");
  const current = rooms?.find((room) => room.code === selected) ?? rooms?.[0];

  async function toggle(room: StaffRoom) {
    setProblem("");
    try {
      const updated = await staffApi<StaffRoom>(
        `/admin/rooms/${room.code}`,
        sendJson("PATCH", { sendPhotosToAi: !room.sendPhotosToAi }),
      );
      setData((list) => list?.map((item) => (item.code === updated.code ? updated : item)));
    } catch (reason) {
      setProblem((reason as ApiError).message);
    }
  }

  return (
    <main className={staff.main}>
      {(error || problem) && (
        <p role="alert" className={ui.danger}>
          {error?.message ?? problem}
        </p>
      )}
      {rooms && current && (
        <>
          <div className={staff.top}>
            <h1>{rooms.length} phòng thí điểm</h1>
            <Link className={ui.primary} href="/can-bo/in-tem">
              Tạo tờ in {rooms.length} tem (A4)
            </Link>
          </div>
          <div className={staff.panels}>
            <section className={`${staff.panel} ${staff.wide}`}>
              <div className={staff.scroll}>
                <table className={`${staff.table} ${styles.rooms}`}>
                  <thead>
                    <tr>
                      <th scope="col">Phòng</th>
                      <th scope="col">Vị trí</th>
                      <th scope="col">Loại phòng</th>
                      <th scope="col">Phiếu đang mở</th>
                      <th scope="col">Gửi ảnh cho AI</th>
                      <th scope="col">Tem ở cửa</th>
                    </tr>
                  </thead>
                  <tbody>
                    {rooms.map((room) => (
                      <tr key={room.code}>
                        <th scope="row">{room.code}</th>
                        <td>
                          Khu {room.block}, tầng {room.floor}
                        </td>
                        <td className={styles.kind}>{room.kind}</td>
                        <td>{room.openTickets || "Không có"}</td>
                        <td>
                          <button
                            type="button"
                            role="switch"
                            aria-checked={room.sendPhotosToAi}
                            aria-label={`Gửi ảnh phòng ${room.code} cho AI`}
                            className={styles.switch}
                            onClick={() => toggle(room)}
                          >
                            <span />
                            {room.sendPhotosToAi ? "Bật" : "Tắt"}
                          </button>
                        </td>
                        <td>
                          <button
                            type="button"
                            className={ui.secondary}
                            aria-pressed={room === current}
                            onClick={() => setSelected(room.code)}
                          >
                            Xem tem
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <p className={ui.small}>
                Tắt &quot;Gửi ảnh cho AI&quot; thì ảnh của phòng đó chỉ lưu nội bộ, phiếu vẫn nhận
                bình thường.
              </p>
            </section>
            <section className={styles.preview}>
              <h2>Tem phòng {current.code}</h2>
              <RoomLabel room={current} />
              <LinkWarning />
              <p className={ui.small}>
                Mã mở {roomLink(current.code)}. Khổ in khoảng 9 × 9 cm. Dán ngang tầm mắt, cạnh
                tay nắm cửa.
              </p>
            </section>
          </div>
        </>
      )}
    </main>
  );
}

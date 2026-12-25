"use client";

import Link from "next/link";
import ui from "@/app/ui/ui.module.css";
import { useApi } from "@/lib/api";
import { type StaffRoom, useStaffApi } from "@/lib/staff";
import { LinkWarning, RoomLabel } from "../room-label";
import styles from "./label-sheets.module.css";

const PER_SHEET = 6;

export function LabelSheets() {
  const { data: rooms, error } = useApi<StaffRoom[]>("/admin/rooms", useStaffApi());
  const sheets = Array.from({ length: Math.ceil((rooms?.length ?? 0) / PER_SHEET) }, (_, i) =>
    rooms!.slice(i * PER_SHEET, (i + 1) * PER_SHEET),
  );

  return (
    <>
      <div className={styles.toolbar}>
        <Link className={ui.secondary} href="/can-bo/phong">
          Quay lại
        </Link>
        <button type="button" className={ui.primary} onClick={() => print()}>
          In tờ này
        </button>
        {error && (
          <p role="alert" className={ui.danger}>
            {error.message}
          </p>
        )}
        {rooms && <LinkWarning />}
      </div>
      {sheets.map((sheet) => (
        <main key={sheet[0].code} className={styles.sheet}>
          {sheet.map((room) => (
            <RoomLabel key={room.code} room={room} />
          ))}
        </main>
      ))}
    </>
  );
}

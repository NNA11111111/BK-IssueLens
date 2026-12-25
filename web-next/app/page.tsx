"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { HeroHeader } from "./ui/headers";
import ui from "./ui/ui.module.css";

export default function Home() {
  const router = useRouter();
  const [code, setCode] = useState("");
  const room = code.toUpperCase().replace(/[^A-Z0-9]/g, "");

  return (
    <div className={ui.page}>
      <HeroHeader
        trailing="ĐH Bách khoa Đà Nẵng"
        title="Bạn đang ở phòng nào?"
        subtitle="Quét mã QR dán ở cửa phòng bằng máy ảnh của điện thoại."
      />
      <main className={ui.main}>
        <form
          className={ui.card}
          onSubmit={(event) => {
            event.preventDefault();
            router.push(`/r/${room}`);
          }}
        >
          <h2 className={ui.heading}>Không quét được mã?</h2>
          <label className={ui.field}>
            Nhập số phòng ghi trên cửa
            <input
              value={code}
              onChange={(event) => setCode(event.target.value)}
              placeholder="Ví dụ: E201"
              autoCapitalize="characters"
              autoComplete="off"
            />
          </label>
          <button className={ui.primary} disabled={!room}>
            {room ? `Mở trang phòng ${room}` : "Nhập số phòng để mở"}
          </button>
        </form>
      </main>
      <footer className={ui.footer}>
        <Link href="/du-lieu" className={ui.link}>
          Dữ liệu của bạn được dùng thế nào?
        </Link>
      </footer>
    </div>
  );
}

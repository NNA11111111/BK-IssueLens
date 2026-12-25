"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { api } from "@/lib/api";
import styles from "./staff.module.css";

const links = [
  { href: "/can-bo", label: "Hàng đợi" },
  { href: "/can-bo/diem-nong", label: "Điểm nóng" },
  { href: "/can-bo/phong", label: "Phòng và mã QR" },
];

export function StaffHeader() {
  const path = usePathname();
  const router = useRouter();

  async function signOut() {
    await api("/auth/logout", { method: "POST" });
    router.replace("/can-bo/dang-nhap");
  }

  return (
    <header className={styles.header}>
      <strong>BK-IssueLens</strong>
      <nav aria-label="Trang">
        {links.map(({ href, label }) => (
          <Link key={href} href={href} aria-current={path === href ? "page" : undefined}>
            {label}
          </Link>
        ))}
      </nav>
      <span>Phòng Cơ sở vật chất</span>
      <button type="button" onClick={signOut}>
        Đăng xuất
      </button>
    </header>
  );
}

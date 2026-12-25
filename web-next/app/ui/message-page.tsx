import Link from "next/link";
import { CompactHeader } from "./headers";
import ui from "./ui.module.css";

export function MessagePage({ title, message }: { title: string; message?: string }) {
  return (
    <div className={ui.page}>
      <CompactHeader title={title} back="/" />
      <main className={`${ui.main} ${ui.centered}`}>
        <p role="status" className={ui.muted}>
          {message ?? "Đang tải…"}
        </p>
      </main>
      {message && (
        <footer className={ui.footer}>
          <Link href="/" className={ui.primary}>
            Tìm phòng khác
          </Link>
        </footer>
      )}
    </div>
  );
}

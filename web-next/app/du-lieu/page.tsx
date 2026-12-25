import Link from "next/link";
import { CompactHeader } from "../ui/headers";
import ui from "../ui/ui.module.css";

const items = [
  [
    "Chúng tôi lưu gì",
    "Số phòng, loại lỗi, ghi chú và giờ gửi. Không hỏi họ tên hay mã sinh viên. Trang web không gửi ảnh.",
  ],
  [
    "Vì sao có mã trên máy",
    "Một mã ngẫu nhiên giúp bạn xem lại phiếu và chặn gửi phá. Xóa dữ liệu trình duyệt là mất mã này.",
  ],
  ["Lưu trong bao lâu", "[Thời hạn lưu, chờ Nhà trường duyệt]"],
  ["Muốn xóa phiếu", "Gửi mã phiếu tới [email phụ trách]."],
];

export default function Privacy() {
  return (
    <div className={ui.page}>
      <CompactHeader title="Dữ liệu của bạn" back="/" />
      <main className={ui.main}>
        {items.map(([title, body]) => (
          <section key={title}>
            <h2 className={ui.heading}>{title}</h2>
            <p className={ui.muted}>{body}</p>
          </section>
        ))}
      </main>
      <footer className={ui.footer}>
        <Link href="/" className={ui.primary}>
          Tôi đã hiểu
        </Link>
      </footer>
    </div>
  );
}

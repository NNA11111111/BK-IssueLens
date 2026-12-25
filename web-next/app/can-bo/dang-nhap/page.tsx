import type { Metadata } from "next";
import styles from "./login.module.css";
import { LoginForm } from "./login-form";

export const metadata: Metadata = { title: "Cán bộ đăng nhập · BK-IssueLens" };

export default function LoginPage() {
  return (
    <div className={styles.page}>
      <header className={styles.intro}>
        <strong>BK-IssueLens</strong>
        <h1>Biết phòng nào hỏng, giao đúng tổ sửa</h1>
        <span>Phòng Cơ sở vật chất, Trường Đại học Bách khoa</span>
      </header>
      <main className={styles.main}>
        <LoginForm />
      </main>
    </div>
  );
}

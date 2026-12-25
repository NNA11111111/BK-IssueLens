"use client";

import { useRouter } from "next/navigation";
import { type FormEvent, useState } from "react";
import ui from "@/app/ui/ui.module.css";
import { api, type ApiError } from "@/lib/api";
import { sendJson } from "@/lib/staff";
import styles from "./login.module.css";

export function LoginForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [shown, setShown] = useState(false);
  const [busy, setBusy] = useState(false);
  const [problem, setProblem] = useState("");

  async function signIn(event: FormEvent) {
    event.preventDefault();
    if (!email.trim() || !password) {
      setProblem("Hãy nhập cả email và mật khẩu.");
      return;
    }
    setBusy(true);
    setProblem("");
    try {
      const { account } = await api<{ account: { role: string } }>(
        "/auth/login",
        sendJson("POST", { email, password }),
      );
      if (account.role === "dispatcher") {
        router.replace("/can-bo");
        return;
      }
      await api("/auth/logout", { method: "POST" });
      setProblem("Tài khoản này dành cho ứng dụng của kỹ thuật viên.");
    } catch (error) {
      setProblem((error as ApiError).message);
    }
    setBusy(false);
  }

  return (
    <form className={styles.form} onSubmit={signIn} noValidate>
      <h2>Cán bộ đăng nhập</h2>
      <label className={ui.field}>
        Email của Trường
        <input
          type="email"
          autoComplete="username"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
      </label>
      <label className={ui.field}>
        Mật khẩu
        <input
          type={shown ? "text" : "password"}
          autoComplete="current-password"
          value={password}
          onChange={(event) => setPassword(event.target.value)}
        />
      </label>
      <button
        type="button"
        className={styles.show}
        aria-pressed={shown}
        onClick={() => setShown(!shown)}
      >
        {shown ? "Ẩn mật khẩu" : "Hiện mật khẩu"}
      </button>
      {problem && (
        <p role="alert" className={ui.danger}>
          {problem}
        </p>
      )}
      <button className={ui.primary} disabled={busy}>
        {busy ? "Đang đăng nhập" : "Đăng nhập"}
      </button>
      <p className={ui.small}>Quên mật khẩu? Liên hệ quản trị viên hệ thống.</p>
    </form>
  );
}

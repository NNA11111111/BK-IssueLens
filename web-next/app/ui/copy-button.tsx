"use client";

import { useState } from "react";
import ui from "./ui.module.css";

export function CopyButton({ label, text }: { label: string; text: () => string }) {
  const [shown, setShown] = useState(label);

  async function copy() {
    try {
      await navigator.clipboard.writeText(text());
      setShown("Đã sao chép");
    } catch {
      setShown("Chưa chép được, hãy ghi lại mã phiếu");
    }
  }

  return (
    <button type="button" aria-live="polite" className={ui.secondary} onClick={copy}>
      {shown}
    </button>
  );
}

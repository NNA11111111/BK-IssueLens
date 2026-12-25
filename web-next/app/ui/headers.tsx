import Link from "next/link";
import type { ReactNode } from "react";
import { Icon, icons } from "./icons";
import ui from "./ui.module.css";

export function HeroHeader({
  leading = "BK-IssueLens",
  trailing,
  title,
  subtitle,
}: {
  leading?: string;
  trailing: string;
  title: string;
  subtitle: string;
}) {
  return (
    <header className={ui.hero}>
      <div className={ui.width}>
        <div className={ui.heroTop}>
          <span>{leading}</span>
          <span>{trailing}</span>
        </div>
        <h1>{title}</h1>
        <p>{subtitle}</p>
      </div>
    </header>
  );
}

export function CompactHeader({
  title,
  back,
  trailing,
}: {
  title: string;
  back: string;
  trailing?: ReactNode;
}) {
  return (
    <header className={ui.compact}>
      <div className={ui.compactRow}>
        <Link href={back} aria-label="Quay lại" className={ui.back}>
          <Icon path={icons.back} />
        </Link>
        <h1>{title}</h1>
        {trailing}
      </div>
    </header>
  );
}

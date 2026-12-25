"use client";

import { useState } from "react";
import ui from "@/app/ui/ui.module.css";
import { useApi } from "@/lib/api";
import { devices } from "@/lib/catalog";
import { type Stats, teams, useStaffApi } from "@/lib/staff";
import staff from "../staff.module.css";
import styles from "./hot-spots.module.css";

const REPEATED = 3;

const periods = [
  { value: "7d", label: "7 ngày", phrase: "7 ngày qua" },
  { value: "30d", label: "30 ngày", phrase: "30 ngày qua" },
  { value: "semester", label: "Học kỳ này", phrase: "học kỳ này" },
];

const decimal = new Intl.NumberFormat("vi-VN", { maximumFractionDigits: 1 });

function sum(counts: number[]) {
  return counts.reduce((total, count) => total + count, 0);
}

export function HotSpots() {
  const [period, setPeriod] = useState(periods[1]);
  const { data: stats, error } = useApi<Stats>(
    `/admin/stats?period=${period.value}`,
    useStaffApi(),
  );

  return (
    <main className={staff.main}>
      <div className={staff.pills}>
        {periods.map((item) => (
          <button
            key={item.value}
            type="button"
            aria-pressed={item === period}
            onClick={() => setPeriod(item)}
          >
            {item.label}
          </button>
        ))}
      </div>
      {error && (
        <p role="alert" className={ui.danger}>
          {error.message}
        </p>
      )}
      {stats && <Report stats={stats} period={period} />}
    </main>
  );
}

function Report({ stats, period }: { stats: Stats; period: (typeof periods)[number] }) {
  const repeated = stats.failures.filter((failure) => failure.count >= REPEATED);
  const rooms = new Set(repeated.map((failure) => failure.roomCode)).size;
  const parts = Object.entries(stats.usedParts);

  return (
    <>
      <div className={staff.top}>
        <div>
          <h1>
            {rooms > 0
              ? `${rooms} phòng hỏng lặp lại cùng loại thiết bị`
              : "Chưa có phòng nào hỏng lặp lại"}
          </h1>
          <p>
            {stats.ticketCount} phiếu trong {period.phrase}, tính từ{" "}
            {stats.since.split("-").reverse().join("/")}, {stats.rooms.length} phòng thí điểm.
          </p>
        </div>
        <a className={ui.primary} href={`/api/admin/export?period=${period.value}`} download>
          Xuất file Excel
        </a>
      </div>

      <div className={staff.panels}>
        <section className={`${staff.panel} ${staff.wide}`}>
          <h2>Số lần hỏng theo phòng và thiết bị</h2>
          <div className={staff.scroll}>
            <HeatTable stats={stats} />
          </div>
          <p className={ui.small}>
            Xanh đậm: cùng loại thiết bị hỏng từ {REPEATED} lần trở lên trong khoảng thời gian
            đang xem.
          </p>
        </section>
        <section className={staff.panel}>
          <h2>Nên kiểm tra tận gốc</h2>
          {repeated.length > 0 ? (
            <ul className={styles.repeated}>
              {repeated.map(({ roomCode, device, count }) => (
                <li key={roomCode + device}>
                  <strong>{roomCode}</strong>
                  <span>{devices[device].label}</span>
                  <b>{count} lần</b>
                </li>
              ))}
            </ul>
          ) : (
            <p className={ui.muted}>Chưa có phòng nào hỏng lặp lại.</p>
          )}
        </section>
      </div>

      <div className={staff.panels}>
        <section className={staff.panel}>
          <h2>Thời gian sửa trung bình</h2>
          <table className={staff.table}>
            <thead>
              <tr>
                <th>Tổ</th>
                <th className={staff.number}>Từ lúc báo đến lúc xong</th>
              </tr>
            </thead>
            <tbody>
              {teams.map((team) => {
                const time = stats.repairTimes.find((item) => item.team === team);
                return (
                  <tr key={team}>
                    <td>{team}</td>
                    <td className={staff.number}>
                      {time
                        ? `${decimal.format(time.meanHours)} giờ, ${time.ticketCount} phiếu`
                        : "Chưa có phiếu xong"}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </section>
        <section className={staff.panel}>
          <h2>Vật tư đã thay</h2>
          {parts.length > 0 ? (
            <table className={staff.table}>
              <thead>
                <tr>
                  <th>Vật tư</th>
                  <th className={staff.number}>Đã dùng</th>
                </tr>
              </thead>
              <tbody>
                {parts.map(([name, count]) => (
                  <tr key={name}>
                    <td>{name}</td>
                    <td className={staff.number}>{count}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <p className={ui.muted}>Chưa thay vật tư nào.</p>
          )}
        </section>
      </div>
    </>
  );
}

function HeatTable({ stats }: { stats: Stats }) {
  const kinds = Object.entries(devices);
  const rows = stats.rooms
    .map((room) => ({
      room,
      counts: kinds.map(
        ([kind]) =>
          stats.failures.find((f) => f.roomCode === room && f.device === kind)?.count ?? 0,
      ),
    }))
    .sort((a, b) => sum(b.counts) - sum(a.counts));

  return (
    <table className={styles.heat}>
      <thead>
        <tr>
          <th scope="col">Phòng</th>
          {kinds.map(([kind, { label }]) => (
            <th key={kind} scope="col">
              {label}
            </th>
          ))}
          <th scope="col">Tổng</th>
        </tr>
      </thead>
      <tbody>
        {rows.map(({ room, counts }) => (
          <tr key={room}>
            <th scope="row">{room}</th>
            {counts.map((count, i) => (
              <td key={kinds[i][0]}>
                <span className={styles[`level${Math.min(count, 4)}`]}>{count}</span>
              </td>
            ))}
            <td>{sum(counts)}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

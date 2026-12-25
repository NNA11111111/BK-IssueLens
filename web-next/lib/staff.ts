"use client";

import { useRouter } from "next/navigation";
import { useCallback } from "react";
import { api, ApiError, type Priority, type Ticket } from "./api";
import { riskOf } from "./catalog";

export const teams = ["Điện", "Điện lạnh", "CNTT", "Nội thất"];

export const dropReasons = ["Ảnh không liên quan", "Báo sai phòng", "Không thuộc CSVC"];

export type Reading = {
  summary: string;
  hazard: "none" | "fire" | "exposed_wire" | "water_near_electricity";
  priority: Priority;
  bring: string[];
};

export type StaffTicket = Ticket & {
  hasPhoto: boolean;
  hasAfterPhoto: boolean;
  closeNote: string;
  note: string;
  priorityFrom: "default" | "rule" | "ai" | "staff";
  ai: Reading | null;
  block: string;
  floor: number;
  roomKind: string;
};

export type StaffRoom = {
  code: string;
  block: string;
  floor: number;
  kind: string;
  openTickets: number;
  sendPhotosToAi: boolean;
};

export type Stats = {
  since: string;
  ticketCount: number;
  rooms: string[];
  failures: { roomCode: string; device: string; count: number }[];
  repairTimes: { team: string; ticketCount: number; meanHours: number }[];
  usedParts: Record<string, number>;
};

export type Change =
  | { action: "assign"; team: string }
  | { action: "setPriority"; priority: Priority }
  | { action: "drop"; reason: string }
  | { action: "restore" }
  | { action: "reopen" }
  | { action: "undo" };

const teamByDevice: Record<string, string | undefined> = {
  electric: "Điện",
  light: "Điện",
  cooling: "Điện lạnh",
  projector: "CNTT",
  furniture: "Nội thất",
};

export function teamFor(ticket: Ticket) {
  if (ticket.team) return ticket.team;
  if (riskOf(ticket.device, ticket.symptom)) return "Điện";
  return teamByDevice[ticket.device];
}

export function useStaffApi() {
  const router = useRouter();
  return useCallback(
    async <T>(path: string, init?: RequestInit): Promise<T> => {
      try {
        return await api<T>(path, init);
      } catch (error) {
        if (error instanceof ApiError && error.status === 401) {
          router.replace("/can-bo/dang-nhap");
        }
        throw error;
      }
    },
    [router],
  );
}

export function sendJson(method: string, body: object): RequestInit {
  return {
    method,
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  };
}

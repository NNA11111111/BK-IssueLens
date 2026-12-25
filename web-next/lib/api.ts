"use client";

import { useEffect, useState } from "react";

export type Priority = "urgent" | "high" | "normal" | "low";

export type Status = "waiting" | "assigned" | "doing" | "paused" | "done" | "dropped";

export type Ticket = {
  code: string;
  roomCode: string;
  device: string;
  symptom: string;
  name: string;
  priority: Priority;
  status: Status;
  team: string | null;
  confirmCount: number;
  confirmedByMe: boolean;
  mine: boolean;
  reopened: boolean;
  pauseReason: string | null;
  dropReason: string | null;
  usedParts: Record<string, number>;
  reportedAt: string;
  assignedAt: string | null;
  startedAt: string | null;
  closedAt: string | null;
};

export type Room = {
  code: string;
  block: string;
  floor: number;
  kind: string;
  tickets: Ticket[];
};

export class ApiError extends Error {
  constructor(
    message: string,
    readonly status?: number,
  ) {
    super(message);
  }
}

function deviceId() {
  const saved = localStorage.getItem("device_id");
  if (saved) return saved;
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  const id = Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
  localStorage.setItem("device_id", id);
  return id;
}

export async function api<T>(path: string, init?: RequestInit): Promise<T> {
  let response: Response;
  try {
    response = await fetch(`/api${path}`, {
      ...init,
      headers: { ...init?.headers, "X-Device-Id": deviceId() },
    });
  } catch {
    throw new ApiError("Máy đang mất mạng. Có mạng lại thì thử lại nhé.");
  }
  const body = await response.json().catch(() => null);
  if (!response.ok) {
    throw new ApiError(
      body?.detail ?? "Máy chủ đang bận. Hãy thử lại sau ít phút.",
      response.status,
    );
  }
  return body;
}

export function useApi<T>(path: string, load: typeof api = api) {
  const [data, setData] = useState<T>();
  const [error, setError] = useState<ApiError>();

  useEffect(() => {
    let current = true;
    load<T>(path).then(
      (value) => {
        if (!current) return;
        setData(value);
        setError(undefined);
      },
      (reason) => current && setError(reason),
    );
    return () => {
      current = false;
    };
  }, [path, load]);

  return { data, error, setData };
}

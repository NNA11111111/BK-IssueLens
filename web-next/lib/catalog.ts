type Risk = "fire" | "shock";

type Symptom = { label: string; risk?: Risk };

type Device = { label: string; icon: string; symptoms: Symptom[] };

export const devices: Record<string, Device> = {
  electric: {
    label: "Điện, ổ cắm",
    icon: "M4 4h16v16H4zM9 10v2M15 10v2M12 15v1.5",
    symptoms: [
      { label: "Cháy sém, tóe lửa", risk: "fire" },
      { label: "Hở dây điện", risk: "shock" },
      { label: "Mất điện" },
      { label: "Lỏng, nứt vỏ" },
    ],
  },
  cooling: {
    label: "Điều hòa, quạt",
    icon: "M3 5h18v8H3zM6 10h12M7 17c0 1.5-1 1.5-1 3M12 17c0 1.5-1 1.5-1 3M17 17c0 1.5-1 1.5-1 3",
    symptoms: [
      { label: "Không lạnh" },
      { label: "Chảy nước" },
      { label: "Kêu to" },
      { label: "Không bật được" },
    ],
  },
  light: {
    label: "Đèn",
    icon: "M9 18h6M10 21h4M8.5 15c-2-1.4-3-3.2-3-5.5a6.5 6.5 0 0 1 13 0c0 2.3-1 4.1-3 5.5z",
    symptoms: [
      { label: "Không sáng" },
      { label: "Nhấp nháy" },
      { label: "Rơi, lỏng" },
      { label: "Hỏng công tắc" },
    ],
  },
  projector: {
    label: "Máy chiếu, mạng",
    icon: "M3 8h18v9H3zM15 12.5a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M6 12h5M6 17v2M18 17v2",
    symptoms: [
      { label: "Không lên hình" },
      { label: "Hình nhòe" },
      { label: "Mất mạng" },
      { label: "Hỏng dây nối" },
    ],
  },
  water: {
    label: "Nước",
    icon: "M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z",
    symptoms: [
      { label: "Rò gần ổ điện", risk: "shock" },
      { label: "Dột trần" },
      { label: "Hỏng vòi" },
      { label: "Tắc, đọng nước" },
    ],
  },
  furniture: {
    label: "Bàn ghế, cửa",
    icon: "M6 3v18M6 13h12M18 13v8M6 5h8v8",
    symptoms: [
      { label: "Gãy, lỏng" },
      { label: "Nứt kính" },
      { label: "Kẹt cửa" },
      { label: "Hỏng khóa" },
    ],
  },
};

export function riskOf(device: string, symptom: string) {
  return devices[device].symptoms.find((s) => s.label === symptom)?.risk;
}

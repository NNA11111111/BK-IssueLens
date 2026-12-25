export const icons = {
  back: "M15 5l-7 7 7 7",
  check: "M5 12l5 5 9-10",
  plus: "M12 5v14M5 12h14",
};

export function Icon({
  path,
  size = 24,
  stroke = 2.2,
}: {
  path: string;
  size?: number;
  stroke?: number;
}) {
  return (
    <svg
      aria-hidden="true"
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={stroke}
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d={path} />
    </svg>
  );
}

import { StaffHeader } from "./staff-header";
import styles from "./staff.module.css";

export default function StaffLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className={styles.page}>
      <StaffHeader />
      {children}
    </div>
  );
}

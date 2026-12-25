export default function Chip({ type = "", children }) {
  return <span className={`chip ${type}`}>{children}</span>;
}

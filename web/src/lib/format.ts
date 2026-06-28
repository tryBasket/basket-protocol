export const bpsToPct = (bps: number): string => `${(bps / 100).toFixed(bps % 100 === 0 ? 0 : 2)}%`;

export const shortAddr = (a?: string | null): string =>
  a ? `${a.slice(0, 6)}…${a.slice(-4)}` : '—';

export const fmtDate = (iso: string): string => {
  try {
    return new Date(iso).toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' });
  } catch {
    return iso;
  }
};

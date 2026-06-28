import type { Constituent } from '../lib/api';
import { bpsToPct } from '../lib/format';

const COLORS = ['#6366f1', '#22c55e', '#f59e0b', '#ec4899', '#06b6d4', '#a855f7', '#ef4444', '#84cc16', '#14b8a6', '#f97316'];

// Horizontal stacked bar showing each constituent's weight.
export function WeightBar({ constituents }: { constituents: Constituent[] }) {
  return (
    <div>
      <div className="weightbar">
        {constituents.map((c, i) => (
          <div
            key={c.symbol}
            className="weightbar-seg"
            style={{ width: `${c.weightBps / 100}%`, background: COLORS[i % COLORS.length] }}
            title={`${c.symbol} ${bpsToPct(c.weightBps)}`}
          />
        ))}
      </div>
      <div className="legend">
        {constituents.map((c, i) => (
          <span key={c.symbol} className="legend-item">
            <span className="dot" style={{ background: COLORS[i % COLORS.length] }} />
            {c.symbol} {bpsToPct(c.weightBps)}
          </span>
        ))}
      </div>
    </div>
  );
}

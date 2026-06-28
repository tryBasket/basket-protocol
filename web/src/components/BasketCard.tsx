import type { Basket } from '../lib/api';
import { navigate } from '../lib/router';
import { WeightBar } from './WeightBar';

export function BasketCard({ basket }: { basket: Basket }) {
  return (
    <button className="card" onClick={() => navigate(`#/basket/${basket.id}`)}>
      <div className="card-head">
        <div>
          <div className="card-title">{basket.name}</div>
          <div className="card-sub">${basket.symbol} · @{basket.creator.xHandle}</div>
        </div>
        <span className={`status status-${basket.status.toLowerCase()}`}>{basket.status}</span>
      </div>
      <WeightBar constituents={basket.constituents} />
    </button>
  );
}

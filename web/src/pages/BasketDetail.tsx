import { useEffect, useState } from 'react';
import { api, type Basket } from '../lib/api';
import { WeightBar } from '../components/WeightBar';
import { fmtDate, shortAddr } from '../lib/format';

export function BasketDetail({ id }: { id: string }) {
  const [basket, setBasket] = useState<Basket | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    api
      .getBasket(id)
      .then(setBasket)
      .catch((e) => setError(String(e)));
  }, [id]);

  if (error) return <p className="muted">Couldn't load basket: {error}</p>;
  if (!basket) return <p className="muted">Loading…</p>;

  return (
    <article>
      <a className="back" href="#/">← All baskets</a>
      <h1>{basket.name}</h1>
      <p className="card-sub">
        ${basket.symbol} · created by @{basket.creator.xHandle} · {fmtDate(basket.createdAt)}
      </p>
      <span className={`status status-${basket.status.toLowerCase()}`}>{basket.status}</span>

      <h3>Allocation</h3>
      <WeightBar constituents={basket.constituents} />

      <h3>On-chain</h3>
      <dl className="kv">
        <dt>Basket id</dt>
        <dd className="mono">{shortAddr(basket.basketId)}</dd>
        <dt>Token</dt>
        <dd className="mono">{shortAddr(basket.tokenAddress)}</dd>
        <dt>Pool</dt>
        <dd className="mono">{shortAddr(basket.poolAddress)}</dd>
        <dt>Creation tx</dt>
        <dd className="mono">{shortAddr(basket.txHash)}</dd>
      </dl>

      <p className="muted">
        To invest, deposit from your own wallet on the basket page (self-custodial).
      </p>
    </article>
  );
}

import { useEffect, useState } from 'react';
import { api, type Basket } from '../lib/api';
import { BasketCard } from '../components/BasketCard';

export function Explore() {
  const [baskets, setBaskets] = useState<Basket[] | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    api
      .listBaskets()
      .then(setBaskets)
      .catch((e) => setError(String(e)));
  }, []);

  if (error) return <p className="muted">Couldn't load baskets: {error}</p>;
  if (!baskets) return <p className="muted">Loading baskets…</p>;
  if (baskets.length === 0) return <p className="muted">No baskets yet. Be the first to create one.</p>;

  return (
    <div className="grid">
      {baskets.map((b) => (
        <BasketCard key={b.id} basket={b} />
      ))}
    </div>
  );
}

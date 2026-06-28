import { useEffect, useMemo, useState } from 'react';
import { api, type WhitelistToken } from '../lib/api';
import { bpsToPct } from '../lib/format';

interface Row {
  symbol: string;
  pct: string; // whole-percent string, converted to bps on submit
}

// Create-basket form. Builds a recipe from whitelisted tickers and previews the weight
// total client-side; the backend re-validates and (when signed in) submits on-chain.
// Auth wiring (Privy access token) is intentionally a placeholder here — the public repo
// does not ship credentials.
export function Create() {
  const [whitelist, setWhitelist] = useState<WhitelistToken[]>([]);
  const [rows, setRows] = useState<Row[]>([{ symbol: '', pct: '' }]);
  const [name, setName] = useState('');
  const [symbol, setSymbol] = useState('');
  const [msg, setMsg] = useState<string | null>(null);

  useEffect(() => {
    api.whitelist().then(setWhitelist).catch(() => setWhitelist([]));
  }, []);

  const totalPct = useMemo(
    () => rows.reduce((s, r) => s + (Number(r.pct) || 0), 0),
    [rows],
  );
  const valid =
    name.trim() &&
    symbol.trim() &&
    rows.length >= 1 &&
    rows.length <= 10 &&
    rows.every((r) => r.symbol && Number(r.pct) > 0) &&
    Math.round(totalPct) === 100;

  const setRow = (i: number, patch: Partial<Row>) =>
    setRows((rs) => rs.map((r, j) => (j === i ? { ...r, ...patch } : r)));

  async function submit() {
    setMsg(null);
    const recipe = {
      entries: rows.map((r) => ({ symbol: r.symbol.toUpperCase(), weightBps: Math.round(Number(r.pct) * 100) })),
    };
    // TODO: obtain the signed-in user's Privy access token and pass it here.
    const authToken = '';
    if (!authToken) {
      setMsg('Sign in with X to create a basket. (Auth wiring lives in the private dApp build.)');
      return;
    }
    const res = await api.createBasket(authToken, { name, symbol, recipe });
    setMsg(res.ok ? `Created! Basket ${res.basketId}` : `Error: ${res.error}`);
  }

  return (
    <div className="form">
      <a className="back" href="#/">← All baskets</a>
      <h1>Create a basket</h1>

      <label>
        Name
        <input value={name} onChange={(e) => setName(e.target.value)} placeholder="Base Bluechips" maxLength={64} />
      </label>
      <label>
        Symbol
        <input value={symbol} onChange={(e) => setSymbol(e.target.value.toUpperCase())} placeholder="BBC" maxLength={16} />
      </label>

      <h3>Constituents</h3>
      {rows.map((r, i) => (
        <div className="row" key={i}>
          <select value={r.symbol} onChange={(e) => setRow(i, { symbol: e.target.value })}>
            <option value="">Pick a token…</option>
            {whitelist.map((t) => (
              <option key={t.symbol} value={t.symbol}>
                {t.symbol}
              </option>
            ))}
          </select>
          <input
            type="number"
            min={1}
            max={100}
            value={r.pct}
            onChange={(e) => setRow(i, { pct: e.target.value })}
            placeholder="%"
          />
          {rows.length > 1 && (
            <button className="ghost" onClick={() => setRows((rs) => rs.filter((_, j) => j !== i))}>
              ✕
            </button>
          )}
        </div>
      ))}

      {rows.length < 10 && (
        <button className="ghost" onClick={() => setRows((rs) => [...rs, { symbol: '', pct: '' }])}>
          + Add token
        </button>
      )}

      <p className={Math.round(totalPct) === 100 ? 'ok' : 'warn'}>
        Total: {bpsToPct(Math.round(totalPct * 100))} {Math.round(totalPct) === 100 ? '✓' : '(must equal 100%)'}
      </p>

      <button className="primary" disabled={!valid} onClick={submit}>
        Create basket
      </button>
      {msg && <p className="muted">{msg}</p>}
    </div>
  );
}

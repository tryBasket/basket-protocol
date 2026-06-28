// Typed client for the public Basket backend API.
// Mirrors the backend's public read endpoints and the authenticated create endpoint.
// The bot's internal routes and any secrets are intentionally NOT represented here.

const BASE = (import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:3000').replace(/\/$/, '');

export type BasketStatus = 'PENDING' | 'DEPLOYING' | 'LIVE' | 'FAILED';

export interface Constituent {
  symbol: string;
  tokenAddress: string;
  weightBps: number; // basis points; sums to 10_000 across a basket
}

export interface Basket {
  id: string;
  basketId: string;
  name: string;
  symbol: string;
  tokenAddress: string | null;
  poolAddress: string | null;
  status: BasketStatus;
  txHash: string | null;
  createdAt: string;
  constituents: Constituent[];
  creator: { xHandle: string };
}

export interface WhitelistToken {
  symbol: string;
  tokenAddress: string;
  decimals: number;
}

export interface RecipeEntry {
  symbol: string;
  weightBps: number;
}

async function get<T>(path: string): Promise<T> {
  const res = await fetch(`${BASE}${path}`);
  if (!res.ok) throw new Error(`GET ${path} failed: ${res.status}`);
  return res.json() as Promise<T>;
}

export const api = {
  listBaskets: (status?: BasketStatus) =>
    get<Basket[]>(`/baskets${status ? `?status=${status}` : ''}`),

  getBasket: (id: string) => get<Basket>(`/baskets/${encodeURIComponent(id)}`),

  whitelist: () => get<WhitelistToken[]>('/whitelist'),

  // Authenticated create from the dApp. `authToken` is the Privy access token of the
  // signed-in user; the backend resolves the creator from it. Returns the new basket id.
  createBasket: async (
    authToken: string,
    body: { name: string; symbol: string; recipe: { entries: RecipeEntry[] } },
  ): Promise<{ ok: boolean; basketId?: string; txHash?: string; error?: string }> => {
    const res = await fetch(`${BASE}/baskets`, {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: `Bearer ${authToken}` },
      body: JSON.stringify(body),
    });
    return res.json();
  },
};

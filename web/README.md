# Basket Web

Reference dApp frontend for **Basket** — browse baskets, view allocations, and build a recipe.

Vite + React + TypeScript. Talks to the public Basket backend API over HTTP. No secrets ship
here: the API base URL and the (public) Privy app id come from env vars, and the signed-in
user's auth token is supplied at runtime by the wallet/login layer.

## What's here

- `lib/api.ts` — typed client for the public endpoints: `GET /baskets`, `GET /baskets/:id`,
  `GET /whitelist`, and authenticated `POST /baskets`.
- `pages/Explore.tsx` — grid of baskets with allocation bars.
- `pages/BasketDetail.tsx` — a single basket's allocation + on-chain addresses.
- `pages/Create.tsx` — build a recipe from whitelisted tickers (client-side preview;
  the backend re-validates).

## Not included (private dApp build)

Wallet connection and X login (Privy), session handling, and obtaining the access token
passed to `POST /baskets` live in the private application build. `Create.tsx` marks that
hand-off with a clear TODO rather than shipping any credentials.

## Develop

```bash
npm install
cp .env.example .env   # set VITE_API_BASE_URL
npm run dev
```

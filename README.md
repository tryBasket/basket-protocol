# Basket

**Creator-made B20 index tokens on Base.** Build a basket of Base tokens by weight, deploy it
as a single index token, and let anyone invest — from the dApp or straight from a tweet.

This is the **public** repo: the on-chain contracts and the reference frontend. The parts that
decide *what* may be created and that hold any privileged keys are deliberately kept private
(see *What's not here*).

## Contents

| Path | What |
| --- | --- |
| [`contracts/`](./contracts) | Foundry project — `BasketFactory`, `BasketToken`, interfaces, tests. |
| [`web/`](./web) | Vite + React reference dApp — explore baskets, view allocations, build a recipe. |

## How it fits together

```
        ┌────────────┐   validated recipe    ┌───────────────┐   createBasket()   ┌───────────────┐
  user →│  web / bot │ ────────────────────▶ │ backend (priv) │ ─────────────────▶ │ BasketFactory │
        └────────────┘                       │  + relayer     │                    │  (this repo)  │
                                             └───────────────┘                    └───────────────┘
```

- The **frontend** (or the X bot) collects a recipe and shows it.
- The **private backend** resolves whitelisted tickers → canonical addresses + pinned Uniswap
  v4 pool keys, validates weights/counts, and submits via a relayer that holds the creator role.
- The **factory** (here) re-checks invariants on-chain, deploys the index token, and emits
  `BasketCreated`.

## What's not here (intentionally private IP)

- Ticker whitelist + recipe resolution and validation.
- The relayer / signer and key management.
- Auth (Privy verification), the X bot's command grammar, and its API integration.

## Status

Honest work-in-progress — unfinished parts are marked, not hidden:

- Contracts compile and are tested (`forge test`), but **Uniswap v4 pool wiring is a TODO** and
  the code is **not audited**. Do not deploy to mainnet as-is.
- The frontend runs against the public API; wallet/login wiring lives in the private build.

## Quick start

```bash
# contracts
cd contracts && forge install foundry-rs/forge-std && forge build && forge test

# web
cd web && npm install && cp .env.example .env && npm run dev
```

## License

MIT

# Basket Contracts

On-chain contracts for **Basket** — creator-made B20 index tokens on Base.

Foundry project. These are the public, auditable on-chain pieces of the system. The
off-chain pieces that decide *what* may be created (ticker whitelist, recipe validation,
the relayer, auth) live in a separate, private service and are **not** part of this repo.

## Contracts

| Contract | Purpose |
| --- | --- |
| `IBasketFactory.sol` | Canonical interface + `Constituent` struct for `createBasket`. |
| `BasketFactory.sol` | Deploys index tokens. Holds the creator (relayer) role and re-checks recipe invariants on-chain. |
| `BasketToken.sol` | Minimal ERC20 for a basket's index token; mint/burn gated to its manager. |

## How creation works

1. A user asks to create a basket (via the dApp or the X bot).
2. The **private backend** validates the recipe off-chain: resolves whitelisted tickers to
   canonical addresses + pinned Uniswap v4 pool keys, enforces 1–10 constituents and weights
   summing to 100%.
3. A relayer wallet holding `CREATOR_ROLE` calls `createBasket(...)`, passing the user as the
   on-chain `creator`. The user pays no gas; the relayer is only `msg.sender`.
4. The factory **independently re-checks** count and weights (defense in depth), deploys the
   index token deterministically (`CREATE2` keyed by `keccak(salt, creator)`), and emits
   `BasketCreated`.

## Status — scaffold, not audited

This is an honest work-in-progress, with the unfinished parts marked rather than hidden:

- **Uniswap v4 pool wiring is a TODO.** `createBasket` deploys the index token and emits the
  event, but returns `pool = address(0)`. Deposit/redeem against a live v4 pool is the next
  milestone (`BasketToken` already restricts mint/burn to a `manager` for that purpose).
- **Not audited.** Do not deploy to mainnet without completing the v4 integration and an audit.
- `BasketToken` is intentionally dependency-free so the repo compiles standalone; a production
  build may prefer a reviewed ERC20 base (e.g. OpenZeppelin).

## Develop

```bash
forge install foundry-rs/forge-std   # first time
forge build
forge test
```

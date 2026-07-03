# PLANS.md

## Current Plan: Crowdline World Cup V1

### Goal

Crowdline V1 should prove one core flow:

**a World Cup user can trade the direction of a real Polymarket market before
kickoff, using a real connected wallet identity and browser-local V1 credits,
with clear positions, clear settlement rules, and a clear PnL leaderboard
surface.**

### Product Shape

- Product name: `Crowdline`
- Scope: 2026 World Cup only
- Underlying source: Polymarket
- Market type: World Cup winner markets
- Meta-market question: will the underlying market price go `UP` or `DOWN`
  between `kickoff - 24h` and `kickoff`
- Open time: `kickoff - 24h`
- Lock time: `kickoff`
- Wallet: explicit user-initiated Phantom or MetaMask connection
- Funds: browser-local V1 credits for the current slice
- V1 ledger: browser-local until server-side/live wallet ledger ships

### Current Surfaces

- `/` shows a featured market and World Cup market feed.
- `/markets/[marketId]` shows the underlying Polymarket history curve,
  outcomes, and trade card.
- `/portfolio` shows local V1 credit balance and positions.
- `/leaderboard` is the Crowdline PnL leaderboard shell.
- `/api/markets` and `/api/markets/[marketId]` expose market read models.
- `/api/leaderboard` returns an empty PnL board until durable ledger data exists.

### Implementation Status

- The application surface is focused on Crowdline World Cup V1.
- Prisma now keeps only the V1 market data models currently used by Crowdline:
  `EventPoolItem` and `MarketTick`.
- The Polymarket indexer only writes `MarketTick` history for configured
  Polymarket markets.
- Top navigation is V1-only: Markets, Portfolio, Leaderboard, explicit wallet
  connect.
- Portfolio reads the same browser-local storage as the trade card.
- Wallet UI supports Phantom and MetaMask, does not auto-connect on page load,
  and displays real connected address / network / balance after user approval.

### Next Durable Slice

The next implementation slice should move browser-local state into explicit
server-side Crowdline tables and routes backed by Postgres:

- Crowdline-owned market layer
- wallet account
- live ledger balance
- credit claim / funding flow
- order
- fill
- position
- realized and unrealized PnL
- leaderboard aggregation

### Backend Architecture Direction

Crowdline should use **Prisma with Postgres** for the durable backend.

SQLite is no longer the target database for the trading ledger. It was useful
for the first local market-data slice, but the product now needs transaction
history, soft deletion, auditability, wallet-linked balances, order/fill
records, and leaderboard aggregation. Those flows should be designed around
Postgres from here.

Prisma remains the ORM / schema layer:

- `schema.prisma` is the source of truth for models and relations.
- Prisma migrations should own database structure changes.
- Next API routes can remain the first backend surface.
- Service-layer functions should own transactions and business rules.
- Raw SQL should be reserved for explicit reporting or performance cases.
- SQLite init code is no longer part of the production build path.

The important domain split is:

- `EventPoolItem` = external source market / Polymarket input.
- `CrowdlineMarket` = Crowdline's own UP/DOWN direction market.
- `CrowdlineOrder`, `CrowdlineFill`, and `CrowdlinePosition` should attach to
  `CrowdlineMarket`, not directly to a Polymarket source item.

### Postgres Backend Rebuild Schedule

| Date | Focus | Deliverable | Acceptance |
| --- | --- | --- | --- |
| 2026-07-03 | Backend architecture reset | Document Prisma + Postgres as the backend direction and define the Crowdline-owned market layer. | `PLANS.md` clearly says Postgres is the durable database target and SQLite is not the ledger target. |
| 2026-07-04 | Postgres migration setup | Switch Prisma datasource to Postgres, add migration workflow, update env docs, and remove SQLite init from the production build path. | A fresh Postgres database can run Prisma migrations and generate the client. |
| 2026-07-05 | Domain model correction | Add `CrowdlineMarket` and point order/fill/position relations at Crowdline markets instead of raw Polymarket source items. | One seeded Crowdline market can reference a Polymarket source market and expose its own UP/DOWN question. |
| 2026-07-06 | Wallet and credit ledger | Add wallet upsert, one-time credit claim, balance calculation, and ledger service transactions. | A wallet address can claim V1 credits once; balance is derived from ledger entries. |
| 2026-07-07 | Minimal trade API | Add the first `POST /api/orders` path for buying Crowdline UP/DOWN shares. | Buying shares writes order, fill, balance debit, and position rows in one transaction. |
| 2026-07-08 | Portfolio and leaderboard API | Move portfolio and leaderboard reads to Postgres-backed API routes. | Refreshing the browser keeps positions; leaderboard reads real server rows. |
| 2026-07-09 | Backend hardening | Add guards for insufficient balance, duplicate claims, soft-deleted records, invalid market status, and transaction rollback cases. | Core backend paths pass lint/build and obvious failure cases are covered. |

### Acceptance For V1-Only Cleanup

- Only the current Crowdline V1 routes are exposed.
- The market feed, market detail, portfolio, and leaderboard pages open without
  a Next overlay.
- No user-facing UI uses out-of-scope product language.
- Market detail still shows real Polymarket outcomes and historical chart data.

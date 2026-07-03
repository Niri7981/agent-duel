-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "EventPoolItem" (
    "id" TEXT NOT NULL,
    "sourceKey" TEXT NOT NULL,
    "externalEventId" TEXT NOT NULL,
    "externalMarketId" TEXT,
    "slug" TEXT,
    "title" TEXT NOT NULL,
    "question" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "marketSymbol" TEXT NOT NULL,
    "yesLabel" TEXT NOT NULL,
    "noLabel" TEXT NOT NULL,
    "startsAt" TIMESTAMP(3),
    "endsAt" TIMESTAMP(3),
    "durationSeconds" INTEGER NOT NULL,
    "resolutionSource" TEXT NOT NULL,
    "sourceLabel" TEXT NOT NULL,
    "externalUrl" TEXT,
    "currentPrice" DOUBLE PRECISION,
    "volumeUsd" DOUBLE PRECISION,
    "liquidityScore" DOUBLE PRECISION,
    "status" TEXT NOT NULL,
    "playable" BOOLEAN NOT NULL DEFAULT true,
    "spectatorNote" TEXT NOT NULL,
    "stageLabel" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EventPoolItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MarketTick" (
    "id" TEXT NOT NULL,
    "sourceKey" TEXT NOT NULL,
    "marketId" TEXT NOT NULL,
    "conditionId" TEXT,
    "tokenId" TEXT NOT NULL,
    "side" TEXT NOT NULL,
    "price" DOUBLE PRECISION NOT NULL,
    "sourceLabel" TEXT NOT NULL,
    "observedAt" TIMESTAMP(3) NOT NULL,
    "rawPayloadHash" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "MarketTick_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WalletAccount" (
    "id" TEXT NOT NULL,
    "walletKind" TEXT NOT NULL,
    "walletAddress" TEXT NOT NULL,
    "normalizedAddress" TEXT NOT NULL,
    "networkLabel" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "WalletAccount_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CreditLedgerEntry" (
    "id" TEXT NOT NULL,
    "walletAccountId" TEXT NOT NULL,
    "entryType" TEXT NOT NULL,
    "amount" DOUBLE PRECISION NOT NULL,
    "balanceAfter" DOUBLE PRECISION,
    "referenceType" TEXT,
    "referenceId" TEXT,
    "dedupeKey" TEXT,
    "note" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "CreditLedgerEntry_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CrowdlineOrder" (
    "id" TEXT NOT NULL,
    "walletAccountId" TEXT NOT NULL,
    "marketId" TEXT NOT NULL,
    "side" TEXT NOT NULL,
    "amount" DOUBLE PRECISION NOT NULL,
    "quotePrice" DOUBLE PRECISION NOT NULL,
    "shares" DOUBLE PRECISION NOT NULL,
    "status" TEXT NOT NULL,
    "marketTitle" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "filledAt" TIMESTAMP(3),
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "CrowdlineOrder_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CrowdlineFill" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "walletAccountId" TEXT NOT NULL,
    "marketId" TEXT NOT NULL,
    "side" TEXT NOT NULL,
    "amount" DOUBLE PRECISION NOT NULL,
    "price" DOUBLE PRECISION NOT NULL,
    "shares" DOUBLE PRECISION NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "CrowdlineFill_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CrowdlinePosition" (
    "id" TEXT NOT NULL,
    "walletAccountId" TEXT NOT NULL,
    "marketId" TEXT NOT NULL,
    "side" TEXT NOT NULL,
    "shares" DOUBLE PRECISION NOT NULL,
    "avgPrice" DOUBLE PRECISION NOT NULL,
    "spent" DOUBLE PRECISION NOT NULL,
    "realizedPnl" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "openedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "CrowdlinePosition_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "EventPoolItem_status_playable_idx" ON "EventPoolItem"("status", "playable");

-- CreateIndex
CREATE INDEX "EventPoolItem_marketSymbol_idx" ON "EventPoolItem"("marketSymbol");

-- CreateIndex
CREATE UNIQUE INDEX "EventPoolItem_sourceKey_externalEventId_key" ON "EventPoolItem"("sourceKey", "externalEventId");

-- CreateIndex
CREATE INDEX "MarketTick_sourceKey_marketId_observedAt_idx" ON "MarketTick"("sourceKey", "marketId", "observedAt");

-- CreateIndex
CREATE INDEX "MarketTick_tokenId_observedAt_idx" ON "MarketTick"("tokenId", "observedAt");

-- CreateIndex
CREATE INDEX "MarketTick_conditionId_idx" ON "MarketTick"("conditionId");

-- CreateIndex
CREATE UNIQUE INDEX "MarketTick_sourceKey_tokenId_observedAt_key" ON "MarketTick"("sourceKey", "tokenId", "observedAt");

-- CreateIndex
CREATE INDEX "WalletAccount_deletedAt_idx" ON "WalletAccount"("deletedAt");

-- CreateIndex
CREATE INDEX "WalletAccount_normalizedAddress_idx" ON "WalletAccount"("normalizedAddress");

-- CreateIndex
CREATE UNIQUE INDEX "WalletAccount_walletKind_normalizedAddress_key" ON "WalletAccount"("walletKind", "normalizedAddress");

-- CreateIndex
CREATE UNIQUE INDEX "CreditLedgerEntry_dedupeKey_key" ON "CreditLedgerEntry"("dedupeKey");

-- CreateIndex
CREATE INDEX "CreditLedgerEntry_deletedAt_idx" ON "CreditLedgerEntry"("deletedAt");

-- CreateIndex
CREATE INDEX "CreditLedgerEntry_referenceType_referenceId_idx" ON "CreditLedgerEntry"("referenceType", "referenceId");

-- CreateIndex
CREATE INDEX "CreditLedgerEntry_walletAccountId_deletedAt_createdAt_idx" ON "CreditLedgerEntry"("walletAccountId", "deletedAt", "createdAt");

-- CreateIndex
CREATE INDEX "CrowdlineOrder_deletedAt_idx" ON "CrowdlineOrder"("deletedAt");

-- CreateIndex
CREATE INDEX "CrowdlineOrder_marketId_side_idx" ON "CrowdlineOrder"("marketId", "side");

-- CreateIndex
CREATE INDEX "CrowdlineOrder_status_createdAt_idx" ON "CrowdlineOrder"("status", "createdAt");

-- CreateIndex
CREATE INDEX "CrowdlineOrder_walletAccountId_deletedAt_createdAt_idx" ON "CrowdlineOrder"("walletAccountId", "deletedAt", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "CrowdlineFill_orderId_key" ON "CrowdlineFill"("orderId");

-- CreateIndex
CREATE INDEX "CrowdlineFill_deletedAt_idx" ON "CrowdlineFill"("deletedAt");

-- CreateIndex
CREATE INDEX "CrowdlineFill_marketId_side_idx" ON "CrowdlineFill"("marketId", "side");

-- CreateIndex
CREATE INDEX "CrowdlineFill_walletAccountId_deletedAt_createdAt_idx" ON "CrowdlineFill"("walletAccountId", "deletedAt", "createdAt");

-- CreateIndex
CREATE INDEX "CrowdlinePosition_deletedAt_idx" ON "CrowdlinePosition"("deletedAt");

-- CreateIndex
CREATE INDEX "CrowdlinePosition_marketId_side_idx" ON "CrowdlinePosition"("marketId", "side");

-- CreateIndex
CREATE INDEX "CrowdlinePosition_walletAccountId_deletedAt_updatedAt_idx" ON "CrowdlinePosition"("walletAccountId", "deletedAt", "updatedAt");

-- CreateIndex
CREATE UNIQUE INDEX "CrowdlinePosition_walletAccountId_marketId_side_key" ON "CrowdlinePosition"("walletAccountId", "marketId", "side");

-- AddForeignKey
ALTER TABLE "CreditLedgerEntry" ADD CONSTRAINT "CreditLedgerEntry_walletAccountId_fkey" FOREIGN KEY ("walletAccountId") REFERENCES "WalletAccount"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlineOrder" ADD CONSTRAINT "CrowdlineOrder_walletAccountId_fkey" FOREIGN KEY ("walletAccountId") REFERENCES "WalletAccount"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlineOrder" ADD CONSTRAINT "CrowdlineOrder_marketId_fkey" FOREIGN KEY ("marketId") REFERENCES "EventPoolItem"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlineFill" ADD CONSTRAINT "CrowdlineFill_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "CrowdlineOrder"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlineFill" ADD CONSTRAINT "CrowdlineFill_walletAccountId_fkey" FOREIGN KEY ("walletAccountId") REFERENCES "WalletAccount"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlineFill" ADD CONSTRAINT "CrowdlineFill_marketId_fkey" FOREIGN KEY ("marketId") REFERENCES "EventPoolItem"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlinePosition" ADD CONSTRAINT "CrowdlinePosition_walletAccountId_fkey" FOREIGN KEY ("walletAccountId") REFERENCES "WalletAccount"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CrowdlinePosition" ADD CONSTRAINT "CrowdlinePosition_marketId_fkey" FOREIGN KEY ("marketId") REFERENCES "EventPoolItem"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

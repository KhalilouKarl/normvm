-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.WaterfallDE

namespace NormVM.Banger4Witnesses

open NormVM.WaterfallDE

-- B4-01: €41M exit below €44M VSOP cliff hurdle: VSOP gets €0, Series A converts (mask=1), founders earn €32.80M
def b4_01Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 4100000000
        commonShares := 800000
        vsopUnits := 200000
        vsopStrikeCentsPerUnit := 4400
        vsopHurdleExitCents := 4400000000
        vsopCliffHurdle := true
        vsopCliffBps := 1500
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 3280000000
        vsopPayoutCents := 0
        s0PayoutCents := 820000000
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 3280000000
        nashFounderMaxCents := 3280000000
        totalDistributedCents := 4100000000 }

theorem b4_01 : b4_01Check = true := by
  decide

-- B4-02: €45M exit above €44M VSOP cliff hurdle (15% cliff): VSOP takes €6.75M, founders drop to €30.60M (-€2.20M vs €41M exit!)
def b4_02Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 4500000000
        commonShares := 800000
        vsopUnits := 200000
        vsopStrikeCentsPerUnit := 4400
        vsopHurdleExitCents := 4400000000
        vsopCliffHurdle := true
        vsopCliffBps := 1500
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 3060000000
        vsopPayoutCents := 675000000
        s0PayoutCents := 765000000
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 3060000000
        nashFounderMaxCents := 3060000000
        totalDistributedCents := 4500000000 }

theorem b4_02 : b4_02Check = true := by
  decide

-- B4-03: 1-Click GESSI Cure at €45M exit (vsop_cliff_hurdle=false, continuous strike €44/unit): VSOP gets €166,666.66, founders recover to €35,866,666.68
def b4_03Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 4500000000
        commonShares := 800000
        vsopUnits := 200000
        vsopStrikeCentsPerUnit := 4400
        vsopHurdleExitCents := 4400000000
        vsopCliffHurdle := false
        vsopCliffBps := 1500
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 3586666668
        vsopPayoutCents := 16666666
        s0PayoutCents := 896666666
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 3586666668
        nashFounderMaxCents := 3586666668
        totalDistributedCents := 4500000000 }

theorem b4_03 : b4_03Check = true := by
  decide

-- B4-04: Seniority rank shortfall at €15M exit: Rank 0 (s0) paid €10M in full before Rank 1 (s1) takes remaining €5M; common gets €0
def b4_04Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 1500000000
        commonShares := 600000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 1000000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 5000 }
        s1 :=
          { shares := 200000
            investedCents := 1000000000
            prefMultipleBps := 10000
            seniorityRank := 1
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 5000 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 0
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 0
        vsopPayoutCents := 0
        s0PayoutCents := 1000000000
        s1PayoutCents := 500000000
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 200000
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 0
        nashFounderMaxCents := 0
        totalDistributedCents := 1500000000 }

theorem b4_04 : b4_04Check = true := by
  decide

-- B4-05: Pari passu rank-0 shortfall (€10M / €21M across 3 equal series): exact 1-cent remainder dust assigned to lowest-index series s0
def b4_05Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 1000000000
        commonShares := 700000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 100000
            investedCents := 700000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 7000 }
        s1 :=
          { shares := 100000
            investedCents := 700000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 7000 }
        s2 :=
          { shares := 100000
            investedCents := 700000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 7000 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 0
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 0
        vsopPayoutCents := 0
        s0PayoutCents := 333333334
        s1PayoutCents := 333333333
        s2PayoutCents := 333333333
        s3PayoutCents := 0
        s0AdjShares := 100000
        s1AdjShares := 100000
        s2AdjShares := 100000
        s3AdjShares := 0
        nashFounderMinCents := 0
        nashFounderMaxCents := 0
        totalDistributedCents := 1000000000 }

theorem b4_05 : b4_05Check = true := by
  decide

-- B4-06: 4-tier seniority with 2x senior pref (s0): junior s2 converts (mask=4) while s0/s1/s3 keep preference
def b4_06Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 4000000000
        commonShares := 500000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 100000
            investedCents := 1000000000
            prefMultipleBps := 20000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 10000 }
        s1 :=
          { shares := 100000
            investedCents := 800000000
            prefMultipleBps := 10000
            seniorityRank := 1
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 8000 }
        s2 :=
          { shares := 200000
            investedCents := 200000000
            prefMultipleBps := 10000
            seniorityRank := 2
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 1000 }
        s3 :=
          { shares := 100000
            investedCents := 300000000
            prefMultipleBps := 10000
            seniorityRank := 3
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 3000 } }
    ==
      { selectedMask := 4
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 642857143
        vsopPayoutCents := 0
        s0PayoutCents := 2000000000
        s1PayoutCents := 800000000
        s2PayoutCents := 257142857
        s3PayoutCents := 300000000
        s0AdjShares := 100000
        s1AdjShares := 100000
        s2AdjShares := 200000
        s3AdjShares := 100000
        nashFounderMinCents := 642857143
        nashFounderMaxCents := 642857143
        totalDistributedCents := 4000000000 }

theorem b4_06 : b4_06Check = true := by
  decide

-- B4-07: Participating uncapped (pref_kind=1): s0 takes €5M 1x pref AND 20% of remaining €20M = €9M total (non-strategic, mask=0)
def b4_07Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 2500000000
        commonShares := 800000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 1
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 0
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 1600000000
        vsopPayoutCents := 0
        s0PayoutCents := 900000000
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 1600000000
        nashFounderMaxCents := 1600000000
        totalDistributedCents := 2500000000 }

theorem b4_07 : b4_07Check = true := by
  decide

-- B4-08: Participating capped (s0, 2.5x = €12.5M cap) saturating in C2 water-filling while uncapped s1 + common absorb residual
def b4_08Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 5000000000
        commonShares := 600000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 2
            capMultipleBps := 25000
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s1 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 1
            prefKind := 1
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 0
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 2437500000
        vsopPayoutCents := 0
        s0PayoutCents := 1250000000
        s1PayoutCents := 1312500000
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 200000
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 2437500000
        nashFounderMaxCents := 2437500000
        totalDistributedCents := 5000000000 }

theorem b4_08 : b4_08Check = true := by
  decide

-- B4-09: Participating capped crossover & 0-headroom saturation: s0 converts (25% of €76M > €10M cap, mask=1) while s1 (1x cap == 1x pref) pre-saturates at €4M
def b4_09Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 8000000000
        commonShares := 700000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 250000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 2
            capMultipleBps := 20000
            antiDilutionKind := 0
            issuePriceCents := 2000 }
        s1 :=
          { shares := 50000
            investedCents := 400000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 2
            capMultipleBps := 10000
            antiDilutionKind := 0
            issuePriceCents := 8000 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 2
        noPureNash := false
        commonPayoutCents := 5600000000
        vsopPayoutCents := 0
        s0PayoutCents := 2000000000
        s1PayoutCents := 400000000
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 250000
        s1AdjShares := 50000
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 5600000000
        nashFounderMaxCents := 5600000000
        totalDistributedCents := 8000000000 }

theorem b4_09 : b4_09Check = true := by
  decide

-- B4-10: Down-round BBWA (1): Series A issue price €20 -> €5 down round with €5M new money expands s0_adj_shares from 200k
def b4_10Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 3000000000
        commonShares := 800000
        vsopUnits := 100000
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := true
        downRoundPriceCents := 500
        downRoundNewMoneyCents := 500000000
        s0 :=
          { shares := 200000
            investedCents := 400000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 1
            issuePriceCents := 2000 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 1981368532
        vsopPayoutCents := 247671066
        s0PayoutCents := 770960402
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 311284
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 1981368532
        nashFounderMaxCents := 1981368532
        totalDistributedCents := 3000000000 }

theorem b4_10 : b4_10Check = true := by
  decide

-- B4-11: Down-round NBWA (2): excludes common & VSOP from A, yielding stronger dilution protection (more s0_adj_shares) than BBWA
def b4_11Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 3000000000
        commonShares := 800000
        vsopUnits := 100000
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := true
        downRoundPriceCents := 500
        downRoundNewMoneyCents := 500000000
        s0 :=
          { shares := 200000
            investedCents := 400000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 2
            issuePriceCents := 2000 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 1674418995
        vsopPayoutCents := 209302374
        s0PayoutCents := 1116278631
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 533333
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 1674418995
        nashFounderMaxCents := 1674418995
        totalDistributedCents := 3000000000 }

theorem b4_11 : b4_11Check = true := by
  decide

-- B4-12: Down-round FullRatchet (3): reprices all Series A shares to €5 down-round price (800,000 adj_shares)
def b4_12Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 3000000000
        commonShares := 800000
        vsopUnits := 100000
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := true
        downRoundPriceCents := 500
        downRoundNewMoneyCents := 500000000
        s0 :=
          { shares := 200000
            investedCents := 400000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 3
            issuePriceCents := 2000 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 1411764706
        vsopPayoutCents := 176470588
        s0PayoutCents := 1411764706
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 800000
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 1411764706
        nashFounderMaxCents := 1411764706
        totalDistributedCents := 3000000000 }

theorem b4_12 : b4_12Check = true := by
  decide

-- B4-13: Coupled 4-series (s0..s3): Seed (s0) & Series A (s1) convert (mask=3) while Series B 2x (s2) & Series C 1.5x (s3) stay preferred
def b4_13Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 6000000000
        commonShares := 500000
        vsopUnits := 0
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 150000
            investedCents := 150000000
            prefMultipleBps := 10000
            seniorityRank := 3
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 1000 }
        s1 :=
          { shares := 150000
            investedCents := 300000000
            prefMultipleBps := 10000
            seniorityRank := 2
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2000 }
        s2 :=
          { shares := 100000
            investedCents := 800000000
            prefMultipleBps := 20000
            seniorityRank := 1
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 8000 }
        s3 :=
          { shares := 100000
            investedCents := 1000000000
            prefMultipleBps := 15000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 10000 } }
    ==
      { selectedMask := 3
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 1812500000
        vsopPayoutCents := 0
        s0PayoutCents := 543750000
        s1PayoutCents := 543750000
        s2PayoutCents := 1600000000
        s3PayoutCents := 1500000000
        s0AdjShares := 150000
        s1AdjShares := 150000
        s2AdjShares := 100000
        s3AdjShares := 100000
        nashFounderMinCents := 1812500000
        nashFounderMaxCents := 1812500000
        totalDistributedCents := 6000000000 }

theorem b4_13 : b4_13Check = true := by
  decide

-- B4-14: Multi-NE regime (nash_count=2, mask=1 & mask=3) with €571,428.58 founder spread between nash_founder_min_cents and nash_founder_max_cents
def b4_14Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 5300000000
        commonShares := 600000
        vsopUnits := 200000
        vsopStrikeCentsPerUnit := 1500
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 300000
            investedCents := 800000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 20000
            antiDilutionKind := 0
            issuePriceCents := 2666 }
        s1 :=
          { shares := 300000
            investedCents := 600000000
            prefMultipleBps := 10000
            seniorityRank := 1
            prefKind := 2
            capMultipleBps := 20000
            antiDilutionKind := 0
            issuePriceCents := 2000 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 1
        nashCount := 2
        noPureNash := false
        commonPayoutCents := 2457142858
        vsopPayoutCents := 414285714
        s0PayoutCents := 1228571428
        s1PayoutCents := 1200000000
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 300000
        s1AdjShares := 300000
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 2400000000
        nashFounderMaxCents := 2457142858
        totalDistributedCents := 5300000000 }

theorem b4_14 : b4_14Check = true := by
  decide

-- B4-15: 4-series coupled water-filling + in-the-money continuous VSOP strike + dual ParticipatingCapped saturation
def b4_15Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 10000000000
        commonShares := 500000
        vsopUnits := 100000
        vsopStrikeCentsPerUnit := 2000
        vsopHurdleExitCents := 0
        vsopCliffHurdle := false
        vsopCliffBps := 0
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 150000
            investedCents := 300000000
            prefMultipleBps := 10000
            seniorityRank := 2
            prefKind := 2
            capMultipleBps := 20000
            antiDilutionKind := 0
            issuePriceCents := 2000 }
        s1 :=
          { shares := 150000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 1
            prefKind := 2
            capMultipleBps := 30000
            antiDilutionKind := 0
            issuePriceCents := 3333 }
        s2 :=
          { shares := 100000
            investedCents := 400000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 1
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 4000 }
        s3 :=
          { shares := 100000
            investedCents := 1500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 15000 } }
    ==
      { selectedMask := 1
        nashCount := 1
        noPureNash := false
        commonPayoutCents := 4013333334
        vsopPayoutCents := 580000000
        s0PayoutCents := 1204000000
        s1PayoutCents := 1500000000
        s2PayoutCents := 1202666666
        s3PayoutCents := 1500000000
        s0AdjShares := 150000
        s1AdjShares := 150000
        s2AdjShares := 100000
        s3AdjShares := 100000
        nashFounderMinCents := 4013333334
        nashFounderMaxCents := 4013333334
        totalDistributedCents := 10000000000 }

theorem b4_15 : b4_15Check = true := by
  decide

-- B4-16: Zero-proceeds boundary conservation (exit_proceeds_cents=0 -> total_distributed_cents=0, all payouts 0)
def b4_16Check : Bool :=
  evalWaterfallNash2026
      { exitProceedsCents := 0
        commonShares := 800000
        vsopUnits := 100000
        vsopStrikeCentsPerUnit := 0
        vsopHurdleExitCents := 1000000000
        vsopCliffHurdle := true
        vsopCliffBps := 1000
        downRoundActive := false
        downRoundPriceCents := 0
        downRoundNewMoneyCents := 0
        s0 :=
          { shares := 200000
            investedCents := 500000000
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 2500 }
        s1 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s2 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 }
        s3 :=
          { shares := 0
            investedCents := 0
            prefMultipleBps := 10000
            seniorityRank := 0
            prefKind := 0
            capMultipleBps := 0
            antiDilutionKind := 0
            issuePriceCents := 0 } }
    ==
      { selectedMask := 0
        nashCount := 2
        noPureNash := false
        commonPayoutCents := 0
        vsopPayoutCents := 0
        s0PayoutCents := 0
        s1PayoutCents := 0
        s2PayoutCents := 0
        s3PayoutCents := 0
        s0AdjShares := 200000
        s1AdjShares := 0
        s2AdjShares := 0
        s3AdjShares := 0
        nashFounderMinCents := 0
        nashFounderMaxCents := 0
        totalDistributedCents := 0 }

theorem b4_16 : b4_16Check = true := by
  decide

-- B4-17: GmbHG § 47(1) simple majority (>50%) excluding abstentions: 4,500 YES / 4,000 NO / 1,500 abstain -> 52.94% of cast passes
def b4_17Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 0
        eligibleSharesTotal := 10000
        votesYes := 4500
        votesNo := 4000
        votesAbstain := 1500
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := false
        notarized53_3 := false
        treuepflichtAbuseKleene := 0 }
    ==
      { eligibleVotesYes := 4500
        eligibleVotesNo := 4000
        eligibleVotesCast := 8500
        excludedConflictedVotes47_4 := 0
        yesShareBps := 5294
        requiredBps := 5001
        statutoryMajorityMet := true
        unanimity53_4Met := true
        notarialFormOk := true
        resolutionPassesLow := true
        resolutionPassesHigh := true
        penumbraActive := false }

theorem b4_17 : b4_17Check = true := by
  decide

-- B4-18: GmbHG § 47(4) Stimmverbot flip into § 53(2): conflicted votes (200 YES, 6,800 NO) excluded from both numerator & denominator -> 2,400 / 3,000 = 80.00% >= 75% passes
def b4_18Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 1
        eligibleSharesTotal := 10000
        votesYes := 2600
        votesNo := 7400
        votesAbstain := 0
        conflictedYes47_4 := 200
        conflictedNo47_4 := 6800
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := false
        notarized53_3 := true
        treuepflichtAbuseKleene := 0 }
    ==
      { eligibleVotesYes := 2400
        eligibleVotesNo := 600
        eligibleVotesCast := 3000
        excludedConflictedVotes47_4 := 7000
        yesShareBps := 8000
        requiredBps := 7500
        statutoryMajorityMet := true
        unanimity53_4Met := true
        notarialFormOk := true
        resolutionPassesLow := true
        resolutionPassesHigh := true
        penumbraActive := false }

theorem b4_18 : b4_18Check = true := by
  decide

-- B4-19: GmbHG § 53(2) exact 75.00% (7,500 / 10,000) charter amendment boundary passes
def b4_19Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 1
        eligibleSharesTotal := 10000
        votesYes := 7500
        votesNo := 2500
        votesAbstain := 0
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := false
        notarized53_3 := true
        treuepflichtAbuseKleene := 0 }
    ==
      { eligibleVotesYes := 7500
        eligibleVotesNo := 2500
        eligibleVotesCast := 10000
        excludedConflictedVotes47_4 := 0
        yesShareBps := 7500
        requiredBps := 7500
        statutoryMajorityMet := true
        unanimity53_4Met := true
        notarialFormOk := true
        resolutionPassesLow := true
        resolutionPassesHigh := true
        penumbraActive := false }

theorem b4_19 : b4_19Check = true := by
  decide

-- B4-20: GmbHG § 53(2) 1-vote shortfall (7,499 / 10,000 = 74.99% < 75.00%) fails
def b4_20Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 1
        eligibleSharesTotal := 10000
        votesYes := 7499
        votesNo := 2501
        votesAbstain := 0
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := false
        notarized53_3 := true
        treuepflichtAbuseKleene := 0 }
    ==
      { eligibleVotesYes := 7499
        eligibleVotesNo := 2501
        eligibleVotesCast := 10000
        excludedConflictedVotes47_4 := 0
        yesShareBps := 7499
        requiredBps := 7500
        statutoryMajorityMet := false
        unanimity53_4Met := true
        notarialFormOk := true
        resolutionPassesLow := false
        resolutionPassesHigh := false
        penumbraActive := false }

theorem b4_20 : b4_20Check = true := by
  decide

-- B4-21: GmbHG § 53(4) Leistungsvermehrung unanimity block: 90% YES fails because affected_minority_no_53_4=1 != 0
def b4_21Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 3
        eligibleSharesTotal := 10000
        votesYes := 9000
        votesNo := 1000
        votesAbstain := 0
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 1
        shaVetoTriggered := false
        notarized53_3 := true
        treuepflichtAbuseKleene := 0 }
    ==
      { eligibleVotesYes := 9000
        eligibleVotesNo := 1000
        eligibleVotesCast := 10000
        excludedConflictedVotes47_4 := 0
        yesShareBps := 9000
        requiredBps := 7500
        statutoryMajorityMet := false
        unanimity53_4Met := false
        notarialFormOk := true
        resolutionPassesLow := false
        resolutionPassesHigh := false
        penumbraActive := false }

theorem b4_21 : b4_21Check = true := by
  decide

-- B4-22: GmbHG §§ 53(3), 55 capital increase missing notarization block: 85% YES fails when notarized_53_3=false
def b4_22Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 4
        eligibleSharesTotal := 10000
        votesYes := 8500
        votesNo := 1500
        votesAbstain := 0
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := false
        notarized53_3 := false
        treuepflichtAbuseKleene := 0 }
    ==
      { eligibleVotesYes := 8500
        eligibleVotesNo := 1500
        eligibleVotesCast := 10000
        excludedConflictedVotes47_4 := 0
        yesShareBps := 8500
        requiredBps := 7500
        statutoryMajorityMet := false
        unanimity53_4Met := true
        notarialFormOk := false
        resolutionPassesLow := false
        resolutionPassesHigh := false
        penumbraActive := false }

theorem b4_22 : b4_22Check = true := by
  decide

-- B4-23: GmbHG § 60(1) Nr. 2 dissolution with SHA veto + BGH Girmes Treuepflicht Penumbra (kleene=1): passes_low=false, passes_high=true, penumbra_active=true
def b4_23Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 2
        eligibleSharesTotal := 10000
        votesYes := 8000
        votesNo := 2000
        votesAbstain := 0
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := true
        notarized53_3 := false
        treuepflichtAbuseKleene := 1 }
    ==
      { eligibleVotesYes := 8000
        eligibleVotesNo := 2000
        eligibleVotesCast := 10000
        excludedConflictedVotes47_4 := 0
        yesShareBps := 8000
        requiredBps := 7500
        statutoryMajorityMet := true
        unanimity53_4Met := true
        notarialFormOk := true
        resolutionPassesLow := false
        resolutionPassesHigh := true
        penumbraActive := true }

theorem b4_23 : b4_23Check = true := by
  decide

-- B4-24: GmbHG § 53(2) SHA veto overridden by BGH Girmes CoreTrue Treuepflicht abuse (kleene=2): passes_low=true, passes_high=true, penumbra_active=false
def b4_24Check : Bool :=
  evalGmbhgGovernance2026
      { resolutionKind := 1
        eligibleSharesTotal := 10000
        votesYes := 8000
        votesNo := 2000
        votesAbstain := 0
        conflictedYes47_4 := 0
        conflictedNo47_4 := 0
        conflictedAbstain47_4 := 0
        charterSupermajorityBps := 0
        affectedMinorityNo53_4 := 0
        shaVetoTriggered := true
        notarized53_3 := true
        treuepflichtAbuseKleene := 2 }
    ==
      { eligibleVotesYes := 8000
        eligibleVotesNo := 2000
        eligibleVotesCast := 10000
        excludedConflictedVotes47_4 := 0
        yesShareBps := 8000
        requiredBps := 7500
        statutoryMajorityMet := true
        unanimity53_4Met := true
        notarialFormOk := true
        resolutionPassesLow := true
        resolutionPassesHigh := true
        penumbraActive := false }

theorem b4_24 : b4_24Check = true := by
  decide

def b4FixtureCount : Nat := 24

def verifyBanger4Witnesses : Bool :=
  b4_01Check && b4_02Check && b4_03Check && b4_04Check && b4_05Check && b4_06Check && b4_07Check && b4_08Check && b4_09Check && b4_10Check && b4_11Check && b4_12Check && b4_13Check && b4_14Check && b4_15Check && b4_16Check && b4_17Check && b4_18Check && b4_19Check && b4_20Check && b4_21Check && b4_22Check && b4_23Check && b4_24Check

end NormVM.Banger4Witnesses

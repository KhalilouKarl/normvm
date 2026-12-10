-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.CorpEBilanz2026

namespace NormVM.Banger3Witnesses

open NormVM.CorpEBilanz2026

-- B3-01: HGB § 268(8) S. 1: self-created intangibles minus DTL blocks €35k of €60k pool -> €25k max dividend; €30k planned illegal
theorem b3_01 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 8500000
        freeRevenueReservesCents := 2000000
        retainedEarningsCents := 0
        netIncomeCents := 4000000
        plannedDividendCents := 3000000
        selfCreatedIntangiblesCents := 5000000
        dtlForIntangiblesCents := 1500000
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 3500000
        availablePool2688Cents := 6000000
        maxDividend2688Cents := 2500000
        maxDividend30LowCents := 6000000
        maxDividend30HighCents := 6000000
        maxLegalDividendLowCents := 2500000
        maxLegalDividendHighCents := 2500000
        plannedDividendLegalLow := false
        plannedDividendLegalHigh := false
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-02: HGB § 268(8) S. 2 + S. 1: DTA > DTL excess (€28k) + net intangibles (€7k) = €35k blocked; €15k max legal boundary
theorem b3_02 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 7500000
        freeRevenueReservesCents := 3000000
        retainedEarningsCents := 0
        netIncomeCents := 2000000
        plannedDividendCents := 1500000
        selfCreatedIntangiblesCents := 1000000
        dtlForIntangiblesCents := 300000
        dtaTotalCents := 4000000
        dtlTotalCents := 1200000
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 3500000
        availablePool2688Cents := 5000000
        maxDividend2688Cents := 1500000
        maxDividend30LowCents := 5000000
        maxDividend30HighCents := 5000000
        maxLegalDividendLowCents := 1500000
        maxLegalDividendHighCents := 1500000
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-03: HGB § 268(8) S. 3 × § 246(2) S. 2: plan assets excess minus DTL blocks €14k of €20k pool; €6,000.01 planned breaches by 1 Cent
theorem b3_03 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 4500000
        freeRevenueReservesCents := 1000000
        retainedEarningsCents := 0
        netIncomeCents := 1000000
        plannedDividendCents := 600001
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 2000000
        dtlForPlanAssetsCents := 600000
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 1400000
        availablePool2688Cents := 2000000
        maxDividend2688Cents := 600000
        maxDividend30LowCents := 2000000
        maxDividend30HighCents := 2000000
        maxLegalDividendLowCents := 600000
        maxLegalDividendHighCents := 600000
        plannedDividendLegalLow := false
        plannedDividendLegalHigh := false
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-04: GmbHG § 30(1) S. 1 breach: €30k total equity - €25k Stammkapital = €5k cap despite €25k distributable reserves; €10k planned illegal
theorem b3_04 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 3000000
        freeRevenueReservesCents := 2000000
        retainedEarningsCents := 0
        netIncomeCents := 500000
        plannedDividendCents := 1000000
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 2500000
        maxDividend2688Cents := 2500000
        maxDividend30LowCents := 500000
        maxDividend30HighCents := 500000
        maxLegalDividendLowCents := 500000
        maxLegalDividendHighCents := 500000
        plannedDividendLegalLow := false
        plannedDividendLegalHigh := false
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-05: GmbHG § 30(1) S. 2 × § 291 AktG BGAV exemption lifts § 30(1) cap from €5k to €30k -> €25k pool governs, €10k legal
theorem b3_05 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 3000000
        freeRevenueReservesCents := 2000000
        retainedEarningsCents := 0
        netIncomeCents := 500000
        plannedDividendCents := 1000000
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := true
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 2500000
        maxDividend2688Cents := 2500000
        maxDividend30LowCents := 3000000
        maxDividend30HighCents := 3000000
        maxLegalDividendLowCents := 2500000
        maxLegalDividendHighCents := 2500000
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-06: GmbHG § 30(1) S. 2 vollwertiger Gegenleistungsanspruch Tier-2 Kleene PENUMBRA (1): interval [€5k, €25k] legal cap, penumbra_active=true
theorem b3_06 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 3000000
        freeRevenueReservesCents := 2000000
        retainedEarningsCents := 0
        netIncomeCents := 500000
        plannedDividendCents := 1000000
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 1
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 2500000
        maxDividend2688Cents := 2500000
        maxDividend30LowCents := 500000
        maxDividend30HighCents := 3000000
        maxLegalDividendLowCents := 500000
        maxLegalDividendHighCents := 2500000
        plannedDividendLegalLow := false
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := true } := by
  decide

-- B3-07: GmbHG § 5a(3)&(4) UG (€1k Stammkapital): 25% reserve on €10k - €2k Verlustvortrag = €2k; drohende ZU triggers § 5a(4) meeting
theorem b3_07 :
    evalCorpEBilanz2026
      { isUg5a := true
        stammkapitalCents := 100000
        totalEquityCents := 900000
        freeRevenueReservesCents := 0
        retainedEarningsCents := -200000
        netIncomeCents := 1000000
        plannedDividendCents := 600000
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := true
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 200000
        blocked2688Cents := 0
        availablePool2688Cents := 600000
        maxDividend2688Cents := 600000
        maxDividend30LowCents := 800000
        maxDividend30HighCents := 800000
        maxLegalDividendLowCents := 600000
        maxLegalDividendHighCents := 600000
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := true
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-08: GmbHG § 5a(5) upgrade at €25,000 Stammkapital: turns OFF 25% § 5a(3) reserve and § 5a(4) meeting despite retained UG label & Gewinnvortrag
theorem b3_08 :
    evalCorpEBilanz2026
      { isUg5a := true
        stammkapitalCents := 2500000
        totalEquityCents := 4000000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 500000
        netIncomeCents := 1000000
        plannedDividendCents := 1500000
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := true
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 1500000
        maxDividend2688Cents := 1500000
        maxDividend30LowCents := 1500000
        maxDividend30HighCents := 1500000
        maxLegalDividendLowCents := 1500000
        maxLegalDividendHighCents := 1500000
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-09: GmbHG § 49(3) exact 50% boundary: total_equity (€12,500) == stammkapital / 2 -> loss_half_capital_49_3 = false
theorem b3_09 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 1250000
        freeRevenueReservesCents := 0
        retainedEarningsCents := -1250000
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-10: GmbHG § 49(3) 1 Cent below 50% boundary: total_equity (€12,499.99) < stammkapital / 2 -> loss_half_capital_49_3 = true
theorem b3_10 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 1249999
        freeRevenueReservesCents := 0
        retainedEarningsCents := -1250001
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := true
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-11: InsO § 19(2) S. 2 × § 39(2) qualified subordinated shareholder loan (€30k) rescues €100k assets vs €120k total liabilities -> 0d
theorem b3_11 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 2500000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 0
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 12000000
        subordinatedShareholderLoans392Cents := 3000000
        fortfuehrungsprognose12mKleene := 0
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-12: InsO § 19(2) S. 1 overindebted balance (€100k < €110k) rescued by CoreTrue (2) positive 12m Fortführungsprognose -> 0d
theorem b3_12 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 2500000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 0
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 12000000
        subordinatedShareholderLoans392Cents := 1000000
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := true
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-13: InsO § 19(2) S. 1 overindebted balance (€100k < €110k) with Penumbra (1) Fortführungsprognose -> [0, 42] days interval
theorem b3_13 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 2500000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 0
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 12000000
        subordinatedShareholderLoans392Cents := 1000000
        fortfuehrungsprognose12mKleene := 1
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := true
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := true
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 42
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := true } := by
  decide

-- B3-14: InsO § 17 × BGH IX ZR 123/04 (1000 bps for 21d -> 21d) dominates InsO § 19 (42d) under § 15a Abs. 1 -> [21, 21] days
theorem b3_14 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 2500000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 0
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 12000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 0
        liquidityGapBps := 1000
        liquidityGapDays := 21
        drohendeZu18 := false
        umwstg22FmvCents := 0
        umwstg22CostsCents := 0
        umwstg22BookCents := 0
        umwstg22ElapsedYears := 0 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := true
        insolvency17Illiquid := true
        insolvency19Low := true
        insolvency19High := true
        filingDeadlineDaysMin := 21
        filingDeadlineDaysMax := 21
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

-- B3-15: UmwStG § 22(1) 1/7 step cliff at elapsed_years=6: (€7M - €100k - €2M) * 1/7 = €700k Einbringungsgewinn I
theorem b3_15 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 2500000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 0
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 700000000
        umwstg22CostsCents := 10000000
        umwstg22BookCents := 200000000
        umwstg22ElapsedYears := 6 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 70000000
        penumbraActive := false } := by
  decide

-- B3-16: UmwStG § 22(1) 1/7 step cliff at elapsed_years=7: lockup expired -> €0 Einbringungsgewinn I
theorem b3_16 :
    evalCorpEBilanz2026
      { isUg5a := false
        stammkapitalCents := 2500000
        totalEquityCents := 2500000
        freeRevenueReservesCents := 0
        retainedEarningsCents := 0
        netIncomeCents := 0
        plannedDividendCents := 0
        selfCreatedIntangiblesCents := 0
        dtlForIntangiblesCents := 0
        dtaTotalCents := 0
        dtlTotalCents := 0
        planAssetsExcess246Cents := 0
        dtlForPlanAssetsCents := 0
        hasBgav291 := false
        vollwertigCounterclaimKleene := 0
        totalAssetsInsolvencyCents := 10000000
        totalLiabilitiesCents := 5000000
        subordinatedShareholderLoans392Cents := 0
        fortfuehrungsprognose12mKleene := 2
        liquidityGapBps := 0
        liquidityGapDays := 0
        drohendeZu18 := false
        umwstg22FmvCents := 700000000
        umwstg22CostsCents := 10000000
        umwstg22BookCents := 200000000
        umwstg22ElapsedYears := 7 }
    =
      { ugMandatoryReserve5aCents := 0
        blocked2688Cents := 0
        availablePool2688Cents := 0
        maxDividend2688Cents := 0
        maxDividend30LowCents := 0
        maxDividend30HighCents := 0
        maxLegalDividendLowCents := 0
        maxLegalDividendHighCents := 0
        plannedDividendLegalLow := true
        plannedDividendLegalHigh := true
        lossHalfCapital493 := false
        ugMeeting5a4 := false
        overindebtedBalance19 := false
        insolvency17Illiquid := false
        insolvency19Low := false
        insolvency19High := false
        filingDeadlineDaysMin := 0
        filingDeadlineDaysMax := 0
        umwstg22EinbringungsgewinnICents := 0
        penumbraActive := false } := by
  decide

def b3FixtureCount : Nat := 16

end NormVM.Banger3Witnesses

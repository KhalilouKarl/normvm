-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.ErbStG2026
import NormVM.CliffMap2026
import NormVM.TaxTransfer2026

namespace NormVM.Banger2Witnesses

open NormVM.ErbStG2026
open NormVM.CliffMap2026
open NormVM.TaxTransfer2026

-- B2-01: § 13c Abs. 1 S. 2 pre-cliff €89,999,999 Option (15% relief)
theorem b2_01 :
    evalErbStG2026
      { gemeinerWertCents := 8999999900
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 8999999900
        begAfterVorwegCents := 8999999900
        harmfulVwCents := 0
        verschonungBps := 1500
        abzugsbetragCents := 0
        taxableBegCents := 7649999915
        taxableErwerbCents := 7609990000
        tarifTaxCents := 2282997000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 2282997000
        taxLowCents := 2282997000
        taxHighCents := 2282997000
        begLowCents := 8999999900
        begHighCents := 8999999900
        effectiveTaxRateBps := 2536
        privateBenchmarkTaxCents := 2687997000
        taxPrivilegeDeltaCents := 405000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-02: § 13c Abs. 1 S. 2 hard €90,000,000 Option cliff (+€4,050,030 tax jump for +€1)
theorem b2_02 :
    evalErbStG2026
      { gemeinerWertCents := 9000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 9000000000
        begAfterVorwegCents := 9000000000
        harmfulVwCents := 0
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 9000000000
        taxableErwerbCents := 8960000000
        tarifTaxCents := 2688000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 2688000000
        taxLowCents := 2688000000
        taxHighCents := 2688000000
        begLowCents := 9000000000
        begHighCents := 9000000000
        effectiveTaxRateBps := 2986
        privateBenchmarkTaxCents := 2688000000
        taxPrivilegeDeltaCents := 0
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := false
        isPolicyScenarioModel := false } := by
  decide

-- B2-03: § 13a -> § 13c €26,000,001 Regelverschonung entry (85%, 0 full €750k steps)
theorem b2_03 :
    evalErbStG2026
      { gemeinerWertCents := 2600000100
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 2600000100
        begAfterVorwegCents := 2600000100
        harmfulVwCents := 0
        verschonungBps := 8500
        abzugsbetragCents := 0
        taxableBegCents := 390000015
        taxableErwerbCents := 350000000
        tarifTaxCents := 66500000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 66500000
        taxLowCents := 66500000
        taxHighCents := 66500000
        begLowCents := 2600000100
        begHighCents := 2600000100
        effectiveTaxRateBps := 255
        privateBenchmarkTaxCents := 691200000
        taxPrivilegeDeltaCents := 624700000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-04: § 13c first full €750k step at €26,750,000 Regelverschonung (85% -> 84%, +€50,844 jump vs €26,749,999)
theorem b2_04 :
    evalErbStG2026
      { gemeinerWertCents := 2675000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 2675000000
        begAfterVorwegCents := 2675000000
        harmfulVwCents := 0
        verschonungBps := 8400
        abzugsbetragCents := 0
        taxableBegCents := 428000000
        taxableErwerbCents := 388000000
        tarifTaxCents := 73720000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 73720000
        taxLowCents := 73720000
        taxHighCents := 73720000
        begLowCents := 2675000000
        begHighCents := 2675000000
        effectiveTaxRateBps := 275
        privateBenchmarkTaxCents := 719500000
        taxPrivilegeDeltaCents := 645780000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-05: § 13b Abs. 2 S. 2 StatutoryLiteral 90.0% gross VW fails 90%-test (€7,020,000 tax)
theorem b2_05 :
    evalErbStG2026
      { gemeinerWertCents := 2000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 1800000000
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 1400000000
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 640000000
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 0
        begAfterVorwegCents := 0
        harmfulVwCents := 2000000000
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 0
        taxableErwerbCents := 2600000000
        tarifTaxCents := 702000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 702000000
        taxLowCents := 702000000
        taxHighCents := 702000000
        begLowCents := 0
        begHighCents := 0
        effectiveTaxRateBps := 2659
        privateBenchmarkTaxCents := 702000000
        taxPrivilegeDeltaCents := 0
        fails90Test := true
        option20Ok := false
        penumbraActive := false
        art3GgPrivilegeWitness := false
        isPolicyScenarioModel := false } := by
  decide

-- B2-06: BFH II R 49/21 debt-netted 90%-test passes (€1,140,000 tax, -€5,880,000 cliff vs B2-05)
theorem b2_06 :
    evalErbStG2026
      { gemeinerWertCents := 2000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 1800000000
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 1400000000
        schulden3yAvgCents := 0
        ninetyPctMode := 1
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 640000000
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 2000000000
        begAfterVorwegCents := 2000000000
        harmfulVwCents := 0
        verschonungBps := 10000
        abzugsbetragCents := 0
        taxableBegCents := 0
        taxableErwerbCents := 600000000
        tarifTaxCents := 114000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 114000000
        taxLowCents := 114000000
        taxHighCents := 114000000
        begLowCents := 2000000000
        begHighCents := 2000000000
        effectiveTaxRateBps := 431
        privateBenchmarkTaxCents := 702000000
        taxPrivilegeDeltaCents := 588000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-07: BFH II R 49/21 + Kleene PENUMBRA on Hauptzweck (§ 13b Abs. 4 Nr. 5 S. 4): [€1.14M, €7.02M] interval
theorem b2_07 :
    evalErbStG2026
      { gemeinerWertCents := 2000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 1800000000
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 1400000000
        schulden3yAvgCents := 0
        ninetyPctMode := 1
        hauptzweckKleene := 1
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 640000000
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 2000000000
        begAfterVorwegCents := 2000000000
        harmfulVwCents := 0
        verschonungBps := 10000
        abzugsbetragCents := 0
        taxableBegCents := 0
        taxableErwerbCents := 600000000
        tarifTaxCents := 114000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 114000000
        taxLowCents := 114000000
        taxHighCents := 702000000
        begLowCents := 0
        begHighCents := 2000000000
        effectiveTaxRateBps := 431
        privateBenchmarkTaxCents := 702000000
        taxPrivilegeDeltaCents := 588000000
        fails90Test := false
        option20Ok := true
        penumbraActive := true
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-08: § 13a Abs. 10 exactly 20.00% VW qualifies for 100% Optionsverschonung (€152,000 tax)
theorem b2_08 :
    evalErbStG2026
      { gemeinerWertCents := 1000000000
        vw1To4NonYoungCents := 200000000
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 880000000
        begAfterVorwegCents := 880000000
        harmfulVwCents := 120000000
        verschonungBps := 10000
        abzugsbetragCents := 0
        taxableBegCents := 0
        taxableErwerbCents := 80000000
        tarifTaxCents := 15200000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 15200000
        taxLowCents := 15200000
        taxHighCents := 15200000
        begLowCents := 880000000
        begHighCents := 880000000
        effectiveTaxRateBps := 152
        privateBenchmarkTaxCents := 220800000
        taxPrivilegeDeltaCents := 205600000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-09: § 13a Abs. 10 20.001% VW (+€100) fails Option & falls back to 85% Regelverschonung (BFH II R 25/20)
theorem b2_09 :
    evalErbStG2026
      { gemeinerWertCents := 1000000000
        vw1To4NonYoungCents := 200010000
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 879989000
        begAfterVorwegCents := 879989000
        harmfulVwCents := 120011000
        verschonungBps := 8500
        abzugsbetragCents := 0
        taxableBegCents := 131998350
        taxableErwerbCents := 212000000
        tarifTaxCents := 40280000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 40280000
        taxLowCents := 40280000
        taxHighCents := 40280000
        begLowCents := 879989000
        begHighCents := 879989000
        effectiveTaxRateBps := 402
        privateBenchmarkTaxCents := 220800000
        taxPrivilegeDeltaCents := 180520000
        fails90Test := false
        option20Ok := false
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-10: Mittelstand €10M Regelverschonung (85%): €209,000 tax vs €1,824,000 private benchmark (Art. 3 GG witness)
theorem b2_10 :
    evalErbStG2026
      { gemeinerWertCents := 1000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 1000000000
        begAfterVorwegCents := 1000000000
        harmfulVwCents := 0
        verschonungBps := 8500
        abzugsbetragCents := 0
        taxableBegCents := 150000000
        taxableErwerbCents := 110000000
        tarifTaxCents := 20900000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 20900000
        taxLowCents := 20900000
        taxHighCents := 20900000
        begLowCents := 1000000000
        begHighCents := 1000000000
        effectiveTaxRateBps := 209
        privateBenchmarkTaxCents := 220800000
        taxPrivilegeDeltaCents := 199900000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-11: Billionaire €100M business via § 28a (€0 private wealth): €0 tax vs €29,880,000 private heir benchmark
theorem b2_11 :
    evalErbStG2026
      { gemeinerWertCents := 10000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := true
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 10000000000
        begAfterVorwegCents := 10000000000
        harmfulVwCents := 0
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 10000000000
        taxableErwerbCents := 9960000000
        tarifTaxCents := 2988000000
        entlastung19aCents := 0
        erlass28aCents := 2988000000
        finalTaxCents := 0
        taxLowCents := 0
        taxHighCents := 0
        begLowCents := 10000000000
        begHighCents := 10000000000
        effectiveTaxRateBps := 0
        privateBenchmarkTaxCents := 2988000000
        taxPrivilegeDeltaCents := 2988000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-12: § 28a with €10M existing private wealth: 50% (€5,000,000) tax payable, €24,880,000 remitted
theorem b2_12 :
    evalErbStG2026
      { gemeinerWertCents := 10000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := true
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 1000000000
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 10000000000
        begAfterVorwegCents := 10000000000
        harmfulVwCents := 0
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 10000000000
        taxableErwerbCents := 9960000000
        tarifTaxCents := 2988000000
        entlastung19aCents := 0
        erlass28aCents := 2488000000
        finalTaxCents := 500000000
        taxLowCents := 500000000
        taxHighCents := 500000000
        begLowCents := 10000000000
        begHighCents := 10000000000
        effectiveTaxRateBps := 500
        privateBenchmarkTaxCents := 2988000000
        taxPrivilegeDeltaCents := 2488000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-13: § 13b Abs. 9 S. 3 Verbund aggregation across 3 entities (100%/100%/50%) + €2,000,000 intercompany loan elimination
theorem b2_13 :
    evalVerbund13b9
      { entities := [
          { shareBps := 10000
            gemeinerWertCents := 1000000000
            vw1To4NonYoungCents := 50000000
            jungesVwCents := 0
            finanzmittelNonYoungCents := 300000000
            jungeFmCents := 0
            altersvorsorgeCents := 0
            altersvorsorgeSchuldenCents := 0
            schuldenCents := 100000000
            schulden3yAvgCents := 120000000 },
          { shareBps := 10000
            gemeinerWertCents := 2000000000
            vw1To4NonYoungCents := 100000000
            jungesVwCents := 40000000
            finanzmittelNonYoungCents := 250000000
            jungeFmCents := 0
            altersvorsorgeCents := 0
            altersvorsorgeSchuldenCents := 0
            schuldenCents := 250000000
            schulden3yAvgCents := 260000000 },
          { shareBps := 5000
            gemeinerWertCents := 1000000000
            vw1To4NonYoungCents := 80000000
            jungesVwCents := 0
            finanzmittelNonYoungCents := 200000000
            jungeFmCents := 20000000
            altersvorsorgeCents := 60000000
            altersvorsorgeSchuldenCents := 60000000
            schuldenCents := 100000000
            schulden3yAvgCents := 100000000 },
          { shareBps := 0
            gemeinerWertCents := 0
            vw1To4NonYoungCents := 0
            jungesVwCents := 0
            finanzmittelNonYoungCents := 0
            jungeFmCents := 0
            altersvorsorgeCents := 0
            altersvorsorgeSchuldenCents := 0
            schuldenCents := 0
            schulden3yAvgCents := 0 }
        ]
        intercompanyLoanCents := 200000000
        intercompanyCommonShareBps := 10000 }
    =
      { gemeinerWertCents := 3500000000
        vw1To4NonYoungCents := 190000000
        jungesVwCents := 40000000
        finanzmittelNonYoungCents := 450000000
        jungeFmCents := 10000000
        altersvorsorgeCents := 30000000
        altersvorsorgeSchuldenCents := 30000000
        schuldenCents := 200000000
        schulden3yAvgCents := 430000000
        eliminatedLoanCents := 200000000 } := by
  decide

-- B2-14: § 13b Abs. 7 & 8: young VW/FM non-netting + 3y debt cap (€2.5M) + Abs. 3 pension exclusion + 10% unschaedliches VW
theorem b2_14 :
    evalErbStG2026
      { gemeinerWertCents := 1000000000
        vw1To4NonYoungCents := 120000000
        jungesVwCents := 50000000
        finanzmittelNonYoungCents := 200000000
        jungeFmCents := 30000000
        altersvorsorgeCents := 40000000
        altersvorsorgeSchuldenCents := 40000000
        schuldenCents := 300000000
        schulden3yAvgCents := 250000000
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 886285713
        begAfterVorwegCents := 886285713
        harmfulVwCents := 113714287
        verschonungBps := 8500
        abzugsbetragCents := 0
        taxableBegCents := 132942857
        taxableErwerbCents := 206650000
        tarifTaxCents := 39263500
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 39263500
        taxLowCents := 39263500
        taxHighCents := 39263500
        begLowCents := 886285713
        begHighCents := 886285713
        effectiveTaxRateBps := 392
        privateBenchmarkTaxCents := 220800000
        taxPrivilegeDeltaCents := 181536500
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-15: § 13a Abs. 2 (€150k Abzugsbetrag taper -> €120k) & Abs. 9 (30% Vorwegabschlag) with Tier-2 Kleene PENUMBRA
theorem b2_15 :
    evalErbStG2026
      { gemeinerWertCents := 200000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 3000
        vorwegPracticeKleene := 1
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 50000000
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 200000000
        begAfterVorwegCents := 140000000
        harmfulVwCents := 0
        verschonungBps := 8500
        abzugsbetragCents := 12000000
        taxableBegCents := 9000000
        taxableErwerbCents := 19000000
        tarifTaxCents := 2090000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 2090000
        taxLowCents := 2090000
        taxHighCents := 4550000
        begLowCents := 200000000
        begHighCents := 200000000
        effectiveTaxRateBps := 83
        privateBenchmarkTaxCents := 39900000
        taxPrivilegeDeltaCents := 37810000
        fails90Test := false
        option20Ok := true
        penumbraActive := true
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-16: § 19 Abs. 3 lit. a Härteausgleich (50% cap) at €75,100 taxable StKl I: €5,300 vs €8,261 raw
theorem b2_16 :
    evalErbStG2026
      { gemeinerWertCents := 0
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 47510000
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 0
        begAfterVorwegCents := 0
        harmfulVwCents := 0
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 0
        taxableErwerbCents := 7510000
        tarifTaxCents := 530000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 530000
        taxLowCents := 530000
        taxHighCents := 530000
        begLowCents := 0
        begHighCents := 0
        effectiveTaxRateBps := 111
        privateBenchmarkTaxCents := 530000
        taxPrivilegeDeltaCents := 0
        fails90Test := true
        option20Ok := false
        penumbraActive := false
        art3GgPrivilegeWitness := false
        isPolicyScenarioModel := false } := by
  decide

-- B2-17: § 19a StKl III -> StKl I proportional business relief + § 19 Abs. 3 lit. b (75% cap) at €40M Regelverschonung
theorem b2_17 :
    evalErbStG2026
      { gemeinerWertCents := 4000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 3
        personalExemptionKind := 4
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 4000000000
        begAfterVorwegCents := 4000000000
        harmfulVwCents := 0
        verschonungBps := 6700
        abzugsbetragCents := 0
        taxableBegCents := 1320000000
        taxableErwerbCents := 1318000000
        tarifTaxCents := 659000000
        entlastung19aCents := 351000000
        erlass28aCents := 0
        finalTaxCents := 308000000
        taxLowCents := 308000000
        taxHighCents := 308000000
        begLowCents := 4000000000
        begHighCents := 4000000000
        effectiveTaxRateBps := 770
        privateBenchmarkTaxCents := 1999000000
        taxPrivilegeDeltaCents := 1691000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := false } := by
  decide

-- B2-18: § 14 10-year aggregation + § 14 Abs. 3 50% cap (€75k Härteausgleich tax capped at €50k = 50% of €100k)
theorem b2_18 :
    evalErbStG2026
      { gemeinerWertCents := 0
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := false
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 2
        personalExemptionKind := 4
        nonBusinessNetCents := 10000000
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 2602000000
        prior10yActualTaxCents := 1040000000
        reformScenario := 0 }
    =
      { beguenstigtesVermoegenCents := 0
        begAfterVorwegCents := 0
        harmfulVwCents := 0
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 0
        taxableErwerbCents := 2610000000
        tarifTaxCents := 5000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 5000000
        taxLowCents := 5000000
        taxHighCents := 5000000
        begLowCents := 0
        begHighCents := 0
        effectiveTaxRateBps := 5000
        privateBenchmarkTaxCents := 5000000
        taxPrivilegeDeltaCents := 0
        fails90Test := true
        option20Ok := false
        penumbraActive := false
        art3GgPrivilegeWitness := false
        isPolicyScenarioModel := false } := by
  decide

-- B2-19: Karlsruhe-2027 Model 1 (POLICY_SCENARIO_MODEL): SpdLifetimeCapModel €5M cap + 30% flat above on €100M (€28.38M)
theorem b2_19 :
    evalErbStG2026
      { gemeinerWertCents := 10000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 1 }
    =
      { beguenstigtesVermoegenCents := 10000000000
        begAfterVorwegCents := 10000000000
        harmfulVwCents := 0
        verschonungBps := 500
        abzugsbetragCents := 0
        taxableBegCents := 9500000000
        taxableErwerbCents := 9460000000
        tarifTaxCents := 2838000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 2838000000
        taxLowCents := 2838000000
        taxHighCents := 2838000000
        begLowCents := 10000000000
        begHighCents := 10000000000
        effectiveTaxRateBps := 2838
        privateBenchmarkTaxCents := 2988000000
        taxPrivilegeDeltaCents := 150000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := true } := by
  decide

-- B2-20: Karlsruhe-2027 Model 2 (POLICY_SCENARIO_MODEL): Flat10PctBroadBaseModel 10% flat above § 16 on €100M (€9.96M)
theorem b2_20 :
    evalErbStG2026
      { gemeinerWertCents := 10000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 2 }
    =
      { beguenstigtesVermoegenCents := 10000000000
        begAfterVorwegCents := 10000000000
        harmfulVwCents := 0
        verschonungBps := 0
        abzugsbetragCents := 0
        taxableBegCents := 10000000000
        taxableErwerbCents := 9960000000
        tarifTaxCents := 996000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 996000000
        taxLowCents := 996000000
        taxHighCents := 996000000
        begLowCents := 10000000000
        begHighCents := 10000000000
        effectiveTaxRateBps := 996
        privateBenchmarkTaxCents := 2988000000
        taxPrivilegeDeltaCents := 1992000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := true } := by
  decide

-- B2-21: Karlsruhe-2027 Model 3 (POLICY_SCENARIO_MODEL): CappedReliefNo28aModel €26M relief cap & no § 28a on €100M (€22.08M)
theorem b2_21 :
    evalErbStG2026
      { gemeinerWertCents := 10000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 3 }
    =
      { beguenstigtesVermoegenCents := 10000000000
        begAfterVorwegCents := 10000000000
        harmfulVwCents := 0
        verschonungBps := 2600
        abzugsbetragCents := 0
        taxableBegCents := 7400000000
        taxableErwerbCents := 7360000000
        tarifTaxCents := 2208000000
        entlastung19aCents := 0
        erlass28aCents := 0
        finalTaxCents := 2208000000
        taxLowCents := 2208000000
        taxHighCents := 2208000000
        begLowCents := 10000000000
        begHighCents := 10000000000
        effectiveTaxRateBps := 2208
        privateBenchmarkTaxCents := 2988000000
        taxPrivilegeDeltaCents := 780000000
        fails90Test := false
        option20Ok := true
        penumbraActive := false
        art3GgPrivilegeWitness := true
        isPolicyScenarioModel := true } := by
  decide

-- B2-22: CliffMap-DE SolzG §§ 3-4 VZ 2026 threshold: €7,987/mo single -> ESt €20,350 <= €20,350 Freigrenze -> SolZ €0
theorem b2_22 :
    evalCliffMap2026
      { household :=
          { monthlyGrossCents := 798700
            adults := 1
            children05 := 0
            children613 := 0
            children1417 := 0
            mietenstufe := 4
            actualColdRentCents := 70000
            heatingCents := 10000
            socialSecBps := 2050
            kizMaxPerChildCents := 29700
            parentHousingShareBps := 7700
            paysKv := true
            paysRv := true
            wogg213AbusePenumbra := 0 }
        singleParent24b := false }
    =
      { entlastung24bAnnualCents := 0
        zveEur := 74966
        annualEstEur := 20350
        monthlyEstCents := 169583
        solzThresholdCents := 2035000
        annualSolzCents := 0
        monthlySolzCents := 0
        solzInMilderungszone := false
        monthlySocialSecCents := 163733
        kindergeldCents := 0
        sgb2FreibetragCents := 34800
        sgb2CountableCents := 430584
        woggEligibleRentCents := 64060
        woggCountableCents := 551915
        woggLowCents := 0
        woggHighCents := 0
        woggCents := 0
        kizCents := 0
        sgb2Cents := 0
        netDisposableCents := 465384
        kizEligible := false
        kizLowCents := 0
        kizHighCents := 0
        sgb2LowCents := 0
        sgb2HighCents := 0
        netLowCents := 465384
        netHighCents := 465384
        kizEligibleLow := false
        kizEligibleHigh := false } := by
  decide

-- B2-23: CliffMap-DE SolzG §§ 3-4 Milderungszone + § 4 S. 3 cent truncation: €7,988/mo -> ESt €20,353 -> SolZ 35 cents
theorem b2_23 :
    evalCliffMap2026
      { household :=
          { monthlyGrossCents := 798800
            adults := 1
            children05 := 0
            children613 := 0
            children1417 := 0
            mietenstufe := 4
            actualColdRentCents := 70000
            heatingCents := 10000
            socialSecBps := 2050
            kizMaxPerChildCents := 29700
            parentHousingShareBps := 7700
            paysKv := true
            paysRv := true
            wogg213AbusePenumbra := 0 }
        singleParent24b := false }
    =
      { entlastung24bAnnualCents := 0
        zveEur := 74975
        annualEstEur := 20353
        monthlyEstCents := 169608
        solzThresholdCents := 2035000
        annualSolzCents := 35
        monthlySolzCents := 2
        solzInMilderungszone := true
        monthlySocialSecCents := 163754
        kindergeldCents := 0
        sgb2FreibetragCents := 34800
        sgb2CountableCents := 430636
        woggEligibleRentCents := 64060
        woggCountableCents := 551985
        woggLowCents := 0
        woggHighCents := 0
        woggCents := 0
        kizCents := 0
        sgb2Cents := 0
        netDisposableCents := 465436
        kizEligible := false
        kizLowCents := 0
        kizHighCents := 0
        sgb2LowCents := 0
        sgb2HighCents := 0
        netLowCents := 465436
        netHighCents := 465436
        kizEligibleLow := false
        kizEligibleHigh := false } := by
  decide

-- B2-24: CliffMap-DE EStG § 24b (1 child, €4,260 relief) eliminates ESt (€2->€0), shifting WoGG § 16 10%-deduction cliff (€543->€487)
theorem b2_24 :
    evalCliffMap2026
      { household :=
          { monthlyGrossCents := 142500
            adults := 1
            children05 := 0
            children613 := 1
            children1417 := 0
            mietenstufe := 4
            actualColdRentCents := 70000
            heatingCents := 10000
            socialSecBps := 2050
            kizMaxPerChildCents := 29700
            parentHousingShareBps := 7700
            paysKv := true
            paysRv := true
            wogg213AbusePenumbra := 0 }
        singleParent24b := true }
    =
      { entlastung24bAnnualCents := 426000
        zveEur := 8104
        annualEstEur := 0
        monthlyEstCents := 0
        solzThresholdCents := 2035000
        annualSolzCents := 0
        monthlySolzCents := 0
        solzInMilderungszone := false
        monthlySocialSecCents := 29212
        kindergeldCents := 25900
        sgb2FreibetragCents := 37050
        sgb2CountableCents := 76238
        woggEligibleRentCents := 78640
        woggCountableCents := 105800
        woggLowCents := 48700
        woggHighCents := 48700
        woggCents := 48700
        kizCents := 29700
        sgb2Cents := 0
        netDisposableCents := 217588
        kizEligible := true
        kizLowCents := 29700
        kizHighCents := 29700
        sgb2LowCents := 0
        sgb2HighCents := 0
        netLowCents := 217588
        netHighCents := 217588
        kizEligibleLow := true
        kizEligibleHigh := true } := by
  decide

def b2FixtureCount : Nat := 24

end NormVM.Banger2Witnesses

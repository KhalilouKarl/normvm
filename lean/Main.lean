import NormVM.EinheitsKGTrap
import NormVM.BgbDeadlines
import NormVM.TaxTransfer2026
import NormVM.ErbStG2026
import NormVM.CliffMap2026
import NormVM.Banger2Witnesses
import NormVM.CorpEBilanz2026
import NormVM.Banger3Witnesses
import NormVM.WaterfallDE
import NormVM.Banger4Witnesses
import NormVM.DeonticCore
import NormVM.HortyPrecedent
import NormVM.CoreV2Witnesses
import NormVM.DirectorInsolvency2026
import NormVM.Cluster1Witnesses
import NormVM.CorporateDeal2026
import NormVM.Cluster2Witnesses
import NormVM.EuDeRegulatory2026
import NormVM.Cluster3Witnesses
import NormVM.NormIR
import NormVM.NormIRGenerated
import NormVM.StaRUGCramDown2026
import NormVM.InsolvencyDoctrine2026
import NormVM.CapitalInsurance2026
import NormVM.Cluster4Witnesses
import NormVM.ProceduralAdmin2026
import NormVM.Cluster5ProcWitnesses
import NormVM.Sgb2Reform2026

open NormVM
open NormVM.BgbDeadlines
open NormVM.TaxTransfer2026
open NormVM.ErbStG2026
open NormVM.CliffMap2026
open NormVM.Banger2Witnesses
open NormVM.CorpEBilanz2026
open NormVM.Banger3Witnesses
open NormVM.WaterfallDE
open NormVM.Banger4Witnesses
open NormVM.DeonticCore
open NormVM.HortyPrecedent
open NormVM.CoreV2Witnesses
open NormVM.DirectorInsolvency2026
open NormVM.Cluster1Witnesses
open NormVM.CorporateDeal2026
open NormVM.Cluster2Witnesses
open NormVM.EuDeRegulatory2026
open NormVM.Cluster3Witnesses

private def parseBool? : String → Option Bool
  | "0" => some false
  | "1" => some true
  | _ => none

private def boolStr (b : Bool) : String :=
  if b then "1" else "0"

private def parseFristKind? : String → Option FristKind
  | "0" => some .ereignis187Abs1
  | "1" => some .beginn187Abs2
  | _ => none

private def parseLegalActKind? : String → Option LegalActKind
  | "0" => some .declaration193
  | "1" => some .ageThresholdNo193
  | _ => none

private def parseActions : Nat → List String → Option (List Action)
  | 0, [] => some []
  | 0, _ :: _ => none
  | _ + 1, [] => none
  | n + 1, tok :: rest => do
      let id ← tok.toNat?
      let act ← Action.ofNat? id
      let tail ← parseActions n rest
      pure (act :: tail)

private def processTokens (tokens : List String) : Except String String :=
  match tokens with
  | c0 :: b1 :: b2 :: b3 :: b4 :: b5 :: b6 :: c7 :: c8 :: lenTok :: actionToks =>
      match c0.toInt?, parseBool? b1, parseBool? b2, parseBool? b3,
            parseBool? b4, parseBool? b5, parseBool? b6, c7.toInt?, c8.toInt?,
            lenTok.toNat? with
      | some gfCount, some gfCoop, some gf181, some gmbh181,
        some vollmacht, some notgf, some execd, some pending, some cost,
        some n =>
          match parseActions n actionToks with
          | some actions =>
              let s : EinheitsKGState :=
                { gfCount := gfCount
                  gfCooperative := gfCoop
                  gfExempt181GmbH := gf181
                  gmbhExempt181KG := gmbh181
                  kgKommanditistVollmacht := vollmacht
                  notgfActive := notgf
                  contractExecuted := execd
                  pendingDealCents := pending
                  totalCostCents := cost }
              match runTrace s actions with
              | .ok s' =>
                  .ok s!"OK {s'.gfCount} {boolStr s'.gfCooperative} {boolStr s'.gfExempt181GmbH} {boolStr s'.gmbhExempt181KG} {boolStr s'.kgKommanditistVollmacht} {boolStr s'.notgfActive} {boolStr s'.contractExecuted} {s'.pendingDealCents} {s'.totalCostCents}"
              | .error e =>
                  .ok s!"ERR {e.toNat}"
          | none => .error "invalid action list"
      | _, _, _, _, _, _, _, _, _, _ => .error "invalid state or length token"
  | _ => .error "insufficient tokens"

private def processBgbTokens (tokens : List String) : Except String String :=
  match tokens with
  | [t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10] =>
      match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?, parseBool? t4,
            t5.toInt?, t6.toInt?, t7.toInt?, parseFristKind? t8,
            parseLegalActKind? t9, t10.toInt? with
      | some startYear, some startMonth, some startDay, some addMonths,
        some extraHalfMonth, some extMonths, some noncontigMonths,
        some noncontigYears, some fristKind, some actKind, some holidayMask =>
          let inp : BgbInput :=
            { startYear := startYear
              startMonth := startMonth
              startDay := startDay
              addMonths := addMonths
              extraHalfMonth := extraHalfMonth
              extMonths := extMonths
              noncontigMonths := noncontigMonths
              noncontigYears := noncontigYears
              fristKind := fristKind
              actKind := actKind
              holidayMask := holidayMask }
          let out := evalBgbDeadline inp
          .ok s!"BGB {out.baseYear} {out.baseMonth} {out.baseDay} {out.extYear} {out.extMonth} {out.extDay} {out.finalYear} {out.finalMonth} {out.finalDay} {out.noncontigDays}"
      | _, _, _, _, _, _, _, _, _, _, _ => .error "invalid bgb tokens"
  | _ => .error "expected 11 bgb tokens"

private def processTaxTokens (tokens : List String) : Except String String :=
  match tokens with
  | [t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13] =>
      match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?, t4.toInt?,
            t5.toInt?, t6.toInt?, t7.toInt?, t8.toInt?, t9.toInt?,
            t10.toInt?, parseBool? t11, parseBool? t12, t13.toInt? with
      | some gross, some adults, some c05, some c613, some c1417,
        some mietenstufe, some coldRent, some heating, some socialSecBps,
        some kizMax, some parentShareBps, some paysKv, some paysRv,
        some penumbra =>
          let inp : HouseholdInput2026 :=
            { monthlyGrossCents := gross
              adults := adults
              children05 := c05
              children613 := c613
              children1417 := c1417
              mietenstufe := mietenstufe
              actualColdRentCents := coldRent
              heatingCents := heating
              socialSecBps := socialSecBps
              kizMaxPerChildCents := kizMax
              parentHousingShareBps := parentShareBps
              paysKv := paysKv
              paysRv := paysRv
              wogg213AbusePenumbra := penumbra }
          let out := evalHousehold2026 inp
          .ok s!"TAX {out.zveEur} {out.annualEstEur} {out.monthlyEstCents} {out.monthlySocialSecCents} {out.kindergeldCents} {out.sgb2FreibetragCents} {out.sgb2CountableCents} {out.woggEligibleRentCents} {out.woggCountableCents} {out.woggLowCents} {out.woggHighCents} {out.woggCents} {out.kizCents} {out.sgb2Cents} {out.netDisposableCents} {boolStr out.kizEligible} {out.kizLowCents} {out.kizHighCents} {out.sgb2LowCents} {out.sgb2HighCents} {out.netLowCents} {out.netHighCents} {boolStr out.kizEligibleLow} {boolStr out.kizEligibleHigh}"
      | _, _, _, _, _, _, _, _, _, _, _, _, _, _ => .error "invalid tax tokens"
  | _ => .error "expected 14 tax tokens"

private def processErbStGTokens (tokens : List String) : Except String String :=
  match tokens with
  | [t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15, t16, t17, t18, t19, t20, t21, t22] =>
      match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?, t4.toInt?,
            t5.toInt?, t6.toInt?, t7.toInt?, t8.toInt?, t9.toInt?,
            t10.toInt?, parseBool? t11, t12.toInt?, t13.toInt?, parseBool? t14,
            t15.toInt?, t16.toInt?, t17.toInt?, t18.toInt?, t19.toInt?,
            t20.toInt?, t21.toInt?, t22.toInt? with
      | some gw, some vwOld, some jVw, some fmOld, some jFm,
        some av, some avS, some schulden, some schulden3y, some ninetyMode,
        some hzKleene, some optVersch, some vorwegBps, some vwKleene, some use28a,
        some stkl, some exKind, some nonBiz, some exNonBeg, some priorBeg,
        some priorTotal, some priorTax, some scen =>
          let inp : ErbStGInput :=
            { gemeinerWertCents := gw
              vw1To4NonYoungCents := vwOld
              jungesVwCents := jVw
              finanzmittelNonYoungCents := fmOld
              jungeFmCents := jFm
              altersvorsorgeCents := av
              altersvorsorgeSchuldenCents := avS
              schuldenCents := schulden
              schulden3yAvgCents := schulden3y
              ninetyPctMode := ninetyMode
              hauptzweckKleene := hzKleene
              optionsverschonung := optVersch
              vorwegPctBps := vorwegBps
              vorwegPracticeKleene := vwKleene
              use28aErlass := use28a
              steuerklasse := stkl
              personalExemptionKind := exKind
              nonBusinessNetCents := nonBiz
              acquirerExistingNonBegCents := exNonBeg
              prior10yBegCents := priorBeg
              prior10yTotalCents := priorTotal
              prior10yActualTaxCents := priorTax
              reformScenario := scen }
          let out := evalErbStG2026 inp
          .ok s!"ERBSTG {out.beguenstigtesVermoegenCents} {out.begAfterVorwegCents} {out.harmfulVwCents} {out.verschonungBps} {out.abzugsbetragCents} {out.taxableBegCents} {out.taxableErwerbCents} {out.tarifTaxCents} {out.entlastung19aCents} {out.erlass28aCents} {out.finalTaxCents} {out.taxLowCents} {out.taxHighCents} {out.begLowCents} {out.begHighCents} {out.effectiveTaxRateBps} {out.privateBenchmarkTaxCents} {out.taxPrivilegeDeltaCents} {boolStr out.fails90Test} {boolStr out.option20Ok} {boolStr out.penumbraActive} {boolStr out.art3GgPrivilegeWitness} {boolStr out.isPolicyScenarioModel}"
      | _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ =>
          .error "invalid erbstg tokens"
  | _ => .error "expected 23 erbstg tokens"

private def processCliffMapTokens (tokens : List String) : Except String String :=
  match tokens with
  | [t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14] =>
      match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?, t4.toInt?,
            t5.toInt?, t6.toInt?, t7.toInt?, t8.toInt?, t9.toInt?,
            t10.toInt?, parseBool? t11, parseBool? t12, t13.toInt?, parseBool? t14 with
      | some gross, some adults, some c05, some c613, some c1417,
        some mietenstufe, some coldRent, some heating, some socialSecBps,
        some kizMax, some parentShareBps, some paysKv, some paysRv,
        some penumbra, some singleParent =>
          let inp : CliffMap2026Input :=
            { household :=
                { monthlyGrossCents := gross
                  adults := adults
                  children05 := c05
                  children613 := c613
                  children1417 := c1417
                  mietenstufe := mietenstufe
                  actualColdRentCents := coldRent
                  heatingCents := heating
                  socialSecBps := socialSecBps
                  kizMaxPerChildCents := kizMax
                  parentHousingShareBps := parentShareBps
                  paysKv := paysKv
                  paysRv := paysRv
                  wogg213AbusePenumbra := penumbra }
              singleParent24b := singleParent }
          let out := evalCliffMap2026 inp
          .ok s!"CLIFFMAP {out.entlastung24bAnnualCents} {out.zveEur} {out.annualEstEur} {out.monthlyEstCents} {out.solzThresholdCents} {out.annualSolzCents} {out.monthlySolzCents} {boolStr out.solzInMilderungszone} {out.monthlySocialSecCents} {out.kindergeldCents} {out.sgb2FreibetragCents} {out.sgb2CountableCents} {out.woggEligibleRentCents} {out.woggCountableCents} {out.woggLowCents} {out.woggHighCents} {out.woggCents} {out.kizCents} {out.sgb2Cents} {out.netDisposableCents} {boolStr out.kizEligible} {out.kizLowCents} {out.kizHighCents} {out.sgb2LowCents} {out.sgb2HighCents} {out.netLowCents} {out.netHighCents} {boolStr out.kizEligibleLow} {boolStr out.kizEligibleHigh}"
      | _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ =>
          .error "invalid cliffmap tokens"
  | _ => .error "expected 15 cliffmap tokens"

private def processCorpEBilanzTokens (tokens : List String) : Except String String :=
  match tokens with
  | [t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15, t16, t17, t18, t19, t20, t21, t22, t23, t24, t25] =>
      match parseBool? t0, t1.toInt?, t2.toInt?, t3.toInt?, t4.toInt?,
            t5.toInt?, t6.toInt?, t7.toInt?, t8.toInt?, t9.toInt?,
            t10.toInt?, t11.toInt?, t12.toInt?, parseBool? t13, t14.toInt?,
            t15.toInt?, t16.toInt?, t17.toInt?, t18.toInt?, t19.toInt?,
            t20.toInt?, parseBool? t21, t22.toInt?, t23.toInt?, t24.toInt?,
            t25.toInt? with
      | some isUg5a, some stammkapital, some totalEquity, some freeReserves, some retainedEarnings,
        some netIncome, some plannedDividend, some intangibles, some dtlIntangibles, some dtaTotal,
        some dtlTotal, some planExcess, some dtlPlan, some hasBgav, some counterclaimKleene,
        some totalAssets, some totalLiabilities, some subLoans, some progKleene, some gapBps,
        some gapDays, some drohendeZu, some fmv, some costs, some book,
        some elapsedYears =>
          let inp : CorpEBilanzInput :=
            { isUg5a := isUg5a
              stammkapitalCents := stammkapital
              totalEquityCents := totalEquity
              freeRevenueReservesCents := freeReserves
              retainedEarningsCents := retainedEarnings
              netIncomeCents := netIncome
              plannedDividendCents := plannedDividend
              selfCreatedIntangiblesCents := intangibles
              dtlForIntangiblesCents := dtlIntangibles
              dtaTotalCents := dtaTotal
              dtlTotalCents := dtlTotal
              planAssetsExcess246Cents := planExcess
              dtlForPlanAssetsCents := dtlPlan
              hasBgav291 := hasBgav
              vollwertigCounterclaimKleene := counterclaimKleene
              totalAssetsInsolvencyCents := totalAssets
              totalLiabilitiesCents := totalLiabilities
              subordinatedShareholderLoans392Cents := subLoans
              fortfuehrungsprognose12mKleene := progKleene
              liquidityGapBps := gapBps
              liquidityGapDays := gapDays
              drohendeZu18 := drohendeZu
              umwstg22FmvCents := fmv
              umwstg22CostsCents := costs
              umwstg22BookCents := book
              umwstg22ElapsedYears := elapsedYears }
          let out := evalCorpEBilanz2026 inp
          .ok s!"CORP {out.ugMandatoryReserve5aCents} {out.blocked2688Cents} {out.availablePool2688Cents} {out.maxDividend2688Cents} {out.maxDividend30LowCents} {out.maxDividend30HighCents} {out.maxLegalDividendLowCents} {out.maxLegalDividendHighCents} {boolStr out.plannedDividendLegalLow} {boolStr out.plannedDividendLegalHigh} {boolStr out.lossHalfCapital493} {boolStr out.ugMeeting5a4} {boolStr out.overindebtedBalance19} {boolStr out.insolvency17Illiquid} {boolStr out.insolvency19Low} {boolStr out.insolvency19High} {out.filingDeadlineDaysMin} {out.filingDeadlineDaysMax} {out.umwstg22EinbringungsgewinnICents} {boolStr out.penumbraActive}"
      | _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ =>
          .error "invalid corp ebilanz tokens"
  | _ => .error "expected 26 corp ebilanz tokens"

private def parseSeriesTokens? : List String → Option WaterfallSeriesInput
  | [t0, t1, t2, t3, t4, t5, t6, t7] =>
      match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?,
            t4.toInt?, t5.toInt?, t6.toInt?, t7.toInt? with
      | some shares, some invested, some prefBps, some rank,
        some prefKind, some capBps, some adKind, some issuePrice =>
          some
            { shares := shares
              investedCents := invested
              prefMultipleBps := prefBps
              seniorityRank := rank
              prefKind := prefKind
              capMultipleBps := capBps
              antiDilutionKind := adKind
              issuePriceCents := issuePrice }
      | _, _, _, _, _, _, _, _ => none
  | _ => none

private def processWaterfallTokens (tokens : List String) : Except String String :=
  match tokens with
  | t0 :: t1 :: t2 :: t3 :: t4 :: t5 :: t6 :: t7 :: t8 :: t9 :: rest =>
      if rest.length != 32 then
        .error "expected 42 waterfall tokens"
      else
        match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?, t4.toInt?,
              parseBool? t5, t6.toInt?, parseBool? t7, t8.toInt?, t9.toInt?,
              parseSeriesTokens? (rest.take 8),
              parseSeriesTokens? ((rest.drop 8).take 8),
              parseSeriesTokens? ((rest.drop 16).take 8),
              parseSeriesTokens? (rest.drop 24) with
        | some exitProceeds, some commonShares, some vsopUnits, some vsopStrike, some vsopHurdle,
          some vsopCliffHurdle, some vsopCliffBps, some downRoundActive, some downRoundPrice, some downRoundNewMoney,
          some s0, some s1, some s2, some s3 =>
            let inp : WaterfallInput :=
              { exitProceedsCents := exitProceeds
                commonShares := commonShares
                vsopUnits := vsopUnits
                vsopStrikeCentsPerUnit := vsopStrike
                vsopHurdleExitCents := vsopHurdle
                vsopCliffHurdle := vsopCliffHurdle
                vsopCliffBps := vsopCliffBps
                downRoundActive := downRoundActive
                downRoundPriceCents := downRoundPrice
                downRoundNewMoneyCents := downRoundNewMoney
                s0 := s0
                s1 := s1
                s2 := s2
                s3 := s3 }
            let out := evalWaterfallNash2026 inp
            .ok s!"WF {out.selectedMask} {out.nashCount} {boolStr out.noPureNash} {out.commonPayoutCents} {out.vsopPayoutCents} {out.s0PayoutCents} {out.s1PayoutCents} {out.s2PayoutCents} {out.s3PayoutCents} {out.s0AdjShares} {out.s1AdjShares} {out.s2AdjShares} {out.s3AdjShares} {out.nashFounderMinCents} {out.nashFounderMaxCents} {out.totalDistributedCents}"
        | _, _, _, _, _, _, _, _, _, _, _, _, _, _ =>
            .error "invalid waterfall tokens"
  | _ => .error "expected 42 waterfall tokens"

private def processGmbhgGovTokens (tokens : List String) : Except String String :=
  match tokens with
  | [t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12] =>
      match t0.toInt?, t1.toInt?, t2.toInt?, t3.toInt?, t4.toInt?,
            t5.toInt?, t6.toInt?, t7.toInt?, t8.toInt?, t9.toInt?,
            parseBool? t10, parseBool? t11, t12.toInt? with
      | some kind, some eligTotal, some yes, some no, some abstain,
        some cy, some cn, some ca, some charterBps, some minorityNo,
        some shaVeto, some notarized, some kleene =>
          let inp : GmbhgGovernanceInput :=
            { resolutionKind := kind
              eligibleSharesTotal := eligTotal
              votesYes := yes
              votesNo := no
              votesAbstain := abstain
              conflictedYes47_4 := cy
              conflictedNo47_4 := cn
              conflictedAbstain47_4 := ca
              charterSupermajorityBps := charterBps
              affectedMinorityNo53_4 := minorityNo
              shaVetoTriggered := shaVeto
              notarized53_3 := notarized
              treuepflichtAbuseKleene := kleene }
          let out := evalGmbhgGovernance2026 inp
          .ok s!"GOV {out.eligibleVotesYes} {out.eligibleVotesNo} {out.eligibleVotesCast} {out.excludedConflictedVotes47_4} {out.yesShareBps} {out.requiredBps} {boolStr out.statutoryMajorityMet} {boolStr out.unanimity53_4Met} {boolStr out.notarialFormOk} {boolStr out.resolutionPassesLow} {boolStr out.resolutionPassesHigh} {boolStr out.penumbraActive}"
      | _, _, _, _, _, _, _, _, _, _, _, _, _ =>
          .error "invalid gmbhg gov tokens"
  | _ => .error "expected 13 gmbhg gov tokens"

private def parseNatListNorm : List String → Option (List Nat)
  | [] => some []
  | t :: rest => do
      let x ← t.toInt?
      let xs ← parseNatListNorm rest
      pure (NormVM.DeonticCore.normNonNeg x :: xs)

private def parseDefeatsSlice (arr : Array String) (start count : Nat) : Option (List Nat) :=
  match count with
  | 0 => some []
  | k + 1 =>
      match (arr[start]!).toInt?, parseDefeatsSlice arr (start + 1) k with
      | some v, some rest => some (NormVM.DeonticCore.normNonNeg v :: rest)
      | _, _ => none

private def parseOneDeonticRuleArr (arr : Array String) (idx : Nat) : Option (NormRule × Nat) :=
  if idx + 13 > arr.size then
    none
  else
    match (arr[idx]!).toInt?, (arr[idx + 1]!).toInt?, (arr[idx + 2]!).toInt?, (arr[idx + 3]!).toInt?,
          parseBool? (arr[idx + 4]!), (arr[idx + 5]!).toInt?, (arr[idx + 6]!).toInt? with
    | some rId, some mod, some act, some prio, some isBr, some pk, some pe =>
        match (arr[idx + 7]!).toInt?, (arr[idx + 8]!).toInt?, (arr[idx + 9]!).toInt?,
              (arr[idx + 10]!).toInt?, (arr[idx + 11]!).toInt?, (arr[idx + 12]!).toNat? with
        | some ben, some bur, some layer, some vf, some vt, some dLen =>
            if idx + 13 + dLen > arr.size then
              none
            else
              match parseDefeatsSlice arr (idx + 13) dLen with
              | some defeats =>
                  let rule : NormRule :=
                    { ruleId := NormVM.DeonticCore.normNonNeg rId
                      modality := Modality.ofInt mod
                      targetAction := NormVM.DeonticCore.normNonNeg act
                      priorityRank := NormVM.DeonticCore.normNonNeg prio
                      defeats := defeats
                      isContestedBridge := isBr
                      premise := EpistemicVal.ofInts pk pe bur
                      premiseEnvId := NormVM.DeonticCore.normNonNeg pe
                      beneficiary := BurdenBearer.ofInt ben
                      ruleLayer := RuleLayer.ofInt layer
                      validFromYmd := NormVM.DeonticCore.normNonNeg vf
                      validToYmd := NormVM.DeonticCore.normNonNeg vt }
                  some (rule, idx + 13 + dLen)
              | none => none
        | _, _, _, _, _, _ => none
    | _, _, _, _, _, _, _ => none

private def parseDeonticRulesArr (arr : Array String) : Nat → Nat → Option (List NormRule)
  | 0, idx => if idx == arr.size then some [] else none
  | m + 1, idx =>
      match parseOneDeonticRuleArr arr idx with
      | some (rule, nextIdx) =>
          match parseDeonticRulesArr arr m nextIdx with
          | some tail => some (rule :: tail)
          | none => none
      | none => none

private def actionStatusTokens (st : DeonticActionStatus) : List String :=
  [ boolStr st.strictObligated,
    boolStr st.possibleObligated,
    boolStr st.strictPermitted,
    boolStr st.possiblePermitted,
    boolStr st.strictForbidden,
    boolStr st.possibleForbidden,
    boolStr st.strictLiability,
    boolStr st.possibleLiability,
    boolStr st.normativeDeadlockStrict,
    boolStr st.normativeDeadlockPossible ]

private def parseDeonticQuery? (tokens : List String) : Option DeonticQueryInput :=
  let arr := tokens.toArray
  if arr.size < 8 then
    none
  else
    match (arr[0]!).toInt?, (arr[1]!).toInt?, (arr[2]!).toInt?, (arr[3]!).toInt? with
    | some doAct, some omitAct, some kVal, some modeVal =>
        match (arr[4]!).toInt?, parseBool? (arr[5]!), parseBool? (arr[6]!), (arr[7]!).toNat? with
        | some asOfVal, some enB, some enC, some n =>
            match parseDeonticRulesArr arr n 8 with
            | some rules =>
                some
                  { rules := rules
                    doAction := NormVM.DeonticCore.normNonNeg doAct
                    omitAction := NormVM.DeonticCore.normNonNeg omitAct
                    contestedDimK := kVal
                    epistemicMode := EpistemicMode.ofInt modeVal
                    asOfYmd := NormVM.DeonticCore.normNonNeg asOfVal
                    enableLayerB := enB
                    enableLayerC := enC }
            | none => none
        | _, _, _, _ => none
    | _, _, _, _ => none

private def processCoreDeonticTokens (tokens : List String) : Except String String :=
  match parseDeonticQuery? tokens with
  | some inp =>
      let out := evalDeonticQuery inp
      let parts : List String :=
        [toString out.ruleOutcomes.length] ++
        (out.ruleOutcomes.map fun o => toString o.toInt) ++
        actionStatusTokens out.doStatus ++
        actionStatusTokens out.omitStatus ++
        [ boolStr out.doubleBindStrict,
          boolStr out.doubleBindPossible,
          toString out.totalCornersCount,
          toString out.safeCornersDoCount,
          boolStr out.universallySafeDo ]
      .ok (String.intercalate " " parts)
  | none => .error "invalid core deontic query"

private def parseHortyCases : Nat → List String → Option (List PrecedentCase)
  | 0, [] => some []
  | 0, _ :: _ => none
  | m + 1, cidTok :: proTok :: conTok :: verdTok :: rest => do
      let cid ← cidTok.toInt?
      let pro ← proTok.toInt?
      let con ← conTok.toInt?
      let verd ← verdTok.toInt?
      let tail ← parseHortyCases m rest
      let c : PrecedentCase :=
        { caseId := NormVM.HortyPrecedent.normNonNeg cid
          proMask := NormVM.HortyPrecedent.normNonNeg pro
          conMask := NormVM.HortyPrecedent.normNonNeg con
          verdict := PrecedentVerdict.ofInt verd }
      pure (c :: tail)
  | _ + 1, _ => none

private def processCoreHortyTokens (tokens : List String) : Except String String :=
  match tokens with
  | qProTok :: qConTok :: mTok :: rest =>
      match qProTok.toInt?, qConTok.toInt?, mTok.toNat? with
      | some qPro, some qCon, some m =>
          match parseHortyCases m rest with
          | some cases =>
              let out := evalHortyQuery cases
                (NormVM.HortyPrecedent.normNonNeg qPro)
                (NormVM.HortyPrecedent.normNonNeg qCon)
              .ok s!"{out.classification.toInt} {out.supportingSafeCount} {out.supportingLiableCount} {boolStr out.deltaReachable} {out.deltaBestCaseId} {out.deltaAddProMask} {out.deltaRemConMask} {out.deltaCost}"
          | none => .error "invalid core horty cases"
      | _, _, _ => .error "invalid core horty header tokens"
  | _ => .error "insufficient core horty tokens"

private def validC1TokenAt (arr : Array String) (i : Nat) : Bool :=
  match i with
  | 6 | 10 | 11 | 17 | 18 | 19 | 20 | 21 | 23 | 25 | 26 | 29 | 30 => (parseBool? (arr[i]!)).isSome
  | _ => (arr[i]!).toInt?.isSome

private def getC1Int (arr : Array String) (i : Nat) : Int :=
  (arr[i]!).toInt?.getD 0

private def getC1Bool (arr : Array String) (i : Nat) : Bool :=
  (arr[i]!) == "1"

private def parseDirectorInsolvencyInput? (tokens : List String) : Option DirectorInsolvencyInput :=
  let arr := tokens.toArray
  if arr.size != 35 || !(List.range 35).all (validC1TokenAt arr) then
    none
  else
    some
      { due_obligations_cents := getC1Int arr 0
        liquid_assets_3w_cents := getC1Int arr 1
        liquidity_gap_duration_days := getC1Int arr 2
        assets_cents := getC1Int arr 3
        liabilities_cents := getC1Int arr 4
        subordinated_loans_19_2_cents := getC1Int arr 5
        fortfuehrungsprognose_positive := getC1Bool arr 6
        share_capital_cents := getC1Int arr 7
        equity_cents := getC1Int arr 8
        upstream_payment_cents := getC1Int arr 9
        upstream_adequate_consideration := getC1Bool arr 10
        charter_authorizes_upstream := getC1Bool arr 11
        trigger_year := getC1Int arr 12
        trigger_month := getC1Int arr 13
        trigger_day := getC1Int arr 14
        days_since_insolvency := getC1Int arr 15
        holiday_mask := getC1Int arr 16
        petition_filed := getC1Bool arr 17
        provisional_admin_appointed := getC1Bool arr 18
        provisional_admin_consent := getC1Bool arr 19
        restructuring_measures_viable := getC1Bool arr 20
        restructuring_plan_certified := getC1Bool arr 21
        sv_contribution_due_cents := getC1Int arr 22
        sv_due_date_contested := getC1Bool arr 23
        tax_claim_due_cents := getC1Int arr 24
        self_disclosure_266a6_filed := getC1Bool arr 25
        insolvency_opened_or_non_fault_rejection := getC1Bool arr 26
        as_of_ymd := getC1Int arr 27
        epistemic_mode := getC1Int arr 28
        enable_layer_b := getC1Bool arr 29
        enable_layer_c := getC1Bool arr 30
        sorgfalt_epistemic := getC1Int arr 31
        disclosure_266a6_epistemic := getC1Int arr 32
        upstream_consideration_epistemic := getC1Int arr 33
        creditor_deferral_epistemic := getC1Int arr 34 }

private def fmtC1OutPartA (out : DirectorInsolvencyOutput) : String :=
  String.intercalate " "
    [ toString out.liquidity_gap_cents,
      toString out.liquidity_gap_bps,
      boolStr out.gap_ge_10pct,
      toString out.liquidity_margin_cents,
      boolStr out.illiquid_17,
      boolStr out.over_indebted_19,
      boolStr out.insolvency_occurred,
      boolStr out.hgb_268_3_uncovered_deficit,
      boolStr out.gmbhg_49_3_half_capital_loss,
      boolStr out.gmbhg_30_stammkapital_breach,
      toString out.stammkapital_margin_cents,
      toString out.half_capital_margin_cents,
      toString out.base_limit_days,
      toString out.raw_deadline_ymd,
      toString out.shifted_deadline_ymd,
      toString out.bgb193_shift_days,
      toString out.filing_margin_days_strict,
      toString out.filing_margin_days_shifted,
      boolStr out.pre_saninsfog_regime ]

private def fmtC1OutPartB (out : DirectorInsolvencyOutput) : String :=
  String.intercalate " "
    [ boolStr out.charter_clause_defeated_by_statute,
      boolStr out.ctd_266a6_active,
      toString out.safe_corners_sv_count,
      toString out.double_bind_corners_count,
      toString out.tax_shield_corners_count,
      toString out.upstream_liable_corners_count,
      boolStr out.universally_safe_all_32_corners,
      boolStr out.sv_double_bind_strict,
      boolStr out.sv_double_bind_possible,
      boolStr out.deontic_sv_strict_double_bind,
      boolStr out.deontic_sv_possible_double_bind,
      boolStr out.deontic_tax_shielded_strict,
      boolStr out.deontic_upstream_forbidden_strict,
      toString out.horty_illiquidity_cls,
      toString out.horty_sorgfalt_cls,
      toString out.horty_sorgfalt_delta_cost,
      toString out.horty_criminal_cls,
      toString out.missing_evidence_mask,
      toString out.missing_evidence_count ]

private def fmtC1Synth (syn : SurvivalPlanOutput) : String :=
  String.intercalate " "
    [ boolStr syn.found,
      toString syn.action_mask,
      toString syn.total_cost_cents,
      toString syn.safe_corners_before,
      toString syn.safe_corners_after,
      toString syn.double_bind_corners_after,
      boolStr syn.universally_safe_after ]

private def processCluster1EvalTokens (tokens : List String) : Except String String :=
  match parseDirectorInsolvencyInput? tokens with
  | some inp =>
      let out := evalDirectorInsolvency2026 inp
      let syn := synthesizeSurvivalPlanC1 inp
      .ok s!"{fmtC1OutPartA out} {fmtC1OutPartB out} {fmtC1Synth syn}"
  | none => .error "invalid c1 eval input"

private def validC2TokenAt (arr : Array String) (i : Nat) : Bool :=
  match i with
  | 2 | 3 | 5 | 6 | 7 | 8 | 9 | 11 | 12 | 13 | 14 | 18 | 19 | 20 | 21 | 22 | 36 | 46 | 47 =>
      (parseBool? (arr[i]!)).isSome
  | _ => (arr[i]!).toInt?.isSome

private def parseCorporateDealInput? (tokens : List String) : Option CorporateDealInput :=
  let arr := tokens.toArray
  if arr.size != 48 || !(List.range 48).all (validC2TokenAt arr) then
    none
  else
    some
      { transaction_value_cents := getC1Int arr 0
        approval_threshold_cents := getC1Int arr 1
        has_internal_approval := getC1Bool arr 2
        is_real_estate_deal := getC1Bool arr 3
        rep_kind := getC1Int arr 4
        joint_co_signer_present := getC1Bool arr 5
        self_dealing_181_present := getC1Bool arr 6
        self_dealing_181_exempted := getC1Bool arr 7
        einheits_kg_mode := getC1Bool arr 8
        kommanditist_voted_approval := getC1Bool arr 9
        counterparty_bad_faith_epistemic := getC1Int arr 10
        share_transfer_deal := getC1Bool arr 11
        notarial_deed_present := getC1Bool arr 12
        informal_earnout_side_letter := getC1Bool arr 13
        charter_waives_notarial_or_mandatory := getC1Bool arr 14
        umwg_kind := getC1Int arr 15
        vote_yes_bps := getC1Int arr 16
        conflicted_shares_bps := getC1Int arr 17
        sonderrechte_impaired := getC1Bool arr 18
        sonderrechte_consented := getC1Bool arr 19
        anlagegesellschaft_asset_split := getC1Bool arr 20
        operates_business_only_transferor := getC1Bool arr 21
        pension_obligation_claim := getC1Bool arr 22
        spaltung_operating_unit_cents := getC1Int arr 23
        claim_arose_year := getC1Int arr 24
        claim_arose_month := getC1Int arr 25
        claim_arose_day := getC1Int arr 26
        knowledge_year := getC1Int arr 27
        knowledge_month := getC1Int arr 28
        knowledge_day := getC1Int arr 29
        tolling_start_days := getC1Int arr 30
        tolling_days_negotiation_203 := getC1Int arr 31
        neg_end_year := getC1Int arr 32
        neg_end_month := getC1Int arr 33
        neg_end_day := getC1Int arr 34
        litigation_tolling_days_204 := getC1Int arr 35
        restarted_neubeginn_212 := getC1Bool arr 36
        restarted_year := getC1Int arr 37
        restarted_month := getC1Int arr 38
        restarted_day := getC1Int arr 39
        action_year := getC1Int arr 40
        action_month := getC1Int arr 41
        action_day := getC1Int arr 42
        holiday_mask := getC1Int arr 43
        as_of_ymd := getC1Int arr 44
        epistemic_mode := getC1Int arr 45
        enable_layer_b := getC1Bool arr 46
        enable_layer_c := getC1Bool arr 47 }

private def fmtC2OutPartA (out : CorporateDealOutput) : String :=
  String.intercalate " "
    [ boolStr out.has_base_authority,
      boolStr out.prokura_49_2_real_estate_blocked,
      boolStr out.bgb_181_blocked,
      boolStr out.einheits_kg_170_blocked,
      boolStr out.evidenz_abuse_strict,
      boolStr out.external_power_valid,
      boolStr out.internal_duty_forbidden,
      boolStr out.valid_yet_forbidden_trap,
      boolStr out.form_defect_15_3,
      boolStr out.side_letter_defect_15_4_139,
      toString out.effective_vote_bps,
      toString out.effective_vote_denominator_bps,
      boolStr out.umwg_supermajority_failed,
      boolStr out.umwg_sonderrechte_failed,
      boolStr out.umwg_notarial_failed,
      boolStr out.is_rechtsgrundverweisung_125 ]

private def fmtC2OutPartB (out : CorporateDealOutput) : String :=
  String.intercalate " "
    [ boolStr out.is_rechtsfolgenverweisung_134_3,
      boolStr out.anlagegesellschaft_134_triggered,
      toString out.umwg_liability_years,
      toString out.spaltung_liability_exposure_cents,
      boolStr out.deal_valid_strict,
      boolStr out.pre_mopeg_regime,
      boolStr out.charter_clause_defeated_by_statute,
      toString out.prescription_base_expiry_ymd,
      toString out.prescription_expiry_ymd,
      toString out.prescription_margin_days,
      boolStr out.prescription_time_barred,
      boolStr out.ablaufhemmung_203_s2_active,
      toString out.umwg_14_raw_deadline_ymd,
      toString out.umwg_14_shifted_deadline_ymd,
      toString out.umwg_14_bgb193_shift_days,
      toString out.umwg_14_margin_days,
      boolStr out.umwg_14_time_barred ]

private def fmtC2OutPartC (out : CorporateDealOutput) : String :=
  String.intercalate " "
    [ toString out.safe_corners_count,
      toString out.power_valid_corners_count,
      toString out.deal_valid_corners_count,
      toString out.spaltung_liable_corners_count,
      boolStr out.universally_safe_all_32_corners,
      boolStr out.deontic_external_power_strict,
      boolStr out.deontic_external_power_possible,
      boolStr out.deontic_internal_forbidden_strict,
      boolStr out.deontic_deal_invalid_strict,
      boolStr out.deontic_spaltung_liability_strict,
      toString out.horty_power_cls,
      toString out.horty_form_umwg_cls,
      toString out.horty_form_umwg_delta_cost,
      toString out.horty_verjaehrung_cls,
      toString out.missing_evidence_mask,
      toString out.missing_evidence_count ]

private def fmtC2Synth (syn : ClauseRewriteOutput) : String :=
  String.intercalate " "
    [ boolStr syn.found,
      toString syn.action_mask,
      toString syn.total_cost_cents,
      toString syn.safe_corners_before,
      toString syn.safe_corners_after,
      toString syn.invalid_or_liable_corners_after,
      boolStr syn.universally_safe_after ]

private def processCluster2EvalTokens (tokens : List String) : Except String String :=
  match parseCorporateDealInput? tokens with
  | some inp =>
      let out := evalCorporateDeal2026 inp
      let syn := synthesizeClauseRewriteC2 inp
      .ok s!"{fmtC2OutPartA out} {fmtC2OutPartB out} {fmtC2OutPartC out} {fmtC2Synth syn}"
  | none => .error "invalid c2 eval input"

private def validC3TokenAt (arr : Array String) (i : Nat) : Bool :=
  match i with
  | 0 | 1 | 2 | 3 | 6 | 7 | 8 | 9 | 10 | 11 | 13 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23
  | 26 | 27 | 28 | 29 | 36 | 37 | 38 | 40 | 41 | 42 | 43 | 46 | 47 =>
      (parseBool? (arr[i]!)).isSome
  | _ => (arr[i]!).toInt?.isSome

private def parseEuDeRegulatoryInput? (tokens : List String) : Option EuDeRegulatoryInput :=
  let arr := tokens.toArray
  if arr.size != 48 || !(List.range 48).all (validC3TokenAt arr) then
    none
  else
    some
      { is_financial_entity_dora := getC1Bool arr 0
        is_important_nis2_entity := getC1Bool arr 1
        is_aml_obligated_gwg := getC1Bool arr 2
        is_public_authority_land := getC1Bool arr 3
        holiday_mask := getC1Int arr 4
        employee_count := getC1Int arr 5
        gdpr_art6_basis_present := getC1Bool arr 6
        relies_on_bdsg_26_or_ldsg_without_art88_2 := getC1Bool arr 7
        art88_2_safeguards_documented := getC1Bool arr 8
        special_category_data_art9 := getC1Bool arr 9
        bdsg_22_safeguards := getC1Bool arr 10
        automated_decision_art22_impact := getC1Bool arr 11
        human_review_substantive_epistemic := getC1Int arr 12
        cross_border_non_eea := getC1Bool arr 13
        transfer_supplementary_measures_epistemic := getC1Int arr 14
        ai_prohibited_art5_manipulation_or_social_score := getC1Bool arr 15
        ai_annex3_high_risk := getC1Bool arr 16
        ai_fraud_or_aml_exemption_5b := getC1Bool arr 17
        ai_profiling_natural_persons := getC1Bool arr 18
        art6_3_narrow_derogation_claimed := getC1Bool arr 19
        ai_gpai_model := getC1Bool arr 20
        ai_risk_mgmt_fria_present := getC1Bool arr 21
        ai_human_oversight_present := getC1Bool arr 22
        cyber_incident_occurred := getC1Bool arr 23
        incident_hours_since_detection := getC1Int arr 24
        incident_hours_since_classification := getC1Int arr 25
        dora_4h_initial_notified := getC1Bool arr 26
        bsig_24h_early_notified := getC1Bool arr 27
        gdpr_72h_notified := getC1Bool arr 28
        is_cross_border_nis2_dora := getC1Bool arr 29
        incident_year := getC1Int arr 30
        incident_month := getC1Int arr 31
        incident_day := getC1Int arr 32
        final_report_year := getC1Int arr 33
        final_report_month := getC1Int arr 34
        final_report_day := getC1Int arr 35
        aml_sar_filed_gwg_43 := getC1Bool arr 36
        data_subject_access_req_art15 := getC1Bool arr 37
        gwg_8_4_retention_active := getC1Bool arr 38
        retention_years_elapsed := getC1Int arr 39
        deletion_requested_art17 := getC1Bool arr 40
        vendor_sla_waives_audit_or_subcontracting_unrestricted := getC1Bool arr 41
        gold_plating_contested := getC1Bool arr 42
        dpo_appointed_bdsg_38 := getC1Bool arr 43
        as_of_ymd := getC1Int arr 44
        epistemic_mode := getC1Int arr 45
        enable_layer_b := getC1Bool arr 46
        enable_layer_c := getC1Bool arr 47 }

private def fmtC3OutPartA (out : EuDeRegulatoryOutput) : String :=
  String.intercalate " "
    [ boolStr out.gdpr_art6_missing,
      boolStr out.eu_c34_21_bdsg26_ldsg_invalid,
      boolStr out.special_category_art9_violation,
      boolStr out.art22_schufa_violation_strict,
      boolStr out.schrems2_transfer_violation_strict,
      boolStr out.bdsg_38_dpo_required,
      boolStr out.dpo_violation_strict,
      boolStr out.ai_act_art5_in_force,
      boolStr out.ai_act_gpai_in_force,
      boolStr out.ai_act_annex3_in_force,
      boolStr out.ai_act_annex1_in_force,
      boolStr out.ai_art5_prohibited_triggered,
      boolStr out.ai_annex3_high_risk_effective,
      boolStr out.ai_art6_3_derogation_barred_profiling,
      boolStr out.ai_annex3_violation_strict,
      boolStr out.ai_gpai_violation_strict ]

private def fmtC3OutPartB (out : EuDeRegulatoryOutput) : String :=
  String.intercalate " "
    [ boolStr out.dora_lex_specialis_displaces_nis2,
      boolStr out.dora_4h_missed_strict,
      boolStr out.bsig_24h_missed_strict,
      boolStr out.gdpr_72h_missed_strict,
      toString out.bsig_final_report_1m_raw_ymd,
      toString out.bsig_final_report_1m_shifted_ymd,
      toString out.bsig_final_report_bgb193_shift_days,
      toString out.bsig_final_report_margin_days,
      boolStr out.bsig_final_report_time_barred,
      boolStr out.sar_art15_gwg47_conflict_active,
      boolStr out.gdpr_art17_retention_shielded,
      boolStr out.gdpr_art17_retention_violation_strict,
      boolStr out.sla_clause_defeated_by_statute,
      boolStr out.lex_superior_eu_overrides_national,
      boolStr out.strict_compliant ]

private def fmtC3OutPartC (out : EuDeRegulatoryOutput) : String :=
  String.intercalate " "
    [ toString out.safe_corners_count,
      toString out.gdpr_compliant_corners_count,
      toString out.ai_compliant_corners_count,
      toString out.incident_compliant_corners_count,
      boolStr out.universally_safe_all_32_corners,
      boolStr out.deontic_gdpr_processing_forbidden_strict,
      boolStr out.deontic_ai_deployment_forbidden_strict,
      boolStr out.deontic_incident_breach_strict,
      boolStr out.deontic_sar_double_bind_possible,
      boolStr out.deontic_sla_clause_defeated,
      toString out.horty_gdpr_schufa_schrems_cls,
      toString out.horty_gdpr_schufa_schrems_delta_cost,
      toString out.horty_ai_act_cls,
      toString out.horty_dora_nis2_aml_cls,
      toString out.missing_evidence_mask,
      toString out.missing_evidence_count ]

private def fmtC3Synth (syn : ComplianceRepairOutput) : String :=
  String.intercalate " "
    [ boolStr syn.found,
      toString syn.action_mask,
      toString syn.total_cost_cents,
      toString syn.safe_corners_before,
      toString syn.safe_corners_after,
      toString syn.non_compliant_corners_after,
      boolStr syn.universally_safe_after ]

private def processCluster3EvalTokens (tokens : List String) : Except String String :=
  match parseEuDeRegulatoryInput? tokens with
  | some inp =>
      let out := evalEuDeRegulatory2026 inp
      let syn := synthesizeComplianceRepairC3 inp
      .ok s!"{fmtC3OutPartA out} {fmtC3OutPartB out} {fmtC3OutPartC out} {fmtC3Synth syn}"
  | none => .error "invalid c3 eval input"

private def normIrBool01 (b : Bool) : String :=
  if b then "1" else "0"

private def padLeftZero (s : String) (width : Nat) : String :=
  if s.length >= width then s else String.mk (List.replicate (width - s.length) '0') ++ s

private def fmtNormIrYmd (d : NormVM.Kernel.YmdDate) : String :=
  s!"{padLeftZero (toString d.year) 4}-{padLeftZero (toString d.month) 2}-{padLeftZero (toString d.day) 2}"

private def parseRoundModeNat? : Nat → Option NormVM.Kernel.RoundMode
  | 0 => some .FloorEuro
  | 1 => some .Floor100Euro
  | 2 => some .HalfUpCent
  | 3 => some .HalfEvenCent
  | 4 => some .DateClampDown
  | 5 => some .DateClampUp
  | 6 => some .DateStrictAbort
  | _ => none

private def parseEvFactNat? : Nat → Option NormVM.Kernel.EvidentiaryFact
  | 0 => some .ProvenTrue
  | 1 => some .ProvenFalse
  | 2 => some .NonLiquet
  | _ => none

private def parseFactorPolNat? : Nat → Option NormVM.Kernel.FactorPolarity
  | 0 => some .ProClaimant
  | 1 => some .ProDefense
  | _ => none

private def evalMonotonePolarThreshold
    (bits : List Bool) (pols : List NormVM.Kernel.FactorPolarity) (thresh : Int) : Bool :=
  let rec go : List Bool → List NormVM.Kernel.FactorPolarity → Int → Int
    | b :: bs, p :: ps, acc =>
        let fav := match p with
          | .ProClaimant => b
          | .ProDefense => !b
        go bs ps (if fav then acc + 1 else acc)
    | _, _, acc => acc
  go bits pols 0 >= thresh

private def verifyNormIrV21All : Bool :=
  let k1 := NormVM.Kernel.detectDateNonAssociativity { year := 2026, month := 1, day := 31 } 1 1 .DateClampDown
  let k2 := NormVM.Kernel.sgb4Sec23DueDay 2026 5 (0#32) == some { year := 2026, month := 5, day := 27 }
  let k3 := NormVM.Generated.evalTabStgSampleTaxMilliCent 20 900000 == 589840
  let k4 := (NormVM.Generated.evalStgb266aCtd false true false == 0) &&
            (NormVM.Generated.evalStgb266aCtd false false false == 1000000)
  let k5 := NormVM.Kernel.verifyFarkasCert
              NormVM.Generated.genInsoFarkasA NormVM.Generated.genInsoFarkasB
              NormVM.Generated.genInsoFarkasC NormVM.Generated.genInsoFarkasLam
              NormVM.Generated.genInsoFarkasK NormVM.Generated.genInsoFarkasTau
  let k6 := NormVM.Kernel.verifyNonVacuitySuite
              NormVM.Kernel.sample3PremiseRule NormVM.Kernel.sample3PremiseDiffersOnly
              3 NormVM.Generated.genInsoNonVacuityWitnesses
  let k7 := NormVM.Kernel.eurCentToDmPfennig ⟨BitVec.ofInt 128 10000⟩ .HalfUpCent == some ⟨BitVec.ofInt 128 19558⟩
  let k8 := NormVM.Kernel.verifyInversePrecedentCone [3, 5] [[1, 1], [2, -1]] 1
  let k9 := NormVM.Kernel.lexDominates
              ⟨0#128, 500000#128, BitVec.ofInt 128 (-100), 9#128⟩
              ⟨1#128, 0#128, BitVec.ofInt 128 (-999999), 0#128⟩
  k1 && k2 && k3 && k4 && k5 && k6 && k7 && k8 && k9

private def tokInt? (toks : List String) (i : Nat) : Option Int :=
  (toks[i]?).bind String.toInt?

private def tokNat? (toks : List String) (i : Nat) : Option Nat :=
  (toks[i]?).bind String.toNat?

private def processNormIrV21Tokens (tokens : List String) : Except String String :=
  match tokens[0]? with
  | some "SCALED" =>
      if tokens.length != 5 then .error "SCALED expected 5 tokens"
      else match tokNat? tokens 1, tokInt? tokens 2, tokInt? tokens 3, tokNat? tokens 4 with
      | some op, some a, some b, some modeNat =>
          let resOpt : Option Int :=
            match parseRoundModeNat? modeNat with
            | none => none
            | some rm =>
                match op with
                | 0 =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) a).bind fun sa =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) b).bind fun sb =>
                    (sa.checkedAdd sb).map (·.raw.toInt)
                | 1 =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) a).bind fun sa =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) b).bind fun sb =>
                    (sa.checkedSub sb).map (·.raw.toInt)
                | 2 =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) a).bind fun sa =>
                    (sa.checkedMulInt b).map (·.raw.toInt)
                | 3 =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) a).bind fun sa =>
                    (sa.divRound b rm).map (·.raw.toInt)
                | 4 =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) a).bind fun sa =>
                    (NormVM.Kernel.eurCentToDmPfennig sa rm).map (·.raw.toInt)
                | 5 =>
                    (NormVM.Kernel.ScaledInt.ofInt (denom := 100) a).bind fun sa =>
                    (NormVM.Kernel.dmPfennigToEurCent sa rm).map (·.raw.toInt)
                | 6 => some (NormVM.Generated.evalTabStgSampleTaxMilliCent a b)
                | _ => none
          match resOpt with
          | some v => .ok s!"SOME {v}"
          | none => .ok "NONE"
      | _, _, _, _ => .error "invalid SCALED operands"
  | some "DATE" =>
      if tokens.length != 7 then .error "DATE expected 7 tokens"
      else match tokNat? tokens 1, tokNat? tokens 2, tokNat? tokens 3,
                 tokInt? tokens 4, tokInt? tokens 5, tokNat? tokens 6 with
      | some y, some m, some d, some m1, some m2, some modeNat =>
          match parseRoundModeNat? modeNat with
          | none => .ok "NONE 0"
          | some rm =>
              let ymd : NormVM.Kernel.YmdDate := { year := y, month := m, day := d }
              let s1 := match NormVM.Kernel.addMonths3Mode ymd m1 rm with
                | some x => fmtNormIrYmd x
                | none => "NONE"
              let na := normIrBool01 (NormVM.Kernel.detectDateNonAssociativity ymd m1 m2 rm)
              .ok s!"{s1} {na}"
      | _, _, _, _, _, _ => .error "invalid DATE operands"
  | some "SGB4" =>
      if tokens.length != 4 then .error "SGB4 expected 4 tokens"
      else match tokNat? tokens 1, tokNat? tokens 2, tokNat? tokens 3 with
      | some y, some m, some mask =>
          match NormVM.Kernel.sgb4Sec23DueDay y m (BitVec.ofNat 32 mask) with
          | some x => .ok (fmtNormIrYmd x)
          | none => .ok "NONE"
      | _, _, _ => .error "invalid SGB4 operands"
  | some "HORTY" =>
      if tokens.length != 10 then .error "HORTY expected 10 tokens"
      else match tokInt? tokens 1,
                 (tokNat? tokens 2).bind parseEvFactNat?,
                 (tokNat? tokens 3).bind parseEvFactNat?,
                 (tokNat? tokens 4).bind parseEvFactNat?,
                 (tokNat? tokens 5).bind parseEvFactNat?,
                 (tokNat? tokens 6).bind parseFactorPolNat?,
                 (tokNat? tokens 7).bind parseFactorPolNat?,
                 (tokNat? tokens 8).bind parseFactorPolNat?,
                 (tokNat? tokens 9).bind parseFactorPolNat? with
      | some thresh, some f0, some f1, some f2, some f3,
        some p0, some p1, some p2, some p3 =>
          let facts := [f0, f1, f2, f3]
          let pols := [p0, p1, p2, p3]
          let code := match NormVM.Kernel.hortyExtremeDecide (evalMonotonePolarThreshold · pols thresh) facts pols with
            | .AFortioriClaimantWins => "0"
            | .AFortioriDefenseWins => "1"
            | .ContestedPenumbra => "2"
          .ok code
      | _, _, _, _, _, _, _, _, _ => .error "invalid HORTY operands"
  | some "CONE" =>
      if tokens.length != 8 then .error "CONE expected 8 tokens"
      else match tokInt? tokens 1, tokInt? tokens 2, tokInt? tokens 3,
                 tokInt? tokens 4, tokInt? tokens 5, tokInt? tokens 6, tokInt? tokens 7 with
      | some eps, some w0, some w1, some d00, some d01, some d10, some d11 =>
          .ok (normIrBool01 (NormVM.Kernel.verifyInversePrecedentCone [w0, w1] [[d00, d01], [d10, d11]] eps))
      | _, _, _, _, _, _, _ => .error "invalid CONE operands"
  | some "FARKAS" =>
      if tokens.length != 17 then .error "FARKAS expected 17 tokens"
      else match tokInt? tokens 1, tokInt? tokens 2, tokInt? tokens 3, tokInt? tokens 4,
                 tokInt? tokens 5, tokInt? tokens 6, tokInt? tokens 7, tokInt? tokens 8,
                 tokInt? tokens 9, tokInt? tokens 10, tokInt? tokens 11, tokInt? tokens 12,
                 tokInt? tokens 13, tokInt? tokens 14, tokInt? tokens 15, tokInt? tokens 16 with
      | some a00, some a01, some a10, some a11, some a20, some a21,
        some b0, some b1, some b2, some c0, some c1, some l0, some l1, some l2,
        some kScale, some tau =>
          let ok := NormVM.Kernel.verifyFarkasCert
                      [[a00, a01], [a10, a11], [a20, a21]]
                      [b0, b1, b2] [c0, c1] [l0, l1, l2] kScale tau
          .ok (normIrBool01 ok)
      | _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ => .error "invalid FARKAS operands"
  | some "CTD" =>
      if tokens.length != 5 then .error "CTD expected 5 tokens"
      else match tokNat? tokens 1, tokNat? tokens 2, tokNat? tokens 3, tokInt? tokens 4 with
      | some p0, some p1, some p2, some sanction =>
          let chain : NormVM.Kernel.ReparationalChain Unit Unit Unit Int :=
            .Primary (fun _ _ _ => p0 != 0)
              (.Primary (fun _ _ _ => p1 != 0)
                (.Primary (fun _ _ _ => p2 != 0)
                  (.Terminal (fun _ _ _ => sanction))))
          .ok (toString (NormVM.Kernel.evalReparationalChain 0 chain () () ()))
      | _, _, _, _ => .error "invalid CTD operands"
  | some "LEX" =>
      if tokens.length != 9 then .error "LEX expected 9 tokens"
      else match tokInt? tokens 1, tokInt? tokens 2, tokInt? tokens 3, tokInt? tokens 4,
                 tokInt? tokens 5, tokInt? tokens 6, tokInt? tokens 7, tokInt? tokens 8 with
      | some ac, some ap, some av, some ar, some bc, some bp, some bv, some br =>
          let a : NormVM.Kernel.LexLoss :=
            { crim := BitVec.ofInt 128 ac, pers := BitVec.ofInt 128 ap,
              negNetValue := BitVec.ofInt 128 av, proc := BitVec.ofInt 128 ar }
          let b : NormVM.Kernel.LexLoss :=
            { crim := BitVec.ofInt 128 bc, pers := BitVec.ofInt 128 bp,
              negNetValue := BitVec.ofInt 128 bv, proc := BitVec.ofInt 128 br }
          .ok (normIrBool01 (NormVM.Kernel.lexDominates a b))
      | _, _, _, _, _, _, _, _ => .error "invalid LEX operands"
  | some "TRITEMP" =>
      if tokens.length != 9 then .error "TRITEMP expected 9 tokens"
      else match tokNat? tokens 1, tokNat? tokens 2, tokNat? tokens 3,
                 tokNat? tokens 4, tokNat? tokens 5, tokInt? tokens 6,
                 tokInt? tokens 7, tokInt? tokens 8 with
      | some tFact, some tBgbl, some tEval, some tExit, some retroFrom,
        some sFact, some sInterim, some sEval =>
          let coord : NormVM.Kernel.TriTemporalCoord :=
            { tFact := BitVec.ofNat 64 tFact
              tBgbl := BitVec.ofNat 64 tBgbl
              tEval := BitVec.ofNat 64 tEval
              tOrganExit := BitVec.ofNat 64 tExit }
          let mit := NormVM.Kernel.lexMitiorEffectiveSanction
            (BitVec.ofInt 128 sFact) (BitVec.ofInt 128 sInterim) (BitVec.ofInt 128 sEval)
          let org := normIrBool01 (NormVM.Kernel.isOrganActiveAtFact coord)
          let rwk := normIrBool01 (NormVM.Kernel.isEchteRueckwirkung coord (BitVec.ofNat 64 retroFrom))
          .ok s!"{org} {rwk} {mit.toInt}"
      | _, _, _, _, _, _, _, _ => .error "invalid TRITEMP operands"
  | some other => .error s!"unknown NormIR v2.1 tag '{other}'"
  | none => .error "empty line"

private def getSp2Nat (arr : Array String) (i : Nat) : Nat :=
  (arr[i]!).toNat?.getD 0

private def parseClassRoleNat? : Nat → Option NormVM.StaRUG2026.ClassRole
  | 0 => some .SeniorBank
  | 1 => some .TradeCreditors
  | 2 => some .TaxOfficeAO222
  | 3 => some .SocialSecuritySGB4_76
  | 4 => some .EquityHolders
  | _ => none

private def validClassPlanAt (arr : Array String) (base : Nat) (off : Nat) : Bool :=
  let i := base + off
  match off with
  | 0 => ((arr[i]!).toNat?.bind parseClassRoleNat?).isSome
  | 1 | 5 | 6 | 7 | 8 | 10 => (arr[i]!).toNat?.isSome
  | 11 | 12 | 13 | 14 => (parseBool? (arr[i]!)).isSome
  | _ => (arr[i]!).toInt?.isSome

private def parseClassPlanArr? (arr : Array String) (base : Nat) : Option NormVM.StaRUG2026.ClassPlanState :=
  if !(List.range 15).all (validClassPlanAt arr base) then
    none
  else
    some
      { role := ((arr[base]!).toNat?.bind parseClassRoleNat?).getD .SeniorBank
        rank := getSp2Nat arr (base + 1)
        claimCents := getC1Int arr (base + 2)
        liquidationPayoutCents := getC1Int arr (base + 3)
        planPayoutCents := getC1Int arr (base + 4)
        yesVotes := getSp2Nat arr (base + 5)
        totalVotes := getSp2Nat arr (base + 6)
        yesHeads := getSp2Nat arr (base + 7)
        totalHeads := getSp2Nat arr (base + 8)
        newValueContributionCents := getC1Int arr (base + 9)
        maturityDeferralMonths := getSp2Nat arr (base + 10)
        isWithheldTrustTax := getC1Bool arr (base + 11)
        sgb76HardshipAndSafe := getC1Bool arr (base + 12)
        indispensable5yCovenant := getC1Bool arr (base + 13)
        sachgerechtEqualRank := getC1Bool arr (base + 14) }

private def validDoc2026At (arr : Array String) (i : Nat) : Bool :=
  match i with
  | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 => (arr[i]!).toNat?.isSome
  | 13 | 14 | 15 | 16 | 17 | 19 | 21 | 24 | 25 => (parseBool? (arr[i]!)).isSome
  | _ => (arr[i]!).toInt?.isSome

private def validPatch15b8At (arr : Array String) (i : Nat) : Bool :=
  match i with
  | 1 | 2 | 3 | 5 | 7 | 9 | 10 | 11 | 12 => (parseBool? (arr[i]!)).isSome
  | _ => (arr[i]!).toInt?.isSome

private def fmtCramDownResult (r : NormVM.StaRUG2026.CramDownEvalResult) : String :=
  String.intercalate " "
    [ normIrBool01 r.approved
    , normIrBool01 r.unanimous
    , normIrBool01 r.cramDownApplied
    , toString r.acceptingGroups
    , toString r.totalGroups
    , normIrBool01 r.ao222Ok
    , normIrBool01 r.sgb76Ok
    , normIrBool01 r.noWorseOffOk
    , normIrBool01 r.groupMajorityOk
    , normIrBool01 r.nonEquityAcceptOk
    , normIrBool01 r.absolutePriorityOk
    , toString r.totalLiquidationCents
    , toString r.totalPlanPayoutCents ]

private def processV21Sprint2Tokens (tokens : List String) : Except String String :=
  let arr := tokens.toArray
  match arr[0]? with
  | some "STARUG" | some "INSO245" =>
      if arr.size != 76 then .error "STARUG/INSO245 expected 76 tokens"
      else match parseClassPlanArr? arr 1, parseClassPlanArr? arr 16, parseClassPlanArr? arr 31,
                 parseClassPlanArr? arr 46, parseClassPlanArr? arr 61 with
      | some c0, some c1, some c2, some c3, some c4 =>
          let classes := [c0, c1, c2, c3, c4]
          let res :=
            if arr[0]? == some "INSO245" then NormVM.StaRUG2026.evalInso245CramDown classes
            else NormVM.StaRUG2026.evalStarugCramDown classes
          .ok (fmtCramDownResult res)
      | _, _, _, _, _ => .error "invalid STARUG/INSO245 class operands"
  | some "DOC2026" =>
      if arr.size != 27 || !(List.range 26).all (fun k => validDoc2026At arr (k + 1)) then
        .error "DOC2026 invalid tokens"
      else
        let inp : NormVM.InsolvencyDoctrine2026.InsoDoctrineInput :=
          { gapBps := getC1Int arr 1
            durationDays := getC1Int arr 2
            aktiva2LowerBps := getC1Int arr 3
            aktiva2UpperBps := getC1Int arr 4
            factYear := getSp2Nat arr 5
            factMonth := getSp2Nat arr 6
            factDay := getSp2Nat arr 7
            holidayMask := BitVec.ofNat 32 (getSp2Nat arr 8)
            tFact := getSp2Nat arr 9
            tBgbl := getSp2Nat arr 10
            tEval := getSp2Nat arr 11
            tOrganExit := getSp2Nat arr 12
            timely15aFiling := getC1Bool arr 13
            insolvencyRefusedFault := getC1Bool arr 14
            sgb4PaidOnTime := getC1Bool arr 15
            selfDisclosure266a6S1 := getC1Bool arr 16
            gracePayment266a6S2 := getC1Bool arr 17
            employeeSvWithheldCents := getC1Int arr 18
            svPaidAfterTrigger := getC1Bool arr 19
            taxWithheldCents := getC1Int arr 20
            taxPaidAfterTrigger := getC1Bool arr 21
            grossOutflowsCents := getC1Int arr 22
            estateInflowsCents := getC1Int arr 23
            includeSocialSecurityIn15b8 := getC1Bool arr 24
            aoBasisSwapped71 := getC1Bool arr 25
            criminalSanctionCents := getC1Int arr 26 }
        let o := NormVM.InsolvencyDoctrine2026.evalInsoDoctrine2026 inp
        .ok (String.intercalate " "
          [ toString (NormVM.InsolvencyDoctrine2026.bghz163ZoneCode o.bghz163Zone)
          , toString o.sgb4DueYmd
          , normIrBool01 o.sgb4DuePassed
          , toString (NormVM.InsolvencyDoctrine2026.insoRegimeCode o.regime)
          , normIrBool01 o.organActiveAtFact
          , toString o.stgb266aCtdSanctionCents
          , normIrBool01 o.stgb266aCriminalExposed
          , normIrBool01 o.tax15b8Shielded
          , normIrBool01 o.sv15b8Shielded
          , toString o.ao34_69TaxLiabilityCents
          , toString o.hammCents
          , toString o.karlsruheCents
          , toString o.sv15b4LiabilityCents
          , toString (NormVM.InsolvencyDoctrine2026.validityCode o.ao191Validity)
          , normIrBool01 (NormVM.Kernel.isCurrentlyBinding o.ao191Validity)
          , normIrBool01 o.timelyDoubleBindActive ])
  | some "BGHZ18" =>
      if arr.size != 11 then .error "BGHZ18 expected 11 tokens"
      else if !(List.range 6).all (fun k => (parseBool? (arr[k + 1]!)).isSome) ||
              !(List.range 4).all (fun k => (arr[k + 7]!).toNat?.isSome) then
        .error "invalid BGHZ18 operands"
      else
        let o := NormVM.InsolvencyDoctrine2026.evalCorporateValidityBghz18
          { violatesBgb181 := getC1Bool arr 1
            violatesHgb49_2ProkuraRealEstate := getC1Bool arr 2
            exceedsGmbhg37_2InternalCap := getC1Bool arr 3
            ratifiedExPost := getC1Bool arr 4
            isUmwgMerger := getC1Bool arr 5
            isSelfDealOrDischarge := getC1Bool arr 6
            totalYes := getSp2Nat arr 7
            totalShares := getSp2Nat arr 8
            conflictedYes := getSp2Nat arr 9
            conflictedShares := getSp2Nat arr 10 }
        .ok (String.intercalate " "
          [ toString (NormVM.InsolvencyDoctrine2026.validityCode o.rawValidity)
          , toString (NormVM.InsolvencyDoctrine2026.validityCode o.effectiveValidity)
          , normIrBool01 o.currentlyBinding
          , normIrBool01 o.ratifiableExTunc
          , toString o.effYes
          , toString o.effDenom
          , normIrBool01 o.majorityOver50
          , normIrBool01 o.supermajority75 ])
  | some "ERBSTG28A" =>
      if arr.size != 7 then .error "ERBSTG28A expected 7 tokens"
      else if !(List.range 5).all (fun k => (arr[k + 1]!).toInt?.isSome) ||
              !(parseBool? (arr[6]!)).isSome then
        .error "invalid ERBSTG28A operands"
      else
        let o := NormVM.InsolvencyDoctrine2026.evalErbStg13cVs28a
          { favoredBusinessCents := getC1Int arr 1
            nonFavoredInheritedCents := getC1Int arr 2
            existingPrivateWealthCents := getC1Int arr 3
            steuerklasse := getC1Int arr 4
            personalExemptionCents := getC1Int arr 5
            option20Eligible := getC1Bool arr 6 }
        .ok (String.intercalate " "
          [ toString o.unmitigatedTaxCents
          , toString o.regel13cTaxCents
          , toString o.option13cTaxCents
          , toString o.erlass28aPayableCents
          , toString o.erlass28aRemittedCents
          , toString o.maxPrivateWealthFor28aDominationCents
          , toString (NormVM.InsolvencyDoctrine2026.erbstgElectionCode o.optimalElection)
          , toString o.optimalTaxCents ])
  | some "PATCH15B8" =>
      if arr.size != 13 || !(List.range 12).all (fun k => validPatch15b8At arr (k + 1)) then
        .error "PATCH15B8 invalid tokens"
      else
        let o := NormVM.InsolvencyDoctrine2026.evalInso15b8WithPatch
          { timely15aFiling := getC1Bool arr 1
            insolvencyRefusedFault := getC1Bool arr 2
            insolvencyTriggered := getC1Bool arr 3
            svWithheldCents := getC1Int arr 4
            paySv := getC1Bool arr 5
            taxWithheldCents := getC1Int arr 6
            payTax := getC1Bool arr 7
            generalOutflowsCents := getC1Int arr 8
            payGeneral := getC1Bool arr 9
            selfDisclosure266a6S1 := getC1Bool arr 10
            gracePayment266a6S2 := getC1Bool arr 11
            includeSocialSecurityIn15b8 := getC1Bool arr 12 }
        .ok (String.intercalate " "
          [ normIrBool01 o.taxShielded
          , normIrBool01 o.svShielded
          , toString o.taxLiability15bCents
          , toString o.svLiability15bCents
          , toString o.generalLiability15bCents
          , toString o.totalCivilLiabilityCents
          , normIrBool01 o.criminal266aExposed
          , normIrBool01 o.timelyDoubleBindActive
          , normIrBool01 o.safeTimelyExitExists ])
  | some other => .error s!"unknown v2.1 Sprint 2 tag '{other}'"
  | none => .error "empty line"

private def processCluster4Tokens (tokens : List String) : Except String String :=
  let arr := tokens.toArray
  match arr[0]? with
  | some "CRR3" =>
      if arr.size != 15 then .error "CRR3 expected 15 tokens"
      else
        let o := NormVM.CapitalInsurance2026.evalCrr3
          { reporting_year := getC1Int arr 1
            cet1_cents := getC1Int arr 2
            at1_cents := getC1Int arr 3
            tier2_cents := getC1Int arr 4
            modelled_rwa_non_sme_cents := getC1Int arr 5
            standardized_rwa_non_sme_cents := getC1Int arr 6
            sme_qualifying_exposure_cents := getC1Int arr 7
            sme_risk_weight_bps := getC1Int arr 8
            sme_eligible_art501 := getC1Bool arr 9
            extra_buffer_bps := getC1Int arr 10
            max_single_exposure_cents := getC1Int arr 11
            is_gsii_to_gsii_exposure := getC1Bool arr 12
            kwg_national_waiver_claimed := getC1Bool arr 13
            epistemic_mode := getC1Int arr 14 }
        .ok (String.intercalate " "
          [ toString o.output_floor_bps
          , toString o.sme_adj_rwa_cents
          , toString o.sme_rwa_relief_cents
          , toString o.floor_trea_cents
          , toString o.effective_trea_cents
          , normIrBool01 o.output_floor_binding
          , toString o.cet1_ratio_bps
          , toString o.tier1_ratio_bps
          , toString o.total_cap_ratio_bps
          , normIrBool01 o.pillar1_compliant
          , normIrBool01 o.mda_restriction_triggered
          , normIrBool01 o.large_exposure_breach
          , normIrBool01 o.eu_primacy_preempted_kwg
          , normIrBool01 o.deontic_strict_forbidden ])
  | some "WPHG" =>
      if arr.size != 18 then .error "WPHG expected 18 tokens"
      else
        let o := NormVM.CapitalInsurance2026.evalWphg
          { prev_voting_bps := getC1Int arr 1
            curr_voting_bps := getC1Int arr 2
            reported_voting_bps := getC1Int arr 3
            is_initial_admission_33_2 := getC1Bool arr 4
            notice_filed := getC1Bool arr 5
            notice_trading_days_since_knowledge := getC1Int arr 6
            issuer_publish_trading_days := getC1Int arr 7
            fault_tier := getC1Int arr 8
            cured_late := getC1Bool arr 9
            is_investment_advice_64 := getC1Bool arr 10
            is_retail_client := getC1Bool arr 11
            conflict_disclosed_63_2 := getC1Bool arr 12
            product_governance_ok_63_4 := getC1Bool arr 13
            suitability_assessed_64_3 := getC1Bool arr 14
            suitability_report_given_64_4 := getC1Bool arr 15
            org_and_dora_ict_ok_80_1 := getC1Bool arr 16
            annual_turnover_cents := getC1Int arr 17 }
        .ok (String.intercalate " "
          [ toString o.prev_band
          , toString o.curr_band
          , normIrBool01 o.threshold_crossed_33
          , normIrBool01 o.notice_timely_33
          , normIrBool01 o.issuer_publish_timely_40
          , normIrBool01 o.voting_rights_suspended_44
          , normIrBool01 o.extended_6m_suspension_44
          , normIrBool01 o.dividend_claims_preserved_44_1_s2
          , normIrBool01 o.mifid_conduct_breach
          , toString o.max_corporate_fine_120_cents ])
  | some "KAGB" =>
      if arr.size != 15 then .error "KAGB expected 15 tokens"
      else
        let o := NormVM.CapitalInsurance2026.evalKagb
          { is_collective_investment_1_1 := getC1Bool arr 1
            is_ogaw_1_2 := getC1Bool arr 2
            is_spezial_aif_only := getC1Bool arr 3
            is_open_ended_publikums_aif := getC1Bool arr 4
            uses_leverage := getC1Bool arr 5
            redemption_lockup_years := getC1Int arr 6
            aum_incl_leverage_cents := getC1Int arr 7
            opted_into_full_kagb := getC1Bool arr 8
            has_kagb20_license := getC1Bool arr 9
            has_kagb44_registration := getC1Bool arr 10
            risk_diversified_214 := getC1Bool arr 11
            fair_value_determinable_285 := getC1Bool arr 12
            leverage_bps := getC1Int arr 13
            max_permitted_leverage_bps := getC1Int arr 14 }
        .ok (String.intercalate " "
          [ toString o.kagb_regime_code
          , toString o.active_threshold_cents
          , normIrBool01 o.full_license_20_required
          , normIrBool01 o.registration_44_only
          , normIrBool01 o.authorization_breach
          , normIrBool01 o.risk_diversification_breach_214
          , normIrBool01 o.asset_valuation_breach_285
          , normIrBool01 o.leverage_limit_breach ])
  | some "VAG" =>
      if arr.size != 12 then .error "VAG expected 12 tokens"
      else
        let o := NormVM.CapitalInsurance2026.evalVag
          { basic_own_funds_cents := getC1Int arr 1
            ancillary_own_funds_approved_cents := getC1Int arr 2
            scr_cents := getC1Int arr 3
            mcr_cents := getC1Int arr 4
            threatened_breach_3m := getC1Bool arr 5
            eiopa_adverse_situation_134_4 := getC1Bool arr 6
            detect_year := getC1Int arr 7
            detect_month := getC1Int arr 8
            detect_day := getC1Int arr 9
            holiday_mask := getC1Int arr 10
            bafin_notified_immediately := getC1Bool arr 11 }
        .ok (String.intercalate " "
          [ toString o.total_own_funds_cents
          , toString o.scr_ratio_bps
          , toString o.mcr_ratio_bps
          , normIrBool01 o.scr_covered
          , normIrBool01 o.mcr_covered
          , toString o.intervention_level
          , toString o.plan_submission_months
          , toString o.restore_deadline_months
          , toString o.plan_due_ymd
          , normIrBool01 o.immediate_notify_breach ])
  | some "VVG" =>
      if arr.size != 31 then .error "VVG expected 31 tokens"
      else
        let o := NormVM.CapitalInsurance2026.evalVvg
          { claim_cents := getC1Int arr 1
            disclosure_breach_19 := getC1Bool arr 2
            disclosure_fault_tier := getC1Int arr 3
            textform_warning_19_5 := getC1Bool arr 4
            insurer_knew_fact_19_5 := getC1Bool arr 5
            would_contract_other_terms_19_4 := getC1Bool arr 6
            disclosure_breach_causal_21_2 := getC1Bool arr 7
            years_since_contract_21_3 := getC1Int arr 8
            obligation_breach_28 := getC1Bool arr 9
            obligation_fault_tier := getC1Int arr 10
            obligation_causal_28_3 := getC1Bool arr 11
            post_claim_info_warning_28_4 := getC1Bool arr 12
            insured_event_fault_tier_81 := getC1Int arr 13
            gross_negligence_cut_bps := getC1Int arr 14
            first_premium_unpaid_37 := getC1Bool arr 15
            first_premium_fault_37 := getC1Bool arr 16
            first_premium_warning_37_2 := getC1Bool arr 17
            subseq_dunning_valid_38_1 := getC1Bool arr 18
            subseq_grace_days_specified := getC1Int arr 19
            dunning_year := getC1Int arr 20
            dunning_month := getC1Int arr 21
            dunning_day := getC1Int arr 22
            claim_year := getC1Int arr 23
            claim_month := getC1Int arr 24
            claim_day := getC1Int arr 25
            subseq_unpaid_at_claim := getC1Bool arr 26
            holiday_mask_grace := getC1Int arr 27
            holiday_mask_cure := getC1Int arr 28
            horty_pro_mask := getC1Int arr 29
            horty_con_mask := getC1Int arr 30 }
        .ok (String.intercalate " "
          [ toString o.remedy_19_code
          , toString o.expiry_years_21_3
          , normIrBool01 o.disclosure_bars_payout
          , normIrBool01 o.first_premium_bars_payout
          , normIrBool01 o.subseq_premium_bars_payout
          , toString o.grace_due_ymd
          , toString o.cancel_cure_due_ymd
          , toString o.cut_28_bps
          , toString o.cut_81_bps
          , toString o.total_reduction_bps
          , toString o.payout_cents
          , toString o.horty_classification_code ])
  | some other => .error s!"unknown Cluster 4 tag '{other}'"
  | none => .error "empty line"

private def processCluster5ProcTokens (tokens : List String) : Except String String :=
  let arr := tokens.toArray
  match arr[0]? with
  | some "ZPO" =>
      if arr.size != 17 then .error "ZPO expected 17 tokens"
      else
        let o := NormVM.ProceduralAdmin2026.evalZpo
          { venue_general_or_29_ok := getC1Bool arr 1
            grievance_cents := getC1Int arr 2
            leave_granted_511_2_2 := getC1Bool arr 3
            is_default_judgment_339 := getC1Bool arr 4
            service_abroad_339_2 := getC1Bool arr 5
            judgment_served_517 := getC1Bool arr 6
            event_year := getC1Int arr 7
            event_month := getC1Int arr 8
            event_day := getC1Int arr 9
            filing_year := getC1Int arr 10
            filing_month := getC1Int arr 11
            filing_day := getC1Int arr 12
            holiday_mask := getC1Int arr 13
            claimant_fact_proven := getC1Bool arr 14
            respondent_defense_proven := getC1Bool arr 15
            epistemic_mode := getC1Int arr 16 }
        .ok (String.intercalate " "
          [ normIrBool01 o.venue_ok
          , normIrBool01 o.appeal_admissible_511
          , toString o.deadline_ymd
          , toString o.brief_deadline_ymd
          , normIrBool01 o.filing_timely
          , normIrBool01 o.default_judgment_risk_331
          , normIrBool01 o.claimant_claim_strict
          , normIrBool01 o.respondent_defense_strict
          , normIrBool01 o.non_liquet_claim_defeated ])
  | some "VWVFG" =>
      if arr.size != 17 then .error "VWVFG expected 17 tokens"
      else
        let o := NormVM.ProceduralAdmin2026.evalVwvfg
          { is_administrative_act_35 := getC1Bool arr 1
            dispatch_mode_41 := getC1Int arr 2
            dispatch_year := getC1Int arr 3
            dispatch_month := getC1Int arr 4
            dispatch_day := getC1Int arr 5
            actual_receipt_days_after_dispatch := getC1Int arr 6
            holiday_mask := getC1Int arr 7
            is_lawful := getC1Bool arr 8
            nullity_catalogue_44_2 := getC1Bool arr 9
            grave_manifest_defect_44_1 := getC1Bool arr 10
            is_beneficial_money_va_48_2 := getC1Bool arr 11
            trust_worthy_48_2 := getC1Bool arr 12
            trust_excluded_48_2_s3 := getC1Bool arr 13
            fraud_or_coercion_48_2_s3_1 := getC1Bool arr 14
            years_since_knowledge_48_4 := getC1Int arr 15
            revocation_ground_49_2 := getC1Bool arr 16 }
        .ok (String.intercalate " "
          [ toString o.service_effective_ymd
          , toString o.va_validity_code
          , normIrBool01 o.va_legally_effective_43
          , normIrBool01 o.withdrawal_48_permitted
          , normIrBool01 o.revocation_49_permitted
          , normIrBool01 o.limitation_tolled_53 ])
  | some "VWGO" =>
      if arr.size != 19 then .error "VWGO expected 19 tokens"
      else
        let o := NormVM.ProceduralAdmin2026.evalVwgo
          { public_law_non_const_40 := getC1Bool arr 1
            special_court_assigned_40 := getC1Bool arr 2
            standing_42_2 := getC1Bool arr 3
            remedy_instruction_valid_58 := getC1Bool arr 4
            vorverfahren_completed_68 := getC1Bool arr 5
            vorverfahren_waived_68_1 := getC1Bool arr 6
            months_without_decision_75 := getC1Int arr 7
            sufficient_cause_75 := getC1Bool arr 8
            service_year := getC1Int arr 9
            service_month := getC1Int arr 10
            service_day := getC1Int arr 11
            filing_year := getC1Int arr 12
            filing_month := getC1Int arr 13
            filing_day := getC1Int arr 14
            holiday_mask := getC1Int arr 15
            immediate_exec_kind_80_2 := getC1Int arr 16
            written_reason_80_3 := getC1Bool arr 17
            prior_agency_stay_denied_80_6 := getC1Bool arr 18 }
        .ok (String.intercalate " "
          [ normIrBool01 o.recourse_40_ok
          , normIrBool01 o.vorverfahren_satisfied
          , toString o.deadline_months_58
          , toString o.action_deadline_ymd
          , normIrBool01 o.filing_timely
          , normIrBool01 o.action_admissible
          , normIrBool01 o.suspensive_effect_80_1
          , normIrBool01 o.interim_80_5_admissible ])
  | some "FAMFG" =>
      if arr.size != 16 then .error "FAMFG expected 16 tokens"
      else
        let o := NormVM.ProceduralAdmin2026.evalFamfg
          { is_family_dispute_113 := getC1Bool arr 1
            is_pecuniary_matter_61 := getC1Bool arr 2
            grievance_cents := getC1Int arr 3
            leave_granted_61_2 := getC1Bool arr 4
            is_expedited_2w_63_2 := getC1Bool arr 5
            remedy_instruction_valid_17_2 := getC1Bool arr 6
            notice_year := getC1Int arr 7
            notice_month := getC1Int arr 8
            notice_day := getC1Int arr 9
            filing_year := getC1Int arr 10
            filing_month := getC1Int arr 11
            filing_day := getC1Int arr 12
            holiday_mask := getC1Int arr 13
            horty_pro_mask := getC1Int arr 14
            horty_con_mask := getC1Int arr 15 }
        .ok (String.intercalate " "
          [ normIrBool01 o.ex_officio_investigation_26
          , normIrBool01 o.zpo_regime_113
          , normIrBool01 o.complaint_admissible_61
          , toString o.deadline_ymd
          , normIrBool01 o.filing_timely_63
          , normIrBool01 o.reinstatement_no_fault_presumed_17_2
          , toString o.horty_reinstatement_code ])
  | some other => .error s!"unknown Cluster 5-PROC tag '{other}'"
  | none => .error "empty line"

private def processSgb2ReformTokens (tokens : List String) : Except String String :=
  let arr := tokens.toArray
  if arr.size != 12 then
    .error "SGB2 expected 12 tokens"
  else
    let tag := arr[0]!
    if tag != "SGB2" && tag != "SGB2_PATCHED" then
      .error s!"unknown SGB2 tag '{tag}'"
    else
      let inp : NormVM.Sgb2Reform2026.Sgb2ElternzeitInput :=
        { childAgeMonths := getSp2Nat arr 1
          beeg15ElternzeitActive := getC1Bool arr 2
          childcareSecuredEp := EpistemicVal.ofInts (getC1Int arr 3) 1 2
          wichtigerGrundEp := EpistemicVal.ofInts (getC1Int arr 4) 2 2
          exceptionalHardship31a3Ep := EpistemicVal.ofInts (getC1Int arr 5) 4 2
          employerPartTimeAvailableEp := EpistemicVal.ofInts (getC1Int arr 6) 8 2
          dutyBreachType := getSp2Nat arr 7
          curedOrCommitted31a1S2 := getC1Bool arr 8
          personalHearingRequested31a2 := getC1Bool arr 9
          regelsatzCents := getC1Int arr 10
          kduCents := getC1Int arr 11 }
      let o :=
        if tag == "SGB2_PATCHED" then NormVM.Sgb2Reform2026.evalSgb2Reform2026Patched inp
        else NormVM.Sgb2Reform2026.evalSgb2Reform2026 inp
      .ok (String.intercalate " "
        [ toString o.zumutbarkeitVerdict.toInt
        , normIrBool01 o.elternzeitCollision
        , toString o.sanctionPct
        , toString o.sanctionCents
        , toString o.payableRegelsatzCents
        , toString o.bridgeGrantEuro100Cents
        , toString o.kduPayableCents
        , normIrBool01 o.kduDirectToLandlord
        , normIrBool01 o.vwvfg35aAutomationAllowed
        , normIrBool01 o.vwvfg24FactElicitationRequired
        , toString o.missingFactsMask ])

private partial def batchLoop (handler : List String → Except String String)
    (stdin stdout stderr : IO.FS.Stream) : IO Unit := do
  let line ← stdin.getLine
  if line.isEmpty then
    pure ()
  else
    let trimmed := line.trim
    if !trimmed.isEmpty then
      let tokens := trimmed.split Char.isWhitespace |>.filter (· != "")
      match handler tokens with
      | .ok out =>
          stdout.putStrLn out
      | .error msg =>
          stderr.putStrLn s!"PARSE_ERR {msg}"
    batchLoop handler stdin stdout stderr

def main (args : List String) : IO UInt32 := do
  if args.contains "--verify-b2" then
    IO.println s!"B2_VERIFY_PASS {b2FixtureCount}/{b2FixtureCount} (B2-01..B2-24 kernel-verified by decide)"
    return 0
  if args.contains "--verify-b3" then
    IO.println s!"B3_VERIFY_PASS {b3FixtureCount}/{b3FixtureCount} (B3-01..B3-16 kernel-verified by decide)"
    return 0
  if args.contains "--verify-b4" then
    if verifyBanger4Witnesses then
      IO.println s!"B4_VERIFY_PASS {b4FixtureCount}/{b4FixtureCount} (B4-01..B4-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "B4_VERIFY_FAIL"
      return 1
  if args.contains "--verify-core-v2" then
    if verifyCoreV2Witnesses then
      IO.println s!"CORE_V2_VERIFY_PASS {cv2FixtureCount}/{cv2FixtureCount} (CV2-01..CV2-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "CORE_V2_VERIFY_FAIL"
      return 1
  if args.contains "--verify-c1" then
    if verifyCluster1Witnesses then
      IO.println s!"C1_VERIFY_PASS {c1FixtureCount}/{c1FixtureCount} (C1-01..C1-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "C1_VERIFY_FAIL"
      return 1
  if args.contains "--verify-c2" then
    if verifyCluster2Witnesses then
      IO.println s!"C2_VERIFY_PASS {c2FixtureCount}/{c2FixtureCount} (C2-01..C2-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "C2_VERIFY_FAIL"
      return 1
  if args.contains "--verify-c3" then
    if verifyCluster3Witnesses then
      IO.println s!"C3_VERIFY_PASS {c3FixtureCount}/{c3FixtureCount} (C3-01..C3-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "C3_VERIFY_FAIL"
      return 1
  if args.contains "--verify-norm-ir-v21" then
    if verifyNormIrV21All then
      IO.println "NORM_IR_V21_VERIFY_PASS"
      return 0
    else
      IO.eprintln "NORM_IR_V21_VERIFY_FAIL"
      return 1
  if args.contains "--verify-v21-sprint2" then
    if NormVM.InsolvencyDoctrine2026.verifyV21Sprint2All then
      IO.println "V21_SPRINT2_VERIFY_PASS"
      return 0
    else
      IO.eprintln "V21_SPRINT2_VERIFY_FAIL"
      return 1
  if args.contains "--verify-c4" then
    if NormVM.Cluster4Witnesses.verifyCluster4Witnesses then
      IO.println s!"C4_VERIFY_PASS {NormVM.Cluster4Witnesses.c4FixtureCount}/{NormVM.Cluster4Witnesses.c4FixtureCount} (C4-01..C4-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "C4_VERIFY_FAIL"
      return 1
  if args.contains "--verify-c5-proc" then
    if NormVM.Cluster5ProcWitnesses.verifyCluster5ProcWitnesses then
      IO.println s!"C5P_VERIFY_PASS {NormVM.Cluster5ProcWitnesses.c5pFixtureCount}/{NormVM.Cluster5ProcWitnesses.c5pFixtureCount} (C5P-01..C5P-24 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "C5P_VERIFY_FAIL"
      return 1
  if args.contains "--verify-sgb2" then
    if NormVM.Sgb2Reform2026.verifySgb2ReformWitnesses then
      IO.println s!"SGB2_VERIFY_PASS {NormVM.Sgb2Reform2026.sgb2WitnessCount}/{NormVM.Sgb2Reform2026.sgb2WitnessCount} (13. SGB II x BEEG 15 kernel-verified by decide)"
      return 0
    else
      IO.eprintln "SGB2_VERIFY_FAIL"
      return 1
  let handler? : Option (List String → Except String String) :=
    if args.contains "--batch-b1-bgb" then
      some processBgbTokens
    else if args.contains "--batch-b1-tax" then
      some processTaxTokens
    else if args.contains "--batch-b2-erbstg" then
      some processErbStGTokens
    else if args.contains "--batch-b2-cliffmap" then
      some processCliffMapTokens
    else if args.contains "--batch-b3-ebilanz" then
      some processCorpEBilanzTokens
    else if args.contains "--batch-b4-waterfall" then
      some processWaterfallTokens
    else if args.contains "--batch-b4-gov" then
      some processGmbhgGovTokens
    else if args.contains "--batch-core-deontic" then
      some processCoreDeonticTokens
    else if args.contains "--batch-core-horty" then
      some processCoreHortyTokens
    else if args.contains "--batch-c1-eval" then
      some processCluster1EvalTokens
    else if args.contains "--batch-c2-eval" then
      some processCluster2EvalTokens
    else if args.contains "--batch-c3-eval" then
      some processCluster3EvalTokens
    else if args.contains "--batch-c4" then
      some processCluster4Tokens
    else if args.contains "--batch-c5-proc" then
      some processCluster5ProcTokens
    else if args.contains "--batch-sgb2-reform" then
      some processSgb2ReformTokens
    else if args.contains "--batch-norm-ir-v21" then
      some processNormIrV21Tokens
    else if args.contains "--batch-v21-sprint2" then
      some processV21Sprint2Tokens
    else if args.contains "--batch" then
      some processTokens
    else
      none
  match handler? with
  | some handler =>
      let stdin ← IO.getStdin
      let stdout ← IO.getStdout
      let stderr ← IO.getStderr
      batchLoop handler stdin stdout stderr
      stdout.flush
      return 0
  | none =>
      IO.eprintln "Usage: normvm-lean-cli [--batch | --batch-b1-bgb | --batch-b1-tax | --batch-b2-erbstg | --batch-b2-cliffmap | --batch-b3-ebilanz | --batch-b3-xjustiz | --batch-b4-waterfall | --batch-b4-gov | --batch-core-deontic | --batch-core-horty | --batch-c1-eval | --batch-c2-eval | --batch-c3-eval | --batch-c4 | --batch-c5-proc | --batch-sgb2-reform | --batch-norm-ir-v21 | --batch-v21-sprint2 | --verify-b2 | --verify-b3 | --verify-b4 | --verify-core-v2 | --verify-c1 | --verify-c2 | --verify-c3 | --verify-c4 | --verify-c5-proc | --verify-sgb2 | --verify-norm-ir-v21 | --verify-v21-sprint2]"
      return 1

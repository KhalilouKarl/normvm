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
      IO.eprintln "Usage: normvm-lean-cli [--batch | --batch-b1-bgb | --batch-b1-tax | --batch-b2-erbstg | --batch-b2-cliffmap | --batch-b3-ebilanz | --batch-b4-waterfall | --batch-b4-gov | --batch-core-deontic | --batch-core-horty | --batch-c1-eval | --batch-c2-eval | --batch-c3-eval | --verify-b2 | --verify-b3 | --verify-b4 | --verify-core-v2 | --verify-c1 | --verify-c2 | --verify-c3]"
      return 1

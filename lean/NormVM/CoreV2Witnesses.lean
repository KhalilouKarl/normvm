-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore
import NormVM.HortyPrecedent

namespace NormVM.CoreV2Witnesses

open NormVM.DeonticCore
open NormVM.HortyPrecedent

-- CV2-01: Explicit defeat (r1 in r2.defeats) blocks r1 and clears obligation
def cv2_01Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 10, priorityRank := 50,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .fact, targetAction := 99, priorityRank := 1,
      defeats := [1], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 10, omitAction := 11, contestedDimK := 0 }
  out.ruleOutcomes == [.defeated, .undefeated] &&
  !out.doStatus.strictObligated &&
  !out.doStatus.possibleObligated &&
  out.totalCornersCount == 1 &&
  out.safeCornersDoCount == 1 &&
  out.universallySafeDo

theorem cv2_01 : cv2_01Check = true := by decide

-- CV2-02: Priority override with opposing modality (Permitted rank 20 defeats Forbidden rank 10)
def cv2_02Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .forbidden, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := 1, priorityRank := 20,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 1, omitAction := 2, contestedDimK := 0 }
  out.ruleOutcomes == [.defeated, .undefeated] &&
  !out.doStatus.strictForbidden &&
  out.doStatus.strictPermitted &&
  !out.doStatus.normativeDeadlockStrict

theorem cv2_02 : cv2_02Check = true := by decide

-- CV2-03: Equal priority opposing rules and non-opposing higher-rank rule do not defeat
def cv2_03Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 5, priorityRank := 20,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .forbidden, targetAction := 5, priorityRank := 20,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r3 : NormRule :=
    { ruleId := 3, modality := .power, targetAction := 5, priorityRank := 100,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2, r3], doAction := 5, omitAction := 6, contestedDimK := 0 }
  out.ruleOutcomes == [.undefeated, .undefeated, .undefeated] &&
  out.doStatus.strictObligated &&
  out.doStatus.strictForbidden &&
  out.doStatus.normativeDeadlockStrict

theorem cv2_03 : cv2_03Check = true := by decide

-- CV2-04: Contested defeater causes contestedSurvival rather than full defeat
def cv2_04Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 3, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .forbidden, targetAction := 3, priorityRank := 30,
      defeats := [], isContestedBridge := true, premise := .knownTrue, premiseEnvId := 0 }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 3, omitAction := 4, contestedDimK := 0 }
  out.ruleOutcomes == [.contestedSurvival, .contestedSurvival] &&
  !out.doStatus.strictObligated &&
  out.doStatus.possibleObligated &&
  !out.doStatus.strictForbidden &&
  out.doStatus.possibleForbidden &&
  !out.doStatus.normativeDeadlockStrict &&
  out.doStatus.normativeDeadlockPossible

theorem cv2_04 : cv2_04Check = true := by decide

-- CV2-05: MissingFact premise yields contestedSurvival unless defeated by strict rule
def cv2_05Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 7, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .missingFact 0 }
  let r2 : NormRule :=
    { ruleId := 2, modality := .obligated, targetAction := 7, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .missingFact 1 }
  let r3 : NormRule :=
    { ruleId := 3, modality := .fact, targetAction := 7, priorityRank := 5,
      defeats := [2], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2, r3], doAction := 7, omitAction := 8, contestedDimK := 0 }
  out.ruleOutcomes == [.contestedSurvival, .defeated, .undefeated] &&
  !out.doStatus.strictObligated &&
  out.doStatus.possibleObligated

theorem cv2_05 : cv2_05Check = true := by decide

-- CV2-06: Strict normative deadlock (Obligated and Forbidden both undefeated on doAction)
def cv2_06Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .forbidden, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 1, omitAction := 2, contestedDimK := 0 }
  out.doStatus.normativeDeadlockStrict &&
  out.doStatus.normativeDeadlockPossible &&
  out.totalCornersCount == 1 &&
  out.safeCornersDoCount == 0 &&
  !out.universallySafeDo

theorem cv2_06 : cv2_06Check = true := by decide

-- CV2-07: Possible deadlock across k=1 contested corners (1 safe corner, 1 deadlock corner)
def cv2_07Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .forbidden, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .contested 0 }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 1, omitAction := 2, contestedDimK := 1 }
  !out.doStatus.normativeDeadlockStrict &&
  out.doStatus.normativeDeadlockPossible &&
  out.totalCornersCount == 2 &&
  out.safeCornersDoCount == 1 &&
  !out.universallySafeDo

theorem cv2_07 : cv2_07Check = true := by decide

-- CV2-08: Strict double-bind trap (strict liability on both doAction and omitAction)
def cv2_08Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .liability, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .liability, targetAction := 2, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 1, omitAction := 2, contestedDimK := 0 }
  out.doStatus.strictLiability &&
  out.omitStatus.strictLiability &&
  out.doubleBindStrict &&
  out.doubleBindPossible &&
  out.safeCornersDoCount == 0 &&
  !out.universallySafeDo

theorem cv2_08 : cv2_08Check = true := by decide

-- CV2-09: Possible double-bind trap without strict double-bind
def cv2_09Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .liability, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let r2 : NormRule :=
    { ruleId := 2, modality := .liability, targetAction := 2, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .contested 0 }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 1, omitAction := 2, contestedDimK := 1 }
  out.doStatus.strictLiability &&
  !out.omitStatus.strictLiability &&
  out.omitStatus.possibleLiability &&
  !out.doubleBindStrict &&
  out.doubleBindPossible

theorem cv2_09 : cv2_09Check = true := by decide

-- CV2-10: 2^k corner invariance (universallySafeDo = true across all 4 corners for k=2)
def cv2_10Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .liability, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .contested 0 }
  let r2 : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := 1, priorityRank := 20,
      defeats := [1], isContestedBridge := false, premise := .contested 0 }
  let r3 : NormRule :=
    { ruleId := 3, modality := .forbidden, targetAction := 1, priorityRank := 5,
      defeats := [], isContestedBridge := true, premise := .knownTrue, premiseEnvId := 1 }
  let r4 : NormRule :=
    { ruleId := 4, modality := .permitted, targetAction := 1, priorityRank := 50,
      defeats := [], isContestedBridge := false, premise := .knownTrue }
  let out := evalDeonticQuery
    { rules := [r1, r2, r3, r4], doAction := 1, omitAction := 2, contestedDimK := 2 }
  out.totalCornersCount == 4 &&
  out.safeCornersDoCount == 4 &&
  out.universallySafeDo

theorem cv2_10 : cv2_10Check = true := by decide

-- CV2-11: k=3 corner specialization with contested bridge and envId >= k remaining contested
def cv2_11Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .liability, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := true, premise := .knownTrue, premiseEnvId := 2 }
  let r2 : NormRule :=
    { ruleId := 2, modality := .obligated, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .contested 5 }
  let r3 : NormRule :=
    { ruleId := 3, modality := .fact, targetAction := 1, priorityRank := 20,
      defeats := [1], isContestedBridge := false, premise := .missingFact 0 }
  let out := evalDeonticQuery
    { rules := [r1, r2, r3], doAction := 1, omitAction := 2, contestedDimK := 3 }
  -- Corner is safe iff bit2=0 (4 corners) OR (bit2=1 && bit0=1) (2 corners) => 6 of 8 corners safe
  out.ruleOutcomes == [.contestedSurvival, .contestedSurvival, .contestedSurvival] &&
  out.totalCornersCount == 8 &&
  out.safeCornersDoCount == 6 &&
  !out.universallySafeDo

theorem cv2_11 : cv2_11Check = true := by decide

-- CV2-12: Horty AFortioriSafe selects smallest supporting caseId with cost 0
def cv2_12Check : Bool :=
  let cases : List PrecedentCase :=
    [ { caseId := 42, proMask := 0b0011, conMask := 0b1100, verdict := .safe },
      { caseId := 17, proMask := 0b0001, conMask := 0b1110, verdict := .safe },
      { caseId := 99, proMask := 0b1111, conMask := 0b0001, verdict := .liable } ]
  let out := evalHortyQuery cases 0b0111 0b0100
  out.classification == .aFortioriSafe &&
  out.supportingSafeCount == 2 &&
  out.supportingLiableCount == 0 &&
  out.deltaReachable &&
  out.deltaBestCaseId == 17 &&
  out.deltaAddProMask == 0 &&
  out.deltaRemConMask == 0 &&
  out.deltaCost == 0

theorem cv2_12 : cv2_12Check = true := by decide

-- CV2-13: Horty AFortioriLiable with reachable minimal delta to safe
def cv2_13Check : Bool :=
  let cases : List PrecedentCase :=
    [ { caseId := 10, proMask := 0b0110, conMask := 0b0001, verdict := .safe },
      { caseId := 20, proMask := 0b0011, conMask := 0b0100, verdict := .liable } ]
  let out := evalHortyQuery cases 0b0010 0b0101
  out.classification == .aFortioriLiable &&
  out.supportingSafeCount == 0 &&
  out.supportingLiableCount == 1 &&
  out.deltaReachable &&
  out.deltaBestCaseId == 10 &&
  out.deltaAddProMask == 0b0100 &&
  out.deltaRemConMask == 0b0100 &&
  out.deltaCost == 2

theorem cv2_13 : cv2_13Check = true := by decide

-- CV2-14: Horty PrecedentConflict when both Safe and Liable cases support the query, skipping conflict trap
def cv2_14Check : Bool :=
  let cases : List PrecedentCase :=
    [ { caseId := 1, proMask := 0b0011, conMask := 0b1110, verdict := .safe },
      { caseId := 2, proMask := 0b0111, conMask := 0b0010, verdict := .liable },
      { caseId := 3, proMask := 0b1011, conMask := 0b0101, verdict := .safe } ]
  let out := evalHortyQuery cases 0b0011 0b0110
  -- Case 1 supports safe (0011 <= 0011, 0110 <= 1110); Case 2 supports liable (0011 <= 0111, 0010 <= 0110)
  -- Transition to Case 1 keeps (0011, 0110) which still triggers Case 2 (cost 0) -> skipped!
  -- Transition to Case 3 adds bit 3 (0b1000) and removes bit 1 (0b0010) -> newPro=0b1011, newCon=0b0100 -> Case 2 no longer liable!
  out.classification == .precedentConflict &&
  out.supportingSafeCount == 1 &&
  out.supportingLiableCount == 1 &&
  out.deltaReachable &&
  out.deltaBestCaseId == 3 &&
  out.deltaAddProMask == 0b1000 &&
  out.deltaRemConMask == 0b0010 &&
  out.deltaCost == 2

theorem cv2_14 : cv2_14Check = true := by decide

-- CV2-15: Horty ContestedPenumbra selects minimum (cost, caseId) Safe transition
def cv2_15Check : Bool :=
  let cases : List PrecedentCase :=
    [ { caseId := 1, proMask := 0b0111, conMask := 0b0010, verdict := .safe },
      { caseId := 2, proMask := 0b1111, conMask := 0b0001, verdict := .liable },
      { caseId := 8, proMask := 0b1001, conMask := 0b0010, verdict := .safe },
      { caseId := 4, proMask := 0b0011, conMask := 0b0000, verdict := .safe } ]
  let out := evalHortyQuery cases 0b0001 0b0010
  -- None support query directly (Liable case 2 needs con bit 0, Safe cases need extra pro bits) -> ContestedPenumbra
  -- Case 1: addPro=0b0110 (cost 2); Case 8: addPro=0b1000 (cost 1); Case 4: addPro=0b0010, remCon=0b0010 (cost 2)
  -- Minimum (cost, caseId) is Case 8 (cost 1)
  out.classification == .contestedPenumbra &&
  out.supportingSafeCount == 0 &&
  out.supportingLiableCount == 0 &&
  out.deltaReachable &&
  out.deltaBestCaseId == 8 &&
  out.deltaAddProMask == 0b1000 &&
  out.deltaRemConMask == 0b0000 &&
  out.deltaCost == 1

theorem cv2_15 : cv2_15Check = true := by decide

-- CV2-16: Horty unreachable delta when every Safe transition remains dominated by a Liable case
def cv2_16Check : Bool :=
  let cases : List PrecedentCase :=
    [ { caseId := 1, proMask := 0b0001, conMask := 0b0000, verdict := .safe },
      { caseId := 2, proMask := 0b1111, conMask := 0b0000, verdict := .liable } ]
  let out := evalHortyQuery cases 0b0000 0b0001
  -- Transitioning to Case 1 yields (0b0001, 0b0000), which is still dominated by Liable case 2
  out.classification == .aFortioriLiable &&
  out.supportingSafeCount == 0 &&
  out.supportingLiableCount == 1 &&
  !out.deltaReachable &&
  out.deltaBestCaseId == 0 &&
  out.deltaAddProMask == 0 &&
  out.deltaRemConMask == 0 &&
  out.deltaCost == 0

theorem cv2_16 : cv2_16Check = true := by decide

-- CV2-17: NonLiquetZPO claimant missing fact (burden=Claimant == beneficiary=Claimant) -> notTriggered
def cv2_17Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .liability, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false,
      premise := .missingFact 0 .claimant, beneficiary := .claimant }
  let out := evalDeonticQuery
    { rules := [r1], doAction := 1, omitAction := 2, contestedDimK := 0,
      epistemicMode := .nonLiquetZPO }
  out.ruleOutcomes == [.notTriggered] &&
  !out.doStatus.strictLiability &&
  !out.doStatus.possibleLiability &&
  out.totalCornersCount == 1 &&
  out.safeCornersDoCount == 1 &&
  out.universallySafeDo

theorem cv2_17 : cv2_17Check = true := by decide

-- CV2-18: NonLiquetZPO unproven respondent exception leaves strict claimant obligation undefeated
def cv2_18Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false,
      premise := .knownTrue, beneficiary := .claimant }
  let r2 : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := 1, priorityRank := 20,
      defeats := [1], isContestedBridge := false,
      premise := .missingFact 0 .respondent, beneficiary := .respondent }
  let out := evalDeonticQuery
    { rules := [r1, r2], doAction := 1, omitAction := 2, contestedDimK := 0,
      epistemicMode := .nonLiquetZPO }
  out.ruleOutcomes == [.undefeated, .notTriggered] &&
  out.doStatus.strictObligated &&
  out.doStatus.possibleObligated &&
  !out.doStatus.strictPermitted &&
  !out.doStatus.possiblePermitted

theorem cv2_18 : cv2_18Check = true := by decide

-- CV2-19: NonLiquetZPO CourtExOfficio burden (burden=CourtExOfficio != beneficiary=Claimant) stays contestedSurvival
def cv2_19Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 4, priorityRank := 10,
      defeats := [], isContestedBridge := false,
      premise := .missingFact 0 .courtExOfficio, beneficiary := .claimant }
  let out := evalDeonticQuery
    { rules := [r1], doAction := 4, omitAction := 5, contestedDimK := 0,
      epistemicMode := .nonLiquetZPO }
  out.ruleOutcomes == [.contestedSurvival] &&
  !out.doStatus.strictObligated &&
  out.doStatus.possibleObligated

theorem cv2_19 : cv2_19Check = true := by decide

-- CV2-20: Same ruleset under Advisory (possibleObligated=true) vs NonLiquetZPO (possibleObligated=false)
def cv2_20Check : Bool :=
  let r1 : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 7, priorityRank := 10,
      defeats := [], isContestedBridge := false,
      premise := .missingFact 0 .claimant, beneficiary := .claimant }
  let outAdv := evalDeonticQuery
    { rules := [r1], doAction := 7, omitAction := 8, contestedDimK := 0,
      epistemicMode := .advisory }
  let outZpo := evalDeonticQuery
    { rules := [r1], doAction := 7, omitAction := 8, contestedDimK := 0,
      epistemicMode := .nonLiquetZPO }
  outAdv.ruleOutcomes == [.contestedSurvival] &&
  outAdv.doStatus.possibleObligated &&
  !outAdv.doStatus.strictObligated &&
  outZpo.ruleOutcomes == [.notTriggered] &&
  !outZpo.doStatus.possibleObligated &&
  !outZpo.doStatus.strictObligated

theorem cv2_20 : cv2_20Check = true := by decide

-- CV2-21: Bitemporal expiry (asOfYmd = 20201231 vs 20210101 gate disables post-reform rule and flips pre-reform rule)
def cv2_21Check : Bool :=
  let rPre : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 20201231 }
  let rPost : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := 1, priorityRank := 20,
      defeats := [1], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerALiteral, validFromYmd := 20210101, validToYmd := 99991231 }
  let outPre := evalDeonticQuery
    { rules := [rPre, rPost], doAction := 1, omitAction := 2, contestedDimK := 0,
      asOfYmd := 20201231 }
  let outPost := evalDeonticQuery
    { rules := [rPre, rPost], doAction := 1, omitAction := 2, contestedDimK := 0,
      asOfYmd := 20210101 }
  outPre.ruleOutcomes == [.undefeated, .notTriggered] &&
  outPre.doStatus.strictObligated &&
  !outPre.doStatus.strictPermitted &&
  outPost.ruleOutcomes == [.notTriggered, .undefeated] &&
  !outPost.doStatus.strictObligated &&
  outPost.doStatus.strictPermitted

theorem cv2_21 : cv2_21Check = true := by decide

-- CV2-22: Layer-A isolation disables Layer-B bridge rule even across 2^k corners
def cv2_22Check : Bool :=
  let rA : NormRule :=
    { ruleId := 1, modality := .obligated, targetAction := 1, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerALiteral }
  let rB : NormRule :=
    { ruleId := 2, modality := .liability, targetAction := 1, priorityRank := 50,
      defeats := [], isContestedBridge := true, premise := .knownTrue, premiseEnvId := 0,
      ruleLayer := .layerBRichterrecht }
  let outIsolated := evalDeonticQuery
    { rules := [rA, rB], doAction := 1, omitAction := 2, contestedDimK := 1,
      enableLayerB := false, enableLayerC := true }
  let outWithB := evalDeonticQuery
    { rules := [rA, rB], doAction := 1, omitAction := 2, contestedDimK := 1,
      enableLayerB := true, enableLayerC := true }
  outIsolated.ruleOutcomes == [.undefeated, .notTriggered] &&
  outIsolated.doStatus.strictObligated &&
  !outIsolated.doStatus.possibleLiability &&
  outIsolated.totalCornersCount == 2 &&
  outIsolated.safeCornersDoCount == 2 &&
  outIsolated.universallySafeDo &&
  outWithB.ruleOutcomes == [.undefeated, .contestedSurvival] &&
  outWithB.doStatus.possibleLiability &&
  outWithB.safeCornersDoCount == 1 &&
  !outWithB.universallySafeDo

theorem cv2_22 : cv2_22Check = true := by decide

-- CV2-23: Strict mandatory Layer-A rule (rank 100, forbidden) strictly defeats Layer-C contractual permission (rank 10)
def cv2_23Check : Bool :=
  let rMandatory : NormRule :=
    { ruleId := 1, modality := .forbidden, targetAction := 3, priorityRank := 100,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerALiteral }
  let rContract : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := 3, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerCContract }
  let out := evalDeonticQuery
    { rules := [rMandatory, rContract], doAction := 3, omitAction := 4, contestedDimK := 0,
      enableLayerB := true, enableLayerC := true }
  out.ruleOutcomes == [.undefeated, .defeated] &&
  out.doStatus.strictForbidden &&
  !out.doStatus.strictPermitted &&
  !out.doStatus.possiblePermitted

theorem cv2_23 : cv2_23Check = true := by decide

-- CV2-24: Layer-C contractual override (rank 50, permitted) overrides lower-priority dispositive Layer-A rule (rank 10, forbidden)
def cv2_24Check : Bool :=
  let rDispositive : NormRule :=
    { ruleId := 1, modality := .forbidden, targetAction := 5, priorityRank := 10,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerALiteral }
  let rContract : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := 5, priorityRank := 50,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      ruleLayer := .layerCContract }
  let outEnabled := evalDeonticQuery
    { rules := [rDispositive, rContract], doAction := 5, omitAction := 6, contestedDimK := 0,
      enableLayerB := true, enableLayerC := true }
  let outDisabled := evalDeonticQuery
    { rules := [rDispositive, rContract], doAction := 5, omitAction := 6, contestedDimK := 0,
      enableLayerB := true, enableLayerC := false }
  outEnabled.ruleOutcomes == [.defeated, .undefeated] &&
  !outEnabled.doStatus.strictForbidden &&
  outEnabled.doStatus.strictPermitted &&
  outDisabled.ruleOutcomes == [.undefeated, .notTriggered] &&
  outDisabled.doStatus.strictForbidden &&
  !outDisabled.doStatus.strictPermitted

theorem cv2_24 : cv2_24Check = true := by decide

def cv2FixtureCount : Nat := 24

def verifyCoreV2Witnesses : Bool :=
  cv2_01Check && cv2_02Check && cv2_03Check && cv2_04Check &&
  cv2_05Check && cv2_06Check && cv2_07Check && cv2_08Check &&
  cv2_09Check && cv2_10Check && cv2_11Check && cv2_12Check &&
  cv2_13Check && cv2_14Check && cv2_15Check && cv2_16Check &&
  cv2_17Check && cv2_18Check && cv2_19Check && cv2_20Check &&
  cv2_21Check && cv2_22Check && cv2_23Check && cv2_24Check

end NormVM.CoreV2Witnesses

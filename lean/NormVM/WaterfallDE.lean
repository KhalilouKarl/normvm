-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.WaterfallDE

def nonnegDiv (val d : Int) : Int :=
  if val ≤ 0 || d ≤ 0 then 0 else val / d

def clampInt (x lo hi : Int) : Int :=
  max lo (min hi x)

structure WaterfallSeriesInput where
  shares : Int
  investedCents : Int
  prefMultipleBps : Int
  seniorityRank : Int
  prefKind : Int
  capMultipleBps : Int
  antiDilutionKind : Int
  issuePriceCents : Int
  deriving DecidableEq, BEq

structure WaterfallInput where
  exitProceedsCents : Int
  commonShares : Int
  vsopUnits : Int
  vsopStrikeCentsPerUnit : Int
  vsopHurdleExitCents : Int
  vsopCliffHurdle : Bool
  vsopCliffBps : Int
  downRoundActive : Bool
  downRoundPriceCents : Int
  downRoundNewMoneyCents : Int
  s0 : WaterfallSeriesInput
  s1 : WaterfallSeriesInput
  s2 : WaterfallSeriesInput
  s3 : WaterfallSeriesInput
  deriving DecidableEq, BEq

structure WaterfallOutput where
  selectedMask : Int
  nashCount : Int
  noPureNash : Bool
  commonPayoutCents : Int
  vsopPayoutCents : Int
  s0PayoutCents : Int
  s1PayoutCents : Int
  s2PayoutCents : Int
  s3PayoutCents : Int
  s0AdjShares : Int
  s1AdjShares : Int
  s2AdjShares : Int
  s3AdjShares : Int
  nashFounderMinCents : Int
  nashFounderMaxCents : Int
  totalDistributedCents : Int
  deriving DecidableEq, BEq

structure MaskPayout where
  common : Int
  vsop : Int
  s0 : Int
  s1 : Int
  s2 : Int
  s3 : Int
  deriving DecidableEq, BEq

structure GmbhgGovernanceInput where
  resolutionKind : Int
  eligibleSharesTotal : Int
  votesYes : Int
  votesNo : Int
  votesAbstain : Int
  conflictedYes47_4 : Int
  conflictedNo47_4 : Int
  conflictedAbstain47_4 : Int
  charterSupermajorityBps : Int
  affectedMinorityNo53_4 : Int
  shaVetoTriggered : Bool
  notarized53_3 : Bool
  treuepflichtAbuseKleene : Int
  deriving DecidableEq, BEq

structure GmbhgGovernanceOutput where
  eligibleVotesYes : Int
  eligibleVotesNo : Int
  eligibleVotesCast : Int
  excludedConflictedVotes47_4 : Int
  yesShareBps : Int
  requiredBps : Int
  statutoryMajorityMet : Bool
  unanimity53_4Met : Bool
  notarialFormOk : Bool
  resolutionPassesLow : Bool
  resolutionPassesHigh : Bool
  penumbraActive : Bool
  deriving DecidableEq, BEq

instance : Repr WaterfallSeriesInput where
  reprPrec s _ :=
    Std.Format.text s!"WaterfallSeriesInput(shares={s.shares}, inv={s.investedCents}, kind={s.prefKind})"

instance : Repr WaterfallInput where
  reprPrec i _ :=
    Std.Format.text s!"WaterfallInput(exit={i.exitProceedsCents}, common={i.commonShares})"

instance : Repr WaterfallOutput where
  reprPrec o _ :=
    Std.Format.text s!"WaterfallOutput(mask={o.selectedMask}, nash={o.nashCount}, common={o.commonPayoutCents})"

instance : Repr GmbhgGovernanceInput where
  reprPrec i _ :=
    Std.Format.text s!"GmbhgGovernanceInput(kind={i.resolutionKind}, yes={i.votesYes}, no={i.votesNo})"

instance : Repr GmbhgGovernanceOutput where
  reprPrec o _ :=
    Std.Format.text s!"GmbhgGovernanceOutput(cast={o.eligibleVotesCast}, low={o.resolutionPassesLow}, high={o.resolutionPassesHigh})"

-- =============================================================================
-- Anti-Dilution (Step A)
-- =============================================================================

def computeAdjShares (inp : WaterfallInput) (s : WaterfallSeriesInput) : Int :=
  if inp.downRoundActive && inp.downRoundPriceCents > 0 && s.shares > 0 &&
     s.issuePriceCents > inp.downRoundPriceCents then
    if s.antiDilutionKind == 3 then
      max s.shares (nonnegDiv s.investedCents inp.downRoundPriceCents)
    else if s.antiDilutionKind == 1 then
      let a := max 0 inp.commonShares +
        max 0 inp.s0.shares + max 0 inp.s1.shares + max 0 inp.s2.shares + max 0 inp.s3.shares +
        max 0 inp.vsopUnits
      let b := nonnegDiv inp.downRoundNewMoneyCents s.issuePriceCents
      let c := nonnegDiv inp.downRoundNewMoneyCents inp.downRoundPriceCents
      let rawPrice := nonnegDiv (s.issuePriceCents * (a + b)) (max 1 (a + c))
      let adjPrice := clampInt rawPrice inp.downRoundPriceCents s.issuePriceCents
      max s.shares (nonnegDiv s.investedCents (max 1 adjPrice))
    else if s.antiDilutionKind == 2 then
      let a := max 0 inp.s0.shares + max 0 inp.s1.shares + max 0 inp.s2.shares + max 0 inp.s3.shares
      if a > 0 then
        let b := nonnegDiv inp.downRoundNewMoneyCents s.issuePriceCents
        let c := nonnegDiv inp.downRoundNewMoneyCents inp.downRoundPriceCents
        let rawPrice := nonnegDiv (s.issuePriceCents * (a + b)) (max 1 (a + c))
        let adjPrice := clampInt rawPrice inp.downRoundPriceCents s.issuePriceCents
        max s.shares (nonnegDiv s.investedCents (max 1 adjPrice))
      else
        max 0 s.shares
    else
      max 0 s.shares
  else
    max 0 s.shares

-- =============================================================================
-- Bit Helpers for 2^4 Conversion Masks
-- =============================================================================

def maskBit (m i : Nat) : Bool :=
  ((m >>> i) &&& 1) == 1

-- =============================================================================
-- Step B: Seniority Ranks 0..=3
-- =============================================================================

structure RankState where
  rem : Int
  p0 : Int
  p1 : Int
  p2 : Int
  p3 : Int
  deriving DecidableEq

def rankClaim (s : WaterfallSeriesInput) (adj : Int) (converted : Bool) (r : Int) : Int :=
  if adj > 0 && !converted && s.seniorityRank == r then
    nonnegDiv (s.investedCents * s.prefMultipleBps) 10000
  else
    0

def evalRankStep (inp : WaterfallInput) (adj0 adj1 adj2 adj3 : Int) (mask : Nat)
    (r : Int) (st : RankState) : RankState :=
  let c0 := rankClaim inp.s0 adj0 (maskBit mask 0) r
  let c1 := rankClaim inp.s1 adj1 (maskBit mask 1) r
  let c2 := rankClaim inp.s2 adj2 (maskBit mask 2) r
  let c3 := rankClaim inp.s3 adj3 (maskBit mask 3) r
  let sumClaim := c0 + c1 + c2 + c3
  if sumClaim ≤ 0 then
    st
  else if st.rem ≥ sumClaim then
    { rem := st.rem - sumClaim
      p0 := st.p0 + c0
      p1 := st.p1 + c1
      p2 := st.p2 + c2
      p3 := st.p3 + c3 }
  else
    let q0 := nonnegDiv (st.rem * c0) sumClaim
    let q1 := nonnegDiv (st.rem * c1) sumClaim
    let q2 := nonnegDiv (st.rem * c2) sumClaim
    let q3 := nonnegDiv (st.rem * c3) sumClaim
    let dust := st.rem - (q0 + q1 + q2 + q3)
    let d0 := if c0 > 0 then dust else 0
    let d1 := if c0 ≤ 0 && c1 > 0 then dust else 0
    let d2 := if c0 ≤ 0 && c1 ≤ 0 && c2 > 0 then dust else 0
    let d3 := if c0 ≤ 0 && c1 ≤ 0 && c2 ≤ 0 && c3 > 0 then dust else 0
    { rem := 0
      p0 := st.p0 + q0 + d0
      p1 := st.p1 + q1 + d1
      p2 := st.p2 + q2 + d2
      p3 := st.p3 + q3 + d3 }

-- =============================================================================
-- Step C1: VSOP (Discrete Cliff Hurdle vs Continuous Strike / GESSI)
-- =============================================================================

def evalVsop (inp : WaterfallInput) (exitPos remB : Int)
    (adj0 adj1 adj2 adj3 : Int) (act0 act1 act2 act3 : Bool) : Int :=
  if inp.vsopCliffHurdle then
    if inp.exitProceedsCents ≥ inp.vsopHurdleExitCents then
      min remB (nonnegDiv (exitPos * clampInt inp.vsopCliffBps 0 10000) 10000)
    else
      0
  else
    let e := max 1 inp.commonShares +
      (if act0 then adj0 else 0) +
      (if act1 then adj1 else 0) +
      (if act2 then adj2 else 0) +
      (if act3 then adj3 else 0)
    let v := max 0 inp.vsopUnits
    let k := max 0 inp.vsopStrikeCentsPerUnit
    if v == 0 then 0
    else min remB (nonnegDiv (v * max 0 (remB - e * k)) (e + v))

-- =============================================================================
-- Step C2: Water-Filling (4 saturation passes + final pro-rata)
-- =============================================================================

structure WFState where
  rem : Int
  c0 : Int
  c1 : Int
  c2 : Int
  c3 : Int
  sat0 : Bool
  sat1 : Bool
  sat2 : Bool
  sat3 : Bool
  deriving DecidableEq

def wfPass (commonShares adj0 adj1 adj2 adj3 : Int)
    (act0 act1 act2 act3 cap0 cap1 cap2 cap3 : Bool)
    (head0 head1 head2 head3 : Int) (st : WFState) : WFState :=
  let w := max 1 commonShares +
    (if act0 && !st.sat0 then adj0 else 0) +
    (if act1 && !st.sat1 then adj1 else 0) +
    (if act2 && !st.sat2 then adj2 else 0) +
    (if act3 && !st.sat3 then adj3 else 0)
  let cand0 := act0 && !st.sat0 && cap0 && (nonnegDiv (st.rem * adj0) w ≥ head0)
  let cand1 := act1 && !st.sat1 && cap1 && (nonnegDiv (st.rem * adj1) w ≥ head1)
  let cand2 := act2 && !st.sat2 && cap2 && (nonnegDiv (st.rem * adj2) w ≥ head2)
  let cand3 := act3 && !st.sat3 && cap3 && (nonnegDiv (st.rem * adj3) w ≥ head3)
  let anyCand := cand0 || cand1 || cand2 || cand3
  let hSum :=
    (if cand0 then head0 else 0) +
    (if cand1 then head1 else 0) +
    (if cand2 then head2 else 0) +
    (if cand3 then head3 else 0)
  if anyCand && hSum ≤ st.rem then
    { rem := st.rem - hSum
      c0 := st.c0 + (if cand0 then head0 else 0)
      c1 := st.c1 + (if cand1 then head1 else 0)
      c2 := st.c2 + (if cand2 then head2 else 0)
      c3 := st.c3 + (if cand3 then head3 else 0)
      sat0 := st.sat0 || cand0
      sat1 := st.sat1 || cand1
      sat2 := st.sat2 || cand2
      sat3 := st.sat3 || cand3 }
  else
    st

structure WFResult where
  common : Int
  c2_0 : Int
  c2_1 : Int
  c2_2 : Int
  c2_3 : Int
  deriving DecidableEq

def evalC2Final (commonShares adj0 adj1 adj2 adj3 : Int)
    (act0 act1 act2 act3 cap0 cap1 cap2 cap3 : Bool)
    (head0 head1 head2 head3 : Int) (wf4 : WFState) : WFResult :=
  let a0 := if act0 && !wf4.sat0 then adj0 else 0
  let a1 := if act1 && !wf4.sat1 then adj1 else 0
  let a2 := if act2 && !wf4.sat2 then adj2 else 0
  let a3 := if act3 && !wf4.sat3 then adj3 else 0
  let wFinal := max 1 commonShares + a0 + a1 + a2 + a3
  let raw0 := nonnegDiv (wf4.rem * a0) wFinal
  let raw1 := nonnegDiv (wf4.rem * a1) wFinal
  let raw2 := nonnegDiv (wf4.rem * a2) wFinal
  let raw3 := nonnegDiv (wf4.rem * a3) wFinal
  let add0 := if cap0 then min raw0 head0 else raw0
  let add1 := if cap1 then min raw1 head1 else raw1
  let add2 := if cap2 then min raw2 head2 else raw2
  let add3 := if cap3 then min raw3 head3 else raw3
  { common := wf4.rem - (add0 + add1 + add2 + add3)
    c2_0 := wf4.c0 + add0
    c2_1 := wf4.c1 + add1
    c2_2 := wf4.c2 + add2
    c2_3 := wf4.c3 + add3 }

-- =============================================================================
-- Single-Mask Waterfall Evaluation
-- =============================================================================

def evalWaterfallMask (inp : WaterfallInput) (adj0 adj1 adj2 adj3 : Int) (mask : Nat) : MaskPayout :=
  let exitPos := max 0 inp.exitProceedsCents
  -- Step B: seniority ranks 0..=3
  let r0 : RankState := { rem := exitPos, p0 := 0, p1 := 0, p2 := 0, p3 := 0 }
  let r1 := evalRankStep inp adj0 adj1 adj2 adj3 mask 0 r0
  let r2 := evalRankStep inp adj0 adj1 adj2 adj3 mask 1 r1
  let r3 := evalRankStep inp adj0 adj1 adj2 adj3 mask 2 r2
  let r4 := evalRankStep inp adj0 adj1 adj2 adj3 mask 3 r3
  -- Active & capped predicates
  let b0 := maskBit mask 0
  let b1 := maskBit mask 1
  let b2 := maskBit mask 2
  let b3 := maskBit mask 3
  let act0 := (adj0 > 0) && (b0 || inp.s0.prefKind == 1 || inp.s0.prefKind == 2)
  let act1 := (adj1 > 0) && (b1 || inp.s1.prefKind == 1 || inp.s1.prefKind == 2)
  let act2 := (adj2 > 0) && (b2 || inp.s2.prefKind == 1 || inp.s2.prefKind == 2)
  let act3 := (adj3 > 0) && (b3 || inp.s3.prefKind == 1 || inp.s3.prefKind == 2)
  -- Step C1: VSOP
  let vsopPay := evalVsop inp exitPos r4.rem adj0 adj1 adj2 adj3 act0 act1 act2 act3
  let remC1 := r4.rem - vsopPay
  -- Step C2: Water-filling
  let cap0 := (!b0) && (inp.s0.prefKind == 2)
  let cap1 := (!b1) && (inp.s1.prefKind == 2)
  let cap2 := (!b2) && (inp.s2.prefKind == 2)
  let cap3 := (!b3) && (inp.s3.prefKind == 2)
  let head0 := if cap0 then max 0 (nonnegDiv (inp.s0.investedCents * inp.s0.capMultipleBps) 10000 - r4.p0) else 0
  let head1 := if cap1 then max 0 (nonnegDiv (inp.s1.investedCents * inp.s1.capMultipleBps) 10000 - r4.p1) else 0
  let head2 := if cap2 then max 0 (nonnegDiv (inp.s2.investedCents * inp.s2.capMultipleBps) 10000 - r4.p2) else 0
  let head3 := if cap3 then max 0 (nonnegDiv (inp.s3.investedCents * inp.s3.capMultipleBps) 10000 - r4.p3) else 0
  let wf0 : WFState :=
    { rem := remC1, c0 := 0, c1 := 0, c2 := 0, c3 := 0
      sat0 := (!act0) || (cap0 && head0 == 0)
      sat1 := (!act1) || (cap1 && head1 == 0)
      sat2 := (!act2) || (cap2 && head2 == 0)
      sat3 := (!act3) || (cap3 && head3 == 0) }
  let wf1 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf0
  let wf2 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf1
  let wf3 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf2
  let wf4 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf3
  let c2res := evalC2Final inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf4
  { common := c2res.common
    vsop := vsopPay
    s0 := r4.p0 + c2res.c2_0
    s1 := r4.p1 + c2res.c2_1
    s2 := r4.p2 + c2res.c2_2
    s3 := r4.p3 + c2res.c2_3 }

-- =============================================================================
-- 2^4 Pure Nash Equilibrium Selection
-- =============================================================================

structure MaskTable where
  m0  : MaskPayout
  m1  : MaskPayout
  m2  : MaskPayout
  m3  : MaskPayout
  m4  : MaskPayout
  m5  : MaskPayout
  m6  : MaskPayout
  m7  : MaskPayout
  m8  : MaskPayout
  m9  : MaskPayout
  m10 : MaskPayout
  m11 : MaskPayout
  m12 : MaskPayout
  m13 : MaskPayout
  m14 : MaskPayout
  m15 : MaskPayout
  deriving DecidableEq

def MaskTable.get (t : MaskTable) : Nat → MaskPayout
  | 0  => t.m0
  | 1  => t.m1
  | 2  => t.m2
  | 3  => t.m3
  | 4  => t.m4
  | 5  => t.m5
  | 6  => t.m6
  | 7  => t.m7
  | 8  => t.m8
  | 9  => t.m9
  | 10 => t.m10
  | 11 => t.m11
  | 12 => t.m12
  | 13 => t.m13
  | 14 => t.m14
  | _  => t.m15

def isStrategic (adj : Int) (s : WaterfallSeriesInput) : Bool :=
  (adj > 0) && (s.prefKind == 0 || s.prefKind == 2)

def isValidMask (st0 st1 st2 st3 : Bool) (m : Nat) : Bool :=
  (st0 || !maskBit m 0) &&
  (st1 || !maskBit m 1) &&
  (st2 || !maskBit m 2) &&
  (st3 || !maskBit m 3)

def isPureNE (t : MaskTable) (st0 st1 st2 st3 : Bool) (m : Nat) : Bool :=
  isValidMask st0 st1 st2 st3 m &&
  (!st0 || (t.get m).s0 ≥ (t.get (m ^^^ 1)).s0) &&
  (!st1 || (t.get m).s1 ≥ (t.get (m ^^^ 2)).s1) &&
  (!st2 || (t.get m).s2 ≥ (t.get (m ^^^ 4)).s2) &&
  (!st3 || (t.get m).s3 ≥ (t.get (m ^^^ 8)).s3)

def seriesSum (p : MaskPayout) : Int :=
  p.s0 + p.s1 + p.s2 + p.s3

def evalWaterfallNash2026 (inp : WaterfallInput) : WaterfallOutput :=
  let adj0 := computeAdjShares inp inp.s0
  let adj1 := computeAdjShares inp inp.s1
  let adj2 := computeAdjShares inp inp.s2
  let adj3 := computeAdjShares inp inp.s3
  let t : MaskTable :=
    { m0  := evalWaterfallMask inp adj0 adj1 adj2 adj3 0
      m1  := evalWaterfallMask inp adj0 adj1 adj2 adj3 1
      m2  := evalWaterfallMask inp adj0 adj1 adj2 adj3 2
      m3  := evalWaterfallMask inp adj0 adj1 adj2 adj3 3
      m4  := evalWaterfallMask inp adj0 adj1 adj2 adj3 4
      m5  := evalWaterfallMask inp adj0 adj1 adj2 adj3 5
      m6  := evalWaterfallMask inp adj0 adj1 adj2 adj3 6
      m7  := evalWaterfallMask inp adj0 adj1 adj2 adj3 7
      m8  := evalWaterfallMask inp adj0 adj1 adj2 adj3 8
      m9  := evalWaterfallMask inp adj0 adj1 adj2 adj3 9
      m10 := evalWaterfallMask inp adj0 adj1 adj2 adj3 10
      m11 := evalWaterfallMask inp adj0 adj1 adj2 adj3 11
      m12 := evalWaterfallMask inp adj0 adj1 adj2 adj3 12
      m13 := evalWaterfallMask inp adj0 adj1 adj2 adj3 13
      m14 := evalWaterfallMask inp adj0 adj1 adj2 adj3 14
      m15 := evalWaterfallMask inp adj0 adj1 adj2 adj3 15 }
  let st0 := isStrategic adj0 inp.s0
  let st1 := isStrategic adj1 inp.s1
  let st2 := isStrategic adj2 inp.s2
  let st3 := isStrategic adj3 inp.s3
  let allMasks : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]
  let nashMasks := allMasks.filter (isPureNE t st0 st1 st2 st3)
  let validMasks := allMasks.filter (isValidMask st0 st1 st2 st3)
  let nashCount : Int := Int.ofNat nashMasks.length
  let noPureNash := nashMasks.isEmpty
  let candMasks := if noPureNash then validMasks else nashMasks
  let bestMask : Nat :=
    match candMasks with
    | [] => 0
    | mHead :: mTail =>
        mTail.foldl
          (fun best m =>
            if seriesSum (t.get m) > seriesSum (t.get best) then m else best)
          mHead
  let sel := t.get bestMask
  let founderMin :=
    match nashMasks with
    | [] => sel.common
    | mHead :: mTail =>
        mTail.foldl (fun acc m => min acc (t.get m).common) (t.get mHead).common
  let founderMax :=
    match nashMasks with
    | [] => sel.common
    | mHead :: mTail =>
        mTail.foldl (fun acc m => max acc (t.get m).common) (t.get mHead).common
  let totalDist := sel.common + sel.vsop + sel.s0 + sel.s1 + sel.s2 + sel.s3
  { selectedMask := Int.ofNat bestMask
    nashCount := nashCount
    noPureNash := noPureNash
    commonPayoutCents := sel.common
    vsopPayoutCents := sel.vsop
    s0PayoutCents := sel.s0
    s1PayoutCents := sel.s1
    s2PayoutCents := sel.s2
    s3PayoutCents := sel.s3
    s0AdjShares := adj0
    s1AdjShares := adj1
    s2AdjShares := adj2
    s3AdjShares := adj3
    nashFounderMinCents := founderMin
    nashFounderMaxCents := founderMax
    totalDistributedCents := totalDist }

-- =============================================================================
-- GmbHG §§ 47 / 53 / 55 / 60 Governance + BGH 'Girmes' Treuepflicht
-- =============================================================================

def evalGmbhgGovernance2026 (inp : GmbhgGovernanceInput) : GmbhgGovernanceOutput :=
  let cy := clampInt inp.conflictedYes47_4 0 (max 0 inp.votesYes)
  let cn := clampInt inp.conflictedNo47_4 0 (max 0 inp.votesNo)
  let ca := clampInt inp.conflictedAbstain47_4 0 (max 0 inp.votesAbstain)
  let eligYes := max 0 inp.votesYes - cy
  let eligNo := max 0 inp.votesNo - cn
  let eligCast := eligYes + eligNo
  let excluded := cy + cn + ca
  let yesShareBps := if eligCast > 0 then nonnegDiv (eligYes * 10000) eligCast else 0
  let requiredBps :=
    if inp.resolutionKind == 0 then
      if inp.charterSupermajorityBps ≤ 5000 then 5001
      else min 10000 inp.charterSupermajorityBps
    else
      clampInt inp.charterSupermajorityBps 7500 10000
  let thresholdOk :=
    if inp.resolutionKind == 0 && inp.charterSupermajorityBps ≤ 5000 then
      eligYes * 2 > eligCast
    else
      eligYes * 10000 ≥ eligCast * requiredBps
  let notarialFormOk :=
    if inp.resolutionKind == 1 || inp.resolutionKind == 3 || inp.resolutionKind == 4 then
      inp.notarized53_3
    else
      true
  let unanimityMet :=
    if inp.resolutionKind == 3 then
      inp.affectedMinorityNo53_4 == 0
    else
      true
  let statutoryMet := (eligCast > 0) && thresholdOk && notarialFormOk && unanimityMet
  let vetoBlocksLow := inp.shaVetoTriggered && (inp.treuepflichtAbuseKleene != 2)
  let vetoBlocksHigh := inp.shaVetoTriggered && (inp.treuepflichtAbuseKleene == 0)
  let passesLow := statutoryMet && !vetoBlocksLow
  let passesHigh := statutoryMet && !vetoBlocksHigh
  let penumbra := passesLow != passesHigh
  { eligibleVotesYes := eligYes
    eligibleVotesNo := eligNo
    eligibleVotesCast := eligCast
    excludedConflictedVotes47_4 := excluded
    yesShareBps := yesShareBps
    requiredBps := requiredBps
    statutoryMajorityMet := statutoryMet
    unanimity53_4Met := unanimityMet
    notarialFormOk := notarialFormOk
    resolutionPassesLow := passesLow
    resolutionPassesHigh := passesHigh
    penumbraActive := penumbra }

-- =============================================================================
-- Helper Lemmas for Universal Theorems
-- =============================================================================

private theorem nonnegDiv_nonneg (val d : Int) : 0 ≤ nonnegDiv val d := by
  unfold nonnegDiv
  split
  · exact Int.le_refl 0
  · rename_i h
    have hpos : ¬ (val ≤ 0) ∧ ¬ (d ≤ 0) := by
      cases hval : decide (val ≤ 0) <;> cases hd : decide (d ≤ 0) <;> simp_all
    exact Int.ediv_nonneg (by omega) (by omega)

private theorem nonnegDiv_mul_le (x d : Int) (hd : 0 < d) :
    nonnegDiv x d * d ≤ max 0 x := by
  unfold nonnegDiv
  split
  · have : 0 ≤ max 0 x := by omega
    simpa using this
  · rename_i h
    have h1 : ¬ (x ≤ 0) := by
      intro hx
      have : (decide (x ≤ 0) || decide (d ≤ 0)) = true := by simp [hx]
      exact h this
    have hrem : 0 ≤ x % d := Int.emod_nonneg x (by omega)
    have hdiv := Int.ediv_add_emod x d
    have hcomm : d * (x / d) = (x / d) * d := Int.mul_comm d (x / d)
    omega

private theorem nonnegDiv_sum4_le (rem a0 a1 a2 a3 d : Int)
    (hrem : 0 ≤ rem) (ha0 : 0 ≤ a0) (ha1 : 0 ≤ a1) (ha2 : 0 ≤ a2) (ha3 : 0 ≤ a3)
    (hd : 0 < d) (hsum : a0 + a1 + a2 + a3 ≤ d) :
    nonnegDiv (rem * a0) d + nonnegDiv (rem * a1) d +
    nonnegDiv (rem * a2) d + nonnegDiv (rem * a3) d ≤ rem := by
  have hm0 : nonnegDiv (rem * a0) d * d ≤ rem * a0 := by
    have h := nonnegDiv_mul_le (rem * a0) d hd
    have hp : 0 ≤ rem * a0 := Int.mul_nonneg hrem ha0
    omega
  have hm1 : nonnegDiv (rem * a1) d * d ≤ rem * a1 := by
    have h := nonnegDiv_mul_le (rem * a1) d hd
    have hp : 0 ≤ rem * a1 := Int.mul_nonneg hrem ha1
    omega
  have hm2 : nonnegDiv (rem * a2) d * d ≤ rem * a2 := by
    have h := nonnegDiv_mul_le (rem * a2) d hd
    have hp : 0 ≤ rem * a2 := Int.mul_nonneg hrem ha2
    omega
  have hm3 : nonnegDiv (rem * a3) d * d ≤ rem * a3 := by
    have h := nonnegDiv_mul_le (rem * a3) d hd
    have hp : 0 ≤ rem * a3 := Int.mul_nonneg hrem ha3
    omega
  have hqsum :
      (nonnegDiv (rem * a0) d + nonnegDiv (rem * a1) d +
       nonnegDiv (rem * a2) d + nonnegDiv (rem * a3) d) * d ≤
      rem * (a0 + a1 + a2 + a3) := by
    have h1 :
        (nonnegDiv (rem * a0) d + nonnegDiv (rem * a1) d +
         nonnegDiv (rem * a2) d + nonnegDiv (rem * a3) d) * d =
        nonnegDiv (rem * a0) d * d + nonnegDiv (rem * a1) d * d +
        nonnegDiv (rem * a2) d * d + nonnegDiv (rem * a3) d * d := by
      simp only [Int.add_mul]
    have h2 : rem * (a0 + a1 + a2 + a3) = rem * a0 + rem * a1 + rem * a2 + rem * a3 := by
      simp only [Int.mul_add]
    omega
  have hle : rem * (a0 + a1 + a2 + a3) ≤ rem * d :=
    Int.mul_le_mul_of_nonneg_left hsum hrem
  have hqd :
      (nonnegDiv (rem * a0) d + nonnegDiv (rem * a1) d +
       nonnegDiv (rem * a2) d + nonnegDiv (rem * a3) d) * d ≤ rem * d :=
    Int.le_trans hqsum hle
  by_cases hgt :
      rem < nonnegDiv (rem * a0) d + nonnegDiv (rem * a1) d +
            nonnegDiv (rem * a2) d + nonnegDiv (rem * a3) d
  · have :
        rem * d <
        (nonnegDiv (rem * a0) d + nonnegDiv (rem * a1) d +
         nonnegDiv (rem * a2) d + nonnegDiv (rem * a3) d) * d :=
      Int.mul_lt_mul_of_pos_right hgt hd
    omega
  · omega

private theorem rankClaim_nonneg (s : WaterfallSeriesInput) (adj : Int) (conv : Bool) (r : Int) :
    0 ≤ rankClaim s adj conv r := by
  unfold rankClaim
  split
  · exact nonnegDiv_nonneg _ _
  · exact Int.le_refl 0

private theorem ite_nonneg {c : Bool} {x : Int} (hx : 0 ≤ x) :
    0 ≤ (if c = true then x else 0) := by
  cases c <;> simp [hx]

private theorem evalRankStep_inv (inp : WaterfallInput) (adj0 adj1 adj2 adj3 : Int)
    (mask : Nat) (r : Int) (st : RankState)
    (hrem : 0 ≤ st.rem) (hp0 : 0 ≤ st.p0) (hp1 : 0 ≤ st.p1) (hp2 : 0 ≤ st.p2) (hp3 : 0 ≤ st.p3) :
    let st' := evalRankStep inp adj0 adj1 adj2 adj3 mask r st
    0 ≤ st'.rem ∧ 0 ≤ st'.p0 ∧ 0 ≤ st'.p1 ∧ 0 ≤ st'.p2 ∧ 0 ≤ st'.p3 ∧
    st'.rem + st'.p0 + st'.p1 + st'.p2 + st'.p3 =
      st.rem + st.p0 + st.p1 + st.p2 + st.p3 := by
  unfold evalRankStep
  dsimp only
  have hc0 : 0 ≤ rankClaim inp.s0 adj0 (maskBit mask 0) r := rankClaim_nonneg _ _ _ _
  have hc1 : 0 ≤ rankClaim inp.s1 adj1 (maskBit mask 1) r := rankClaim_nonneg _ _ _ _
  have hc2 : 0 ≤ rankClaim inp.s2 adj2 (maskBit mask 2) r := rankClaim_nonneg _ _ _ _
  have hc3 : 0 ≤ rankClaim inp.s3 adj3 (maskBit mask 3) r := rankClaim_nonneg _ _ _ _
  by_cases hsum0 :
      rankClaim inp.s0 adj0 (maskBit mask 0) r + rankClaim inp.s1 adj1 (maskBit mask 1) r +
      rankClaim inp.s2 adj2 (maskBit mask 2) r + rankClaim inp.s3 adj3 (maskBit mask 3) r ≤ 0
  · simp only [hsum0, ↓reduceIte]
    exact ⟨hrem, hp0, hp1, hp2, hp3, trivial⟩
  · simp only [hsum0, ↓reduceIte]
    by_cases hge :
        st.rem ≥ rankClaim inp.s0 adj0 (maskBit mask 0) r + rankClaim inp.s1 adj1 (maskBit mask 1) r +
                 rankClaim inp.s2 adj2 (maskBit mask 2) r + rankClaim inp.s3 adj3 (maskBit mask 3) r
    · simp only [hge, ↓reduceIte]
      refine ⟨by omega, by omega, by omega, by omega, by omega, by omega⟩
    · simp only [hge, ↓reduceIte]
      have hd : 0 < rankClaim inp.s0 adj0 (maskBit mask 0) r +
                    rankClaim inp.s1 adj1 (maskBit mask 1) r +
                    rankClaim inp.s2 adj2 (maskBit mask 2) r +
                    rankClaim inp.s3 adj3 (maskBit mask 3) r := by omega
      have hqsum := nonnegDiv_sum4_le st.rem
        (rankClaim inp.s0 adj0 (maskBit mask 0) r)
        (rankClaim inp.s1 adj1 (maskBit mask 1) r)
        (rankClaim inp.s2 adj2 (maskBit mask 2) r)
        (rankClaim inp.s3 adj3 (maskBit mask 3) r)
        (rankClaim inp.s0 adj0 (maskBit mask 0) r +
         rankClaim inp.s1 adj1 (maskBit mask 1) r +
         rankClaim inp.s2 adj2 (maskBit mask 2) r +
         rankClaim inp.s3 adj3 (maskBit mask 3) r)
        hrem hc0 hc1 hc2 hc3 hd (Int.le_refl _)
      have hq0 := nonnegDiv_nonneg (st.rem * rankClaim inp.s0 adj0 (maskBit mask 0) r)
        (rankClaim inp.s0 adj0 (maskBit mask 0) r +
         rankClaim inp.s1 adj1 (maskBit mask 1) r +
         rankClaim inp.s2 adj2 (maskBit mask 2) r +
         rankClaim inp.s3 adj3 (maskBit mask 3) r)
      have hq1 := nonnegDiv_nonneg (st.rem * rankClaim inp.s1 adj1 (maskBit mask 1) r)
        (rankClaim inp.s0 adj0 (maskBit mask 0) r +
         rankClaim inp.s1 adj1 (maskBit mask 1) r +
         rankClaim inp.s2 adj2 (maskBit mask 2) r +
         rankClaim inp.s3 adj3 (maskBit mask 3) r)
      have hq2 := nonnegDiv_nonneg (st.rem * rankClaim inp.s2 adj2 (maskBit mask 2) r)
        (rankClaim inp.s0 adj0 (maskBit mask 0) r +
         rankClaim inp.s1 adj1 (maskBit mask 1) r +
         rankClaim inp.s2 adj2 (maskBit mask 2) r +
         rankClaim inp.s3 adj3 (maskBit mask 3) r)
      have hq3 := nonnegDiv_nonneg (st.rem * rankClaim inp.s3 adj3 (maskBit mask 3) r)
        (rankClaim inp.s0 adj0 (maskBit mask 0) r +
         rankClaim inp.s1 adj1 (maskBit mask 1) r +
         rankClaim inp.s2 adj2 (maskBit mask 2) r +
         rankClaim inp.s3 adj3 (maskBit mask 3) r)
      by_cases h0 : rankClaim inp.s0 adj0 (maskBit mask 0) r > 0
      · simp [h0]; omega
      · by_cases h1 : rankClaim inp.s1 adj1 (maskBit mask 1) r > 0
        · simp [h0, h1]; omega
        · by_cases h2 : rankClaim inp.s2 adj2 (maskBit mask 2) r > 0
          · simp [h0, h1, h2]; omega
          · have h3 : rankClaim inp.s3 adj3 (maskBit mask 3) r > 0 := by omega
            simp [h0, h1, h2, h3]; omega

private theorem evalVsop_bounds (inp : WaterfallInput) (exitPos remB : Int)
    (adj0 adj1 adj2 adj3 : Int) (act0 act1 act2 act3 : Bool)
    (hrem : 0 ≤ remB) :
    let v := evalVsop inp exitPos remB adj0 adj1 adj2 adj3 act0 act1 act2 act3
    0 ≤ v ∧ v ≤ remB := by
  unfold evalVsop
  dsimp only
  by_cases hcliff : inp.vsopCliffHurdle = true
  · simp only [hcliff, ↓reduceIte]
    by_cases hhurdle : inp.exitProceedsCents ≥ inp.vsopHurdleExitCents
    · simp only [hhurdle, ↓reduceIte]
      have := nonnegDiv_nonneg (exitPos * clampInt inp.vsopCliffBps 0 10000) 10000
      omega
    · simp only [hhurdle, ↓reduceIte]
      omega
  · simp only [hcliff, Bool.false_eq_true, ↓reduceIte]
    by_cases hv : max 0 inp.vsopUnits = 0
    · simp only [hv, beq_self_eq_true, ↓reduceIte]
      omega
    · have hne : (max 0 inp.vsopUnits == 0) = false := by simp [beq_iff_eq, hv]
      simp only [hne, Bool.false_eq_true, ↓reduceIte]
      have := nonnegDiv_nonneg
        (max 0 inp.vsopUnits * max 0 (remB - (max 1 inp.commonShares +
          (if act0 = true then adj0 else 0) + (if act1 = true then adj1 else 0) +
          (if act2 = true then adj2 else 0) + (if act3 = true then adj3 else 0)) *
          max 0 inp.vsopStrikeCentsPerUnit))
        ((max 1 inp.commonShares +
          (if act0 = true then adj0 else 0) + (if act1 = true then adj1 else 0) +
          (if act2 = true then adj2 else 0) + (if act3 = true then adj3 else 0)) +
          max 0 inp.vsopUnits)
      omega

private theorem wfPass_core (anyCand c0 c1 c2 c3 : Bool) (h0 h1 h2 h3 : Int)
    (hh0 : 0 ≤ h0) (hh1 : 0 ≤ h1) (hh2 : 0 ≤ h2) (hh3 : 0 ≤ h3)
    (st : WFState)
    (hrem : 0 ≤ st.rem) (hc0 : 0 ≤ st.c0) (hc1 : 0 ≤ st.c1) (hc2 : 0 ≤ st.c2) (hc3 : 0 ≤ st.c3)
    (s0 s1 s2 s3 : Bool) :
    let d0 := if c0 = true then h0 else 0
    let d1 := if c1 = true then h1 else 0
    let d2 := if c2 = true then h2 else 0
    let d3 := if c3 = true then h3 else 0
    let st' := if (anyCand && decide (d0 + d1 + d2 + d3 ≤ st.rem)) = true then
      { rem := st.rem - (d0 + d1 + d2 + d3)
        c0 := st.c0 + d0
        c1 := st.c1 + d1
        c2 := st.c2 + d2
        c3 := st.c3 + d3
        sat0 := s0
        sat1 := s1
        sat2 := s2
        sat3 := s3 }
      else st
    0 ≤ st'.rem ∧ 0 ≤ st'.c0 ∧ 0 ≤ st'.c1 ∧ 0 ≤ st'.c2 ∧ 0 ≤ st'.c3 ∧
    st'.rem + st'.c0 + st'.c1 + st'.c2 + st'.c3 = st.rem + st.c0 + st.c1 + st.c2 + st.c3 := by
  dsimp only
  have hd0 := ite_nonneg hh0 (c := c0)
  have hd1 := ite_nonneg hh1 (c := c1)
  have hd2 := ite_nonneg hh2 (c := c2)
  have hd3 := ite_nonneg hh3 (c := c3)
  by_cases hcond : (anyCand && decide ((if c0 = true then h0 else 0) + (if c1 = true then h1 else 0) + (if c2 = true then h2 else 0) + (if c3 = true then h3 else 0) ≤ st.rem)) = true
  · simp only [hcond, ↓reduceIte]
    have hle := of_decide_eq_true ((Bool.and_eq_true _ _).mp hcond).2
    refine ⟨by omega, by omega, by omega, by omega, by omega, by omega⟩
  · simp only [hcond, ↓reduceIte]
    exact ⟨hrem, hc0, hc1, hc2, hc3, rfl⟩

private theorem wfPass_inv (commonShares adj0 adj1 adj2 adj3 : Int)
    (act0 act1 act2 act3 cap0 cap1 cap2 cap3 : Bool)
    (head0 head1 head2 head3 : Int)
    (hh0 : 0 ≤ head0) (hh1 : 0 ≤ head1) (hh2 : 0 ≤ head2) (hh3 : 0 ≤ head3)
    (st : WFState)
    (hrem : 0 ≤ st.rem) (hc0 : 0 ≤ st.c0) (hc1 : 0 ≤ st.c1) (hc2 : 0 ≤ st.c2) (hc3 : 0 ≤ st.c3) :
    let st' := wfPass commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 st
    0 ≤ st'.rem ∧ 0 ≤ st'.c0 ∧ 0 ≤ st'.c1 ∧ 0 ≤ st'.c2 ∧ 0 ≤ st'.c3 ∧
    st'.rem + st'.c0 + st'.c1 + st'.c2 + st'.c3 =
      st.rem + st.c0 + st.c1 + st.c2 + st.c3 := by
  unfold wfPass
  exact wfPass_core _ _ _ _ _ head0 head1 head2 head3 hh0 hh1 hh2 hh3 st hrem hc0 hc1 hc2 hc3 _ _ _ _

private theorem min_cap_bounds (cap : Bool) (raw head : Int) (hraw : 0 ≤ raw) (hhead : 0 ≤ head) :
    0 ≤ (if cap = true then min raw head else raw) ∧
    (if cap = true then min raw head else raw) ≤ raw := by
  cases cap <;> simp <;> omega

private theorem evalC2Final_inv (commonShares adj0 adj1 adj2 adj3 : Int)
    (ha0 : 0 ≤ adj0) (ha1 : 0 ≤ adj1) (ha2 : 0 ≤ adj2) (ha3 : 0 ≤ adj3)
    (act0 act1 act2 act3 cap0 cap1 cap2 cap3 : Bool)
    (head0 head1 head2 head3 : Int)
    (hh0 : 0 ≤ head0) (hh1 : 0 ≤ head1) (hh2 : 0 ≤ head2) (hh3 : 0 ≤ head3)
    (wf4 : WFState)
    (hrem : 0 ≤ wf4.rem) (hc0 : 0 ≤ wf4.c0) (hc1 : 0 ≤ wf4.c1) (hc2 : 0 ≤ wf4.c2) (hc3 : 0 ≤ wf4.c3) :
    let res := evalC2Final commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf4
    0 ≤ res.common ∧ 0 ≤ res.c2_0 ∧ 0 ≤ res.c2_1 ∧ 0 ≤ res.c2_2 ∧ 0 ≤ res.c2_3 ∧
    res.common + res.c2_0 + res.c2_1 + res.c2_2 + res.c2_3 =
      wf4.rem + wf4.c0 + wf4.c1 + wf4.c2 + wf4.c3 := by
  unfold evalC2Final
  dsimp only
  have ha0' : 0 ≤ (if (act0 && !wf4.sat0) = true then adj0 else 0) := ite_nonneg ha0
  have ha1' : 0 ≤ (if (act1 && !wf4.sat1) = true then adj1 else 0) := ite_nonneg ha1
  have ha2' : 0 ≤ (if (act2 && !wf4.sat2) = true then adj2 else 0) := ite_nonneg ha2
  have ha3' : 0 ≤ (if (act3 && !wf4.sat3) = true then adj3 else 0) := ite_nonneg ha3
  have hwPos : 0 < max 1 commonShares +
      (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0) := by omega
  have hsumLe :
      (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0) ≤
      max 1 commonShares +
      (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0) := by omega
  have hrawSum := nonnegDiv_sum4_le wf4.rem _ _ _ _ _ hrem ha0' ha1' ha2' ha3' hwPos hsumLe
  have hr0 := nonnegDiv_nonneg (wf4.rem * (if (act0 && !wf4.sat0) = true then adj0 else 0))
    (max 1 commonShares + (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0))
  have hr1 := nonnegDiv_nonneg (wf4.rem * (if (act1 && !wf4.sat1) = true then adj1 else 0))
    (max 1 commonShares + (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0))
  have hr2 := nonnegDiv_nonneg (wf4.rem * (if (act2 && !wf4.sat2) = true then adj2 else 0))
    (max 1 commonShares + (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0))
  have hr3 := nonnegDiv_nonneg (wf4.rem * (if (act3 && !wf4.sat3) = true then adj3 else 0))
    (max 1 commonShares + (if (act0 && !wf4.sat0) = true then adj0 else 0) +
      (if (act1 && !wf4.sat1) = true then adj1 else 0) +
      (if (act2 && !wf4.sat2) = true then adj2 else 0) +
      (if (act3 && !wf4.sat3) = true then adj3 else 0))
  have hm0 := min_cap_bounds cap0 _ head0 hr0 hh0
  have hm1 := min_cap_bounds cap1 _ head1 hr1 hh1
  have hm2 := min_cap_bounds cap2 _ head2 hr2 hh2
  have hm3 := min_cap_bounds cap3 _ head3 hr3 hh3
  refine ⟨by omega, by omega, by omega, by omega, by omega, by omega⟩

private theorem head_nonneg (cap : Bool) (inv capBps p : Int) :
    0 ≤ (if cap = true then max 0 (nonnegDiv (inv * capBps) 10000 - p) else 0) := by
  cases cap <;> simp <;> omega

private theorem combine_inv (exitPos vsopPay : Int) (r4 : RankState) (wf4 : WFState) (c2res : WFResult)
    (h1 : 0 ≤ r4.rem ∧ 0 ≤ r4.p0 ∧ 0 ≤ r4.p1 ∧ 0 ≤ r4.p2 ∧ 0 ≤ r4.p3 ∧
          r4.rem + r4.p0 + r4.p1 + r4.p2 + r4.p3 = exitPos)
    (h2 : 0 ≤ vsopPay ∧ vsopPay ≤ r4.rem)
    (h3 : 0 ≤ wf4.rem ∧ 0 ≤ wf4.c0 ∧ 0 ≤ wf4.c1 ∧ 0 ≤ wf4.c2 ∧ 0 ≤ wf4.c3 ∧
          wf4.rem + wf4.c0 + wf4.c1 + wf4.c2 + wf4.c3 = r4.rem - vsopPay)
    (h4 : 0 ≤ c2res.common ∧ 0 ≤ c2res.c2_0 ∧ 0 ≤ c2res.c2_1 ∧ 0 ≤ c2res.c2_2 ∧ 0 ≤ c2res.c2_3 ∧
          c2res.common + c2res.c2_0 + c2res.c2_1 + c2res.c2_2 + c2res.c2_3 =
            wf4.rem + wf4.c0 + wf4.c1 + wf4.c2 + wf4.c3) :
    0 ≤ c2res.common ∧ 0 ≤ vsopPay ∧ 0 ≤ r4.p0 + c2res.c2_0 ∧ 0 ≤ r4.p1 + c2res.c2_1 ∧
    0 ≤ r4.p2 + c2res.c2_2 ∧ 0 ≤ r4.p3 + c2res.c2_3 ∧
    c2res.common + vsopPay + (r4.p0 + c2res.c2_0) + (r4.p1 + c2res.c2_1) +
      (r4.p2 + c2res.c2_2) + (r4.p3 + c2res.c2_3) = exitPos := by
  omega

private theorem evalWaterfallMask_inv (inp : WaterfallInput) (adj0 adj1 adj2 adj3 : Int) (mask : Nat)
    (ha0 : 0 ≤ adj0) (ha1 : 0 ≤ adj1) (ha2 : 0 ≤ adj2) (ha3 : 0 ≤ adj3) :
    let out := evalWaterfallMask inp adj0 adj1 adj2 adj3 mask
    0 ≤ out.common ∧ 0 ≤ out.vsop ∧ 0 ≤ out.s0 ∧ 0 ≤ out.s1 ∧ 0 ≤ out.s2 ∧ 0 ≤ out.s3 ∧
    out.common + out.vsop + out.s0 + out.s1 + out.s2 + out.s3 = max 0 inp.exitProceedsCents := by
  unfold evalWaterfallMask
  dsimp only
  let exitPos := max 0 inp.exitProceedsCents
  let r0 : RankState := { rem := exitPos, p0 := 0, p1 := 0, p2 := 0, p3 := 0 }
  let r1 := evalRankStep inp adj0 adj1 adj2 adj3 mask 0 r0
  let r2 := evalRankStep inp adj0 adj1 adj2 adj3 mask 1 r1
  let r3 := evalRankStep inp adj0 adj1 adj2 adj3 mask 2 r2
  let r4 := evalRankStep inp adj0 adj1 adj2 adj3 mask 3 r3
  let b0 := maskBit mask 0
  let b1 := maskBit mask 1
  let b2 := maskBit mask 2
  let b3 := maskBit mask 3
  let act0 := decide (adj0 > 0) && (b0 || (inp.s0.prefKind == 1) || (inp.s0.prefKind == 2))
  let act1 := decide (adj1 > 0) && (b1 || (inp.s1.prefKind == 1) || (inp.s1.prefKind == 2))
  let act2 := decide (adj2 > 0) && (b2 || (inp.s2.prefKind == 1) || (inp.s2.prefKind == 2))
  let act3 := decide (adj3 > 0) && (b3 || (inp.s3.prefKind == 1) || (inp.s3.prefKind == 2))
  let vsopPay := evalVsop inp exitPos r4.rem adj0 adj1 adj2 adj3 act0 act1 act2 act3
  let remC1 := r4.rem - vsopPay
  let cap0 := !b0 && (inp.s0.prefKind == 2)
  let cap1 := !b1 && (inp.s1.prefKind == 2)
  let cap2 := !b2 && (inp.s2.prefKind == 2)
  let cap3 := !b3 && (inp.s3.prefKind == 2)
  let head0 := if cap0 = true then max 0 (nonnegDiv (inp.s0.investedCents * inp.s0.capMultipleBps) 10000 - r4.p0) else 0
  let head1 := if cap1 = true then max 0 (nonnegDiv (inp.s1.investedCents * inp.s1.capMultipleBps) 10000 - r4.p1) else 0
  let head2 := if cap2 = true then max 0 (nonnegDiv (inp.s2.investedCents * inp.s2.capMultipleBps) 10000 - r4.p2) else 0
  let head3 := if cap3 = true then max 0 (nonnegDiv (inp.s3.investedCents * inp.s3.capMultipleBps) 10000 - r4.p3) else 0
  let wf0 : WFState :=
    { rem := remC1, c0 := 0, c1 := 0, c2 := 0, c3 := 0
      sat0 := !act0 || (cap0 && head0 == 0)
      sat1 := !act1 || (cap1 && head1 == 0)
      sat2 := !act2 || (cap2 && head2 == 0)
      sat3 := !act3 || (cap3 && head3 == 0) }
  let wf1 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf0
  let wf2 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf1
  let wf3 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf2
  let wf4 := wfPass inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 wf3
  have hr0 : (0 : Int) ≤ exitPos := by omega
  have hi1 := evalRankStep_inv inp adj0 adj1 adj2 adj3 mask 0 r0 hr0 (Int.le_refl 0) (Int.le_refl 0) (Int.le_refl 0) (Int.le_refl 0)
  have hi2 := evalRankStep_inv inp adj0 adj1 adj2 adj3 mask 1 r1 hi1.1 hi1.2.1 hi1.2.2.1 hi1.2.2.2.1 hi1.2.2.2.2.1
  have hi3 := evalRankStep_inv inp adj0 adj1 adj2 adj3 mask 2 r2 hi2.1 hi2.2.1 hi2.2.2.1 hi2.2.2.2.1 hi2.2.2.2.2.1
  have hi4 := evalRankStep_inv inp adj0 adj1 adj2 adj3 mask 3 r3 hi3.1 hi3.2.1 hi3.2.2.1 hi3.2.2.2.1 hi3.2.2.2.2.1
  have hr4 : 0 ≤ r4.rem ∧ 0 ≤ r4.p0 ∧ 0 ≤ r4.p1 ∧ 0 ≤ r4.p2 ∧ 0 ≤ r4.p3 ∧
      r4.rem + r4.p0 + r4.p1 + r4.p2 + r4.p3 = exitPos :=
    ⟨hi4.1, hi4.2.1, hi4.2.2.1, hi4.2.2.2.1, hi4.2.2.2.2.1,
      hi4.2.2.2.2.2.trans (hi3.2.2.2.2.2.trans (hi2.2.2.2.2.2.trans (hi1.2.2.2.2.2.trans (by dsimp [r0]; omega))))⟩
  have hvsop := evalVsop_bounds inp exitPos r4.rem adj0 adj1 adj2 adj3 act0 act1 act2 act3 hi4.1
  have hremC1 : 0 ≤ remC1 := by dsimp [remC1]; omega
  have hh0 : 0 ≤ head0 := head_nonneg cap0 inp.s0.investedCents inp.s0.capMultipleBps r4.p0
  have hh1 : 0 ≤ head1 := head_nonneg cap1 inp.s1.investedCents inp.s1.capMultipleBps r4.p1
  have hh2 : 0 ≤ head2 := head_nonneg cap2 inp.s2.investedCents inp.s2.capMultipleBps r4.p2
  have hh3 : 0 ≤ head3 := head_nonneg cap3 inp.s3.investedCents inp.s3.capMultipleBps r4.p3
  have hw1 := wfPass_inv inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 hh0 hh1 hh2 hh3 wf0 hremC1 (Int.le_refl 0) (Int.le_refl 0) (Int.le_refl 0) (Int.le_refl 0)
  have hw2 := wfPass_inv inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 hh0 hh1 hh2 hh3 wf1 hw1.1 hw1.2.1 hw1.2.2.1 hw1.2.2.2.1 hw1.2.2.2.2.1
  have hw3 := wfPass_inv inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 hh0 hh1 hh2 hh3 wf2 hw2.1 hw2.2.1 hw2.2.2.1 hw2.2.2.2.1 hw2.2.2.2.2.1
  have hw4 := wfPass_inv inp.commonShares adj0 adj1 adj2 adj3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 hh0 hh1 hh2 hh3 wf3 hw3.1 hw3.2.1 hw3.2.2.1 hw3.2.2.2.1 hw3.2.2.2.2.1
  have hwf4 : 0 ≤ wf4.rem ∧ 0 ≤ wf4.c0 ∧ 0 ≤ wf4.c1 ∧ 0 ≤ wf4.c2 ∧ 0 ≤ wf4.c3 ∧
      wf4.rem + wf4.c0 + wf4.c1 + wf4.c2 + wf4.c3 = r4.rem - vsopPay :=
    ⟨hw4.1, hw4.2.1, hw4.2.2.1, hw4.2.2.2.1, hw4.2.2.2.2.1,
      hw4.2.2.2.2.2.trans (hw3.2.2.2.2.2.trans (hw2.2.2.2.2.2.trans (hw1.2.2.2.2.2.trans (by dsimp [wf0, remC1]; omega))))⟩
  have hc2 := evalC2Final_inv inp.commonShares adj0 adj1 adj2 adj3 ha0 ha1 ha2 ha3 act0 act1 act2 act3 cap0 cap1 cap2 cap3 head0 head1 head2 head3 hh0 hh1 hh2 hh3 wf4 hw4.1 hw4.2.1 hw4.2.2.1 hw4.2.2.2.1 hw4.2.2.2.2.1
  exact combine_inv exitPos vsopPay r4 wf4 _ hr4 hvsop hwf4 hc2

-- =============================================================================
-- Universal Theorems (8)
-- =============================================================================

theorem full_ratchet_never_reduces_shares (inp : WaterfallInput) (s : WaterfallSeriesInput) :
    max 0 s.shares ≤ computeAdjShares inp s := by
  unfold computeAdjShares
  dsimp only
  split
  · rename_i hcond
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hcond
    have hs : s.shares > 0 := hcond.1.2
    by_cases hk3 : s.antiDilutionKind == 3
    · simp only [hk3, ↓reduceIte]; omega
    · simp only [hk3, Bool.false_eq_true, ↓reduceIte]
      by_cases hk1 : s.antiDilutionKind == 1
      · simp only [hk1, ↓reduceIte]; omega
      · simp only [hk1, Bool.false_eq_true, ↓reduceIte]
        by_cases hk2 : s.antiDilutionKind == 2
        · simp only [hk2, ↓reduceIte]
          by_cases ha : max 0 inp.s0.shares + max 0 inp.s1.shares + max 0 inp.s2.shares + max 0 inp.s3.shares > 0
          · simp only [ha, ↓reduceIte]; omega
          · simp only [ha, ↓reduceIte]; omega
        · simp only [hk2, Bool.false_eq_true, ↓reduceIte]; omega
  · exact Int.le_refl (max 0 s.shares)

theorem waterfall_mask_exact_conservation (inp : WaterfallInput) (mask : Nat) :
    let adj0 := computeAdjShares inp inp.s0
    let adj1 := computeAdjShares inp inp.s1
    let adj2 := computeAdjShares inp inp.s2
    let adj3 := computeAdjShares inp inp.s3
    let out := evalWaterfallMask inp adj0 adj1 adj2 adj3 mask
    out.common + out.vsop + out.s0 + out.s1 + out.s2 + out.s3 = max 0 inp.exitProceedsCents := by
  have ha0 : 0 ≤ computeAdjShares inp inp.s0 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s0)
  have ha1 : 0 ≤ computeAdjShares inp inp.s1 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s1)
  have ha2 : 0 ≤ computeAdjShares inp inp.s2 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s2)
  have ha3 : 0 ≤ computeAdjShares inp inp.s3 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s3)
  exact (evalWaterfallMask_inv inp _ _ _ _ mask ha0 ha1 ha2 ha3).2.2.2.2.2.2

theorem waterfall_payouts_nonneg (inp : WaterfallInput) (mask : Nat) :
    let adj0 := computeAdjShares inp inp.s0
    let adj1 := computeAdjShares inp inp.s1
    let adj2 := computeAdjShares inp inp.s2
    let adj3 := computeAdjShares inp inp.s3
    let out := evalWaterfallMask inp adj0 adj1 adj2 adj3 mask
    0 ≤ out.common ∧ 0 ≤ out.vsop ∧ 0 ≤ out.s0 ∧ 0 ≤ out.s1 ∧ 0 ≤ out.s2 ∧ 0 ≤ out.s3 := by
  have ha0 : 0 ≤ computeAdjShares inp inp.s0 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s0)
  have ha1 : 0 ≤ computeAdjShares inp inp.s1 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s1)
  have ha2 : 0 ≤ computeAdjShares inp inp.s2 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s2)
  have ha3 : 0 ≤ computeAdjShares inp inp.s3 :=
    Int.le_trans (by omega) (full_ratchet_never_reduces_shares inp inp.s3)
  have h := evalWaterfallMask_inv inp _ _ _ _ mask ha0 ha1 ha2 ha3
  exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2.1⟩

private theorem maskTable_get_prop {P : MaskPayout → Prop} (t : MaskTable)
    (h0 : P t.m0) (h1 : P t.m1) (h2 : P t.m2) (h3 : P t.m3)
    (h4 : P t.m4) (h5 : P t.m5) (h6 : P t.m6) (h7 : P t.m7)
    (h8 : P t.m8) (h9 : P t.m9) (h10 : P t.m10) (h11 : P t.m11)
    (h12 : P t.m12) (h13 : P t.m13) (h14 : P t.m14) (h15 : P t.m15)
    (m : Nat) : P (t.get m) := by
  match m with
  | 0 => exact h0
  | 1 => exact h1
  | 2 => exact h2
  | 3 => exact h3
  | 4 => exact h4
  | 5 => exact h5
  | 6 => exact h6
  | 7 => exact h7
  | 8 => exact h8
  | 9 => exact h9
  | 10 => exact h10
  | 11 => exact h11
  | 12 => exact h12
  | 13 => exact h13
  | 14 => exact h14
  | _ + 15 => exact h15

theorem waterfall_nash_exact_conservation (inp : WaterfallInput) :
    (evalWaterfallNash2026 inp).totalDistributedCents = max 0 inp.exitProceedsCents := by
  unfold evalWaterfallNash2026
  dsimp only
  apply maskTable_get_prop (P := fun p => p.common + p.vsop + p.s0 + p.s1 + p.s2 + p.s3 = max 0 inp.exitProceedsCents)
  · exact waterfall_mask_exact_conservation inp 0
  · exact waterfall_mask_exact_conservation inp 1
  · exact waterfall_mask_exact_conservation inp 2
  · exact waterfall_mask_exact_conservation inp 3
  · exact waterfall_mask_exact_conservation inp 4
  · exact waterfall_mask_exact_conservation inp 5
  · exact waterfall_mask_exact_conservation inp 6
  · exact waterfall_mask_exact_conservation inp 7
  · exact waterfall_mask_exact_conservation inp 8
  · exact waterfall_mask_exact_conservation inp 9
  · exact waterfall_mask_exact_conservation inp 10
  · exact waterfall_mask_exact_conservation inp 11
  · exact waterfall_mask_exact_conservation inp 12
  · exact waterfall_mask_exact_conservation inp 13
  · exact waterfall_mask_exact_conservation inp 14
  · exact waterfall_mask_exact_conservation inp 15

theorem waterfall_nash_payouts_nonneg (inp : WaterfallInput) :
    let out := evalWaterfallNash2026 inp
    0 ≤ out.commonPayoutCents ∧ 0 ≤ out.vsopPayoutCents ∧
    0 ≤ out.s0PayoutCents ∧ 0 ≤ out.s1PayoutCents ∧
    0 ≤ out.s2PayoutCents ∧ 0 ≤ out.s3PayoutCents := by
  unfold evalWaterfallNash2026
  dsimp only
  apply maskTable_get_prop (P := fun p => 0 ≤ p.common ∧ 0 ≤ p.vsop ∧ 0 ≤ p.s0 ∧ 0 ≤ p.s1 ∧ 0 ≤ p.s2 ∧ 0 ≤ p.s3)
  · exact waterfall_payouts_nonneg inp 0
  · exact waterfall_payouts_nonneg inp 1
  · exact waterfall_payouts_nonneg inp 2
  · exact waterfall_payouts_nonneg inp 3
  · exact waterfall_payouts_nonneg inp 4
  · exact waterfall_payouts_nonneg inp 5
  · exact waterfall_payouts_nonneg inp 6
  · exact waterfall_payouts_nonneg inp 7
  · exact waterfall_payouts_nonneg inp 8
  · exact waterfall_payouts_nonneg inp 9
  · exact waterfall_payouts_nonneg inp 10
  · exact waterfall_payouts_nonneg inp 11
  · exact waterfall_payouts_nonneg inp 12
  · exact waterfall_payouts_nonneg inp 13
  · exact waterfall_payouts_nonneg inp 14
  · exact waterfall_payouts_nonneg inp 15

theorem gmbhg_53_4_unanimity_required (inp : GmbhgGovernanceInput)
    (hkind : inp.resolutionKind = 3)
    (hno : inp.affectedMinorityNo53_4 > 0) :
    let out := evalGmbhgGovernance2026 inp
    out.unanimity53_4Met = false ∧
    out.resolutionPassesLow = false ∧
    out.resolutionPassesHigh = false := by
  unfold evalGmbhgGovernance2026
  dsimp only
  have hne : (inp.affectedMinorityNo53_4 == 0) = false := by
    simp [beq_iff_eq]; omega
  simp [hkind, hne]

theorem gmbhg_47_4_conflict_excludes_votes (inp : GmbhgGovernanceInput) :
    let out := evalGmbhgGovernance2026 inp
    out.eligibleVotesYes ≤ out.eligibleVotesCast ∧
    0 ≤ out.excludedConflictedVotes47_4 := by
  unfold evalGmbhgGovernance2026 clampInt
  dsimp only
  omega

theorem gmbhg_gov_kleene_ordered (inp : GmbhgGovernanceInput) :
    (evalGmbhgGovernance2026 inp).resolutionPassesLow = true →
    (evalGmbhgGovernance2026 inp).resolutionPassesHigh = true := by
  unfold evalGmbhgGovernance2026
  dsimp only
  intro h
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at h ⊢
  refine ⟨h.1, ?_⟩
  by_cases hv : inp.shaVetoTriggered = true
  · have hkle : (inp.treuepflichtAbuseKleene != 2) = false := by
      cases hne : (inp.treuepflichtAbuseKleene != 2) <;> simp_all
    have hk2 : inp.treuepflichtAbuseKleene = 2 := by
      simp [bne_iff_ne] at hkle
      exact hkle
    simp [hv, hk2]
  · simp [hv]

end NormVM.WaterfallDE

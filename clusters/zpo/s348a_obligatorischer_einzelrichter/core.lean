import NormVM.DeonticCore

-- ZPO § 348a Abs. 1 Satz 1 (Übertragung auf den Einzelrichter durch die Zivilkammer): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS348a

open NormVM.DeonticCore

/-- Conditions of ZPO § 348a Abs. 1 Satz 1 Nr. 1 to 3 as Boolean facts about one case. -/
structure Section348aFacts where
  /-- Trigger: keine originäre Einzelrichterzuständigkeit nach § 348 Abs. 1 begründet. -/
  originarySingleJudgeAbsent : Bool
  /-- Nr. 1: die Sache weist keine besonderen Schwierigkeiten tatsächlicher oder rechtlicher Art auf. -/
  noSpecialDifficulties : Bool
  /-- Nr. 2: die Rechtssache hat keine grundsätzliche Bedeutung. -/
  noFundamentalSignificance : Bool
  /-- Nr. 3: nicht bereits im Haupttermin zur Hauptsache verhandelt, oder ein Vorbehalts-, Teil- oder Zwischenurteil ergangen. -/
  notMeritsHeardAtMainHearing : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no originary single-judge jurisdiction is absent;
    Holds only when every condition of Satz 1 holds; otherwise Negated. -/
def section348aVerdict (f : Section348aFacts) : StatutoryVerdict :=
  if f.originarySingleJudgeAbsent then
    (if f.noSpecialDifficulties && f.noFundamentalSignificance && f.notMeritsHeardAtMainHearing
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Originary single-judge jurisdiction is established: § 348a Abs. 1 is not engaged. -/
def factsSilent : Section348aFacts :=
  { originarySingleJudgeAbsent := false, noSpecialDifficulties := false,
    noFundamentalSignificance := false, notMeritsHeardAtMainHearing := false }

/-- No originary jurisdiction, all Satz 1 conditions met. -/
def factsHolds : Section348aFacts :=
  { originarySingleJudgeAbsent := true, noSpecialDifficulties := true,
    noFundamentalSignificance := true, notMeritsHeardAtMainHearing := true }

/-- Same as factsHolds, but the merits were already heard at the main hearing and no
    interim, partial or reservation judgment was issued. -/
def factsMeritsHeard : Section348aFacts :=
  { originarySingleJudgeAbsent := true, noSpecialDifficulties := true,
    noFundamentalSignificance := true, notMeritsHeardAtMainHearing := false }

/-- No originary jurisdiction, several conditions failing. -/
def factsMultiFail : Section348aFacts :=
  { originarySingleJudgeAbsent := true, noSpecialDifficulties := false,
    noFundamentalSignificance := false, notMeritsHeardAtMainHearing := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section348aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section348aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section348aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 3 condition from satisfied to unsatisfied turns Holds into Negated. -/
theorem boundary_witness :
    section348aVerdict factsHolds = StatutoryVerdict.holds ∧
    section348aVerdict factsMeritsHeard = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every Satz 1 condition. -/
theorem holds_requires_all_elements (f : Section348aFacts)
    (h : section348aVerdict f = StatutoryVerdict.holds) :
    f.originarySingleJudgeAbsent = true ∧ f.noSpecialDifficulties = true ∧
    f.noFundamentalSignificance = true ∧ f.notMeritsHeardAtMainHearing = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger_failure (f : Section348aFacts)
    (h : section348aVerdict f = StatutoryVerdict.silent) :
    f.originarySingleJudgeAbsent = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS348a

import NormVM.DeonticCore

-- VwGO § 21 Abs. 1 (Ausschluss vom Amt des ehrenamtlichen Richters): exclusion conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS21

open NormVM.DeonticCore

/-- Conditions of VwGO § 21 Abs. 1 as Boolean facts about one person. -/
structure Section21Facts where
  /-- Trigger: die Person soll für das Amt des ehrenamtlichen Richters in Betracht gezogen werden. -/
  candidateForHonoraryJudge : Bool
  /-- Nr. 1, erste Alternative: infolge Richterspruchs die Fähigkeit zur Bekleidung öffentlicher Ämter nicht besitzen. -/
  lacksCapacityByJudgment : Bool
  /-- Nr. 1, zweite Alternative: wegen einer vorsätzlichen Tat zu mehr als sechs Monaten Freiheitsstrafe verurteilt. -/
  intentionalSentenceOverSixMonths : Bool
  /-- Nr. 2: Anklage wegen einer Tat, die den Verlust der Fähigkeit zur Bekleidung öffentlicher Ämter zur Folge haben kann. -/
  indictedForOfficeLossOffence : Bool
  /-- Nr. 3: nicht das Wahlrecht zu den gesetzgebenden Körperschaften des Landes besitzen. -/
  lacksStateVotingRight : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not to be considered for the office;
    Holds when at least one exclusion ground of Abs. 1 is present;
    otherwise Negated. -/
def section21Verdict (f : Section21Facts) : StatutoryVerdict :=
  if f.candidateForHonoraryJudge then
    (if f.lacksCapacityByJudgment || f.intentionalSentenceOverSixMonths
        || f.indictedForOfficeLossOffence || f.lacksStateVotingRight
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Person not to be considered for the office: Abs. 1 is not engaged. -/
def factsSilent : Section21Facts :=
  { candidateForHonoraryJudge := false, lacksCapacityByJudgment := false,
    intentionalSentenceOverSixMonths := false, indictedForOfficeLossOffence := false,
    lacksStateVotingRight := false }

/-- Person to be considered, with only the Nr. 1 first alternative present. -/
def factsCapacity : Section21Facts :=
  { candidateForHonoraryJudge := true, lacksCapacityByJudgment := true,
    intentionalSentenceOverSixMonths := false, indictedForOfficeLossOffence := false,
    lacksStateVotingRight := false }

/-- Person to be considered, with no exclusion ground present. -/
def factsNoGround : Section21Facts :=
  { candidateForHonoraryJudge := true, lacksCapacityByJudgment := false,
    intentionalSentenceOverSixMonths := false, indictedForOfficeLossOffence := false,
    lacksStateVotingRight := false }

/-- Person to be considered, with all four exclusion grounds present. -/
def factsAllGrounds : Section21Facts :=
  { candidateForHonoraryJudge := true, lacksCapacityByJudgment := true,
    intentionalSentenceOverSixMonths := true, indictedForOfficeLossOffence := true,
    lacksStateVotingRight := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section21Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section21Verdict factsCapacity = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 first alternative from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    section21Verdict factsCapacity = StatutoryVerdict.holds ∧
    section21Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the four exclusion grounds. -/
theorem holds_requires_trigger_and_ground (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.holds) :
    f.candidateForHonoraryJudge = true ∧
    (f.lacksCapacityByJudgment = true ∨ f.intentionalSentenceOverSixMonths = true ∨
     f.indictedForOfficeLossOffence = true ∨ f.lacksStateVotingRight = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the person is not to be considered for the office. -/
theorem silent_requires_no_candidate (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.silent) :
    f.candidateForHonoraryJudge = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS21

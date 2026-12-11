import NormVM.DeonticCore

-- ZPO § 805 Abs. 1 Satz 1 (Widerspruch des Dritten gegen die Pfändung einer Sache): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS805

open NormVM.DeonticCore

/-- Conditions of ZPO § 805 Abs. 1 Satz 1 as Boolean facts about one seizure of a chattel. -/
structure Section805Facts where
  /-- Trigger: der Pfändung einer Sache. -/
  seizureOfChattel : Bool
  /-- Ein Dritter, der sich nicht im Besitz der Sache befindet. -/
  thirdPartyNotPossessor : Bool
  /-- Auf Grund eines Pfand- oder Vorzugsrechts. -/
  pfandOrVorzugsrecht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no chattel is seized;
    Holds only when the seizure concerns a chattel and both third-party conditions hold;
    otherwise Negated. -/
def section805Verdict (f : Section805Facts) : StatutoryVerdict :=
  if f.seizureOfChattel then
    (if f.thirdPartyNotPossessor && f.pfandOrVorzugsrecht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No chattel is seized: § 805 Abs. 1 is not engaged. -/
def factsSilent : Section805Facts :=
  { seizureOfChattel := false, thirdPartyNotPossessor := false, pfandOrVorzugsrecht := false }

/-- Seizure of a chattel, a third party not in possession, based on a Pfand- or Vorzugsrecht
    (all conditions met). -/
def factsHolds : Section805Facts :=
  { seizureOfChattel := true, thirdPartyNotPossessor := true, pfandOrVorzugsrecht := true }

/-- Same as factsHolds, but the third party's right does not rest on a Pfand- or Vorzugsrecht. -/
def factsNoPfand : Section805Facts :=
  { seizureOfChattel := true, thirdPartyNotPossessor := true, pfandOrVorzugsrecht := false }

/-- Seizure of a chattel, but the third party is in possession of the chattel and has no
    Pfand- or Vorzugsrecht. -/
def factsMultiFail : Section805Facts :=
  { seizureOfChattel := true, thirdPartyNotPossessor := false, pfandOrVorzugsrecht := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section805Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section805Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section805Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Pfand- or Vorzugsrecht condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section805Verdict factsHolds = StatutoryVerdict.holds ∧
    section805Verdict factsNoPfand = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section805Facts)
    (h : section805Verdict f = StatutoryVerdict.holds) :
    f.seizureOfChattel = true ∧ f.thirdPartyNotPossessor = true ∧
    f.pfandOrVorzugsrecht = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no chattel is seized. -/
theorem silent_requires_no_seizure (f : Section805Facts)
    (h : section805Verdict f = StatutoryVerdict.silent) :
    f.seizureOfChattel = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS805

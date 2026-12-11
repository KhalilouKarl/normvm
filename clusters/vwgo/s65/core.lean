import NormVM.DeonticCore

-- VwGO § 65 Abs. 3 Satz 1 (Beschränkung der Beiladung bei mehr als fünfzig Personen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS65

open NormVM.DeonticCore

/-- Conditions of VwGO § 65 Abs. 3 Satz 1 as facts about one joinder decision. -/
structure Section65Facts where
  /-- Trigger: nach Absatz 2 kommt die Beiladung in Betracht. -/
  joinderPara2InQuestion : Bool
  /-- Anzahl der Personen, deren Beiladung nach Absatz 2 in Betracht kommt. -/
  personsToJoin : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no joinder under Absatz 2 comes into consideration;
    Holds only when more than fifty persons are concerned; otherwise Negated. -/
def section65Verdict (f : Section65Facts) : StatutoryVerdict :=
  if f.joinderPara2InQuestion then
    (if f.personsToJoin > 50 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No joinder under Absatz 2 in question: § 65 Abs. 3 is not engaged. -/
def factsSilent : Section65Facts :=
  { joinderPara2InQuestion := false, personsToJoin := 0 }

/-- Joinder under Absatz 2 in question and more than fifty persons concerned. -/
def factsHolds : Section65Facts :=
  { joinderPara2InQuestion := true, personsToJoin := 51 }

/-- Joinder under Absatz 2 in question, fifty persons concerned (not more than fifty). -/
def factsFifty : Section65Facts :=
  { joinderPara2InQuestion := true, personsToJoin := 50 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section65Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section65Verdict factsFifty = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section65Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the count from 51 to 50 turns Holds into Negated. -/
theorem boundary_witness :
    section65Verdict factsHolds = StatutoryVerdict.holds ∧
    section65Verdict factsFifty = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and a count above fifty. -/
theorem holds_requires_all_elements (f : Section65Facts)
    (h : section65Verdict f = StatutoryVerdict.holds) :
    f.joinderPara2InQuestion = true ∧ f.personsToJoin > 50 := by
  cases f with
  | mk a n =>
    unfold section65Verdict at h
    split at h
    · rename_i ha
      split at h
      · rename_i hn
        exact ⟨ha, hn⟩
      · cases h
    · cases h

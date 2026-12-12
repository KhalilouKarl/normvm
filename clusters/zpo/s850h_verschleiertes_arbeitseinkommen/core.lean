import NormVM.DeonticCore

-- ZPO § 850h Abs. 2 Satz 1 (Vergütung für Dienste in einem ständigen Verhältnis): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS850h

open NormVM.DeonticCore

/-- Conditions of ZPO § 850h Abs. 2 Satz 1 as Boolean facts about one service relationship. -/
structure Section850hFacts where
  /-- Trigger: der Schuldner leistet einem Dritten in einem ständigen Verhältnis Arbeiten oder Dienste. -/
  standingRelationship : Bool
  /-- Die Arbeiten oder Dienste werden nach Art und Umfang üblicherweise vergütet. -/
  usuallyRemuneratedWork : Bool
  /-- Die Leistung erfolgt unentgeltlich oder gegen eine unverhältnismäßig geringe Vergütung. -/
  noOrDisproportionatelyLowPay : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no standing relationship is present (rule not engaged);
    Holds only when the work is usually remunerated and is given gratuitously or for a
    disproportionately low remuneration; otherwise Negated. -/
def section850hVerdict (f : Section850hFacts) : StatutoryVerdict :=
  if f.standingRelationship then
    (if f.usuallyRemuneratedWork && f.noOrDisproportionatelyLowPay
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No standing relationship: § 850h Abs. 2 is not engaged. -/
def factsSilent : Section850hFacts :=
  { standingRelationship := false, usuallyRemuneratedWork := false,
    noOrDisproportionatelyLowPay := false }

/-- Standing relationship, usually remunerated work, and gratuitous or disproportionately low pay. -/
def factsHolds : Section850hFacts :=
  { standingRelationship := true, usuallyRemuneratedWork := true,
    noOrDisproportionatelyLowPay := true }

/-- Standing relationship, but the work is not of a kind usually remunerated and the pay is not low. -/
def factsMultiFail : Section850hFacts :=
  { standingRelationship := true, usuallyRemuneratedWork := false,
    noOrDisproportionatelyLowPay := false }

/-- Same as factsHolds, but the remuneration is not gratuitous or disproportionately low. -/
def factsPayNotLow : Section850hFacts :=
  { standingRelationship := true, usuallyRemuneratedWork := true,
    noOrDisproportionatelyLowPay := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section850hVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section850hVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section850hVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the low-pay condition turns Holds into Negated. -/
theorem boundary_witness :
    section850hVerdict factsHolds = StatutoryVerdict.holds ∧
    section850hVerdict factsPayNotLow = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section850hFacts)
    (h : section850hVerdict f = StatutoryVerdict.holds) :
    f.standingRelationship = true ∧ f.usuallyRemuneratedWork = true ∧
    f.noOrDisproportionatelyLowPay = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no standing relationship is present. -/
theorem silent_requires_no_standing_relationship (f : Section850hFacts)
    (h : section850hVerdict f = StatutoryVerdict.silent) :
    f.standingRelationship = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS850h

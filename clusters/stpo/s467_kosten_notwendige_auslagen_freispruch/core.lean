import NormVM.DeonticCore

-- StPO § 467 Abs. 3 Satz 1 (Auslagen bei Selbstanzeige): formal definition of the three conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS467

open NormVM.DeonticCore

/-- The three conditions of StPO § 467 Abs. 3 Satz 1 as Boolean facts about one case. -/
structure Section467Facts where
  /-- E1: Angabe in einer Selbstanzeige. -/
  selbstanzeige : Bool
  /-- E2: vorgetäuscht, die zur Last gelegte Tat begangen zu haben. -/
  tatVorgetaeuscht : Bool
  /-- E3: Erhebung der öffentlichen Klage dadurch veranlasst. -/
  klageVeranlasst : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the charge was not caused by the accused (trigger false);
    Holds only when all three conditions hold; otherwise Negated. -/
def section467Verdict (f : Section467Facts) : StatutoryVerdict :=
  if f.klageVeranlasst then
    (if f.selbstanzeige && f.tatVorgetaeuscht then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No causation of the charge: § 467 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section467Facts :=
  { selbstanzeige := false, tatVorgetaeuscht := false, klageVeranlasst := false }

/-- Self-report without any pretence of having committed the offence (E2 fails). -/
def factsNoPretence : Section467Facts :=
  { selbstanzeige := true, tatVorgetaeuscht := false, klageVeranlasst := true }

/-- All three conditions hold. -/
def factsHolds : Section467Facts :=
  { selbstanzeige := true, tatVorgetaeuscht := true, klageVeranlasst := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section467Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the pretence is missing, so the exclusion does not apply. -/
theorem negated_witness : section467Verdict factsNoPretence = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions hold. -/
theorem holds_witness : section467Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E2 (tatVorgetaeuscht),
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.selbstanzeige = factsNoPretence.selbstanzeige ∧
    factsHolds.klageVeranlasst = factsNoPretence.klageVeranlasst ∧
    factsHolds.tatVorgetaeuscht = true ∧ factsNoPretence.tatVorgetaeuscht = false ∧
    section467Verdict factsHolds = StatutoryVerdict.holds ∧
    section467Verdict factsNoPretence = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition, including the pretence of having committed the offence. -/
theorem holds_requires_all_elements (f : Section467Facts)
    (h : section467Verdict f = StatutoryVerdict.holds) :
    f.selbstanzeige = true ∧ f.tatVorgetaeuscht = true ∧ f.klageVeranlasst = true := by
  cases f with
  | mk s t k =>
    cases s <;> cases t <;> cases k <;> revert h <;> decide

/-- Silent is reached only when the charge was not caused by the accused. -/
theorem silent_requires_no_causation (f : Section467Facts)
    (h : section467Verdict f = StatutoryVerdict.silent) :
    f.klageVeranlasst = false := by
  cases f with
  | mk s t k =>
    cases s <;> cases t <;> cases k <;> revert h <;> decide

end NormVM.Clusters.StpoS467

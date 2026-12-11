import NormVM.DeonticCore

-- FamGKG § 57 Abs. 2 Satz 1-2 (Beschwerde gegen die Entscheidung des Familiengerichts über die Erinnerung):
-- formal condition test for the appeal rule. Only Abs. 2 is modelled.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS57

open NormVM.DeonticCore

/-- The three condition elements of FamGKG § 57 Abs. 2 as facts about one case.
    The amount is stored in euro cents. -/
structure Famgkg57Facts where
  /-- Trigger: Gegen die Entscheidung des Familiengerichts über die Erinnerung. -/
  entscheidungFamiliengerichtErinnerung : Bool
  /-- Wert des Beschwerdegegenstands in Euro-Cent (Satz 1: übersteigt 300 Euro). -/
  beschwerdewertCents : Int
  /-- Zulassung der Beschwerde durch das Familiengericht im Beschluss (Satz 2). -/
  zulassungDurchFamiliengericht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the amount exceeds 30000 cents
    or the family court admits the appeal; otherwise Negated. -/
def famgkg57Verdict (f : Famgkg57Facts) : StatutoryVerdict :=
  if f.entscheidungFamiliengerichtErinnerung then
    (if decide (f.beschwerdewertCents > 30000) || f.zulassungDurchFamiliengericht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No family court decision on the Erinnerung: the rule is not engaged. -/
def factsSilent : Famgkg57Facts :=
  { entscheidungFamiliengerichtErinnerung := false, beschwerdewertCents := 0,
    zulassungDurchFamiliengericht := false }

/-- Decision present, amount exactly 300 Euro (not exceeding), no admission: not admissible. -/
def factsNegatedAtThreshold : Famgkg57Facts :=
  { entscheidungFamiliengerichtErinnerung := true, beschwerdewertCents := 30000,
    zulassungDurchFamiliengericht := false }

/-- Decision present, amount 300,01 Euro (exceeding), no admission: admissible. -/
def factsHoldsByAmount : Famgkg57Facts :=
  { entscheidungFamiliengerichtErinnerung := true, beschwerdewertCents := 30001,
    zulassungDurchFamiliengericht := false }

/-- Decision present, amount below the threshold, but admitted by the family court. -/
def factsHoldsByAdmission : Famgkg57Facts :=
  { entscheidungFamiliengerichtErinnerung := true, beschwerdewertCents := 0,
    zulassungDurchFamiliengericht := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg57Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: amount at the threshold, no admission. -/
theorem negated_witness : famgkg57Verdict factsNegatedAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: amount above the threshold. -/
theorem holds_witness : famgkg57Verdict factsHoldsByAmount = StatutoryVerdict.holds := by
  decide

/-- Second Holds witness: admission by the family court alone. -/
theorem holds_by_admission_witness :
    famgkg57Verdict factsHoldsByAdmission = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the amount 30001 against 30000 cents flips Holds to Negated. -/
theorem boundary_witness :
    famgkg57Verdict factsHoldsByAmount = StatutoryVerdict.holds ∧
    famgkg57Verdict { factsHoldsByAmount with beschwerdewertCents := 30000 } =
      StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger: without a family court decision on the Erinnerung the verdict is never Holds. -/
theorem holds_requires_trigger (f : Famgkg57Facts)
    (h : famgkg57Verdict f = StatutoryVerdict.holds) :
    f.entscheidungFamiliengerichtErinnerung = true := by
  unfold famgkg57Verdict at h
  split at h
  · assumption
  · exact absurd h (by decide)

end NormVM.Clusters.FamgkgS57

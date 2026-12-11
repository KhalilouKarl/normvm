import NormVM.DeonticCore

-- FamGKG § 59 Abs. 1 (Beschwerde gegen die Festsetzung des Verfahrenswerts): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS59

open NormVM.DeonticCore

/-- The four elements of FamGKG § 59 Abs. 1 as facts about one case. The amount is in euro cents. -/
structure Famgkg59Facts where
  /-- Trigger: Beschluss des Familiengerichts, durch den der Verfahrenswert festgesetzt worden ist. -/
  festsetzungsbeschlussFamiliengericht : Bool
  /-- Wert des Beschwerdegegenstands in Euro-Cent. -/
  beschwerdewertCents : Int
  /-- Das Familiengericht lässt die Beschwerde wegen grundsätzlicher Bedeutung zu. -/
  zulassungGrundsatz : Bool
  /-- Beschwerde innerhalb der Frist des § 55 Abs. 3 Satz 2 oder der Nachfrist eingelegt. -/
  fristgerechtEingelegt : Bool

/-- Three-valued verdict. Silent when the trigger is absent. Holds when the appeal value exceeds
    300 Euro (30000 cents) or the court grants leave for the appeal, and the appeal is timely. Otherwise Negated. -/
def famgkg59Verdict (f : Famgkg59Facts) : StatutoryVerdict :=
  if f.festsetzungsbeschlussFamiliengericht then
    (if (decide (30000 < f.beschwerdewertCents) || f.zulassungGrundsatz) && f.fristgerechtEingelegt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No fixing decision: the rule is not engaged. -/
def factsSilent : Famgkg59Facts :=
  { festsetzungsbeschlussFamiliengericht := false, beschwerdewertCents := 0,
    zulassungGrundsatz := false, fristgerechtEingelegt := false }

/-- Decision exists, value is 300 Euro (not exceeding), no admission, appeal timely: Negated. -/
def factsNoValueNoAdmission : Famgkg59Facts :=
  { festsetzungsbeschlussFamiliengericht := true, beschwerdewertCents := 30000,
    zulassungGrundsatz := false, fristgerechtEingelegt := true }

/-- Decision exists, value above 300 Euro, timely: all conditions met. -/
def factsHolds : Famgkg59Facts :=
  { festsetzungsbeschlussFamiliengericht := true, beschwerdewertCents := 50000,
    zulassungGrundsatz := false, fristgerechtEingelegt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg59Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the appeal value does not exceed 300 Euro and the court did not grant leave for it. -/
theorem negated_witness : famgkg59Verdict factsNoValueNoAdmission = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: value above 300 Euro, timely. -/
theorem holds_witness : famgkg59Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Threshold transition: at 30000 cents the verdict is Negated, at 30001 cents it is Holds
    (the threshold is strict, "übersteigt"). Only the amount differs. -/
theorem boundary_witness :
    famgkg59Verdict { factsNoValueNoAdmission with beschwerdewertCents := 30001 } = StatutoryVerdict.holds ∧
    famgkg59Verdict { factsNoValueNoAdmission with beschwerdewertCents := 30000 } = StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger and the timeliness condition. -/
theorem holds_requires_trigger_and_timeliness (f : Famgkg59Facts)
    (h : famgkg59Verdict f = StatutoryVerdict.holds) :
    f.festsetzungsbeschlussFamiliengericht = true ∧ f.fristgerechtEingelegt = true := by
  unfold famgkg59Verdict at h
  split at h
  · rename_i ht
    split at h
    · rename_i hc
      exact ⟨ht, ((Bool.and_eq_true _ _).mp hc).2⟩
    · cases h
  · cases h

end NormVM.Clusters.FamgkgS59

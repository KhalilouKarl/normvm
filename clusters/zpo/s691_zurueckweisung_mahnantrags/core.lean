import NormVM.DeonticCore

-- ZPO § 691 Abs. 2 (Wirkung der Zustellung des Mahnbescheids nach Zurückweisung des Antrags):
-- formal conditions only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS691

open NormVM.DeonticCore

/-- Conditions of ZPO § 691 Abs. 2 as Boolean facts about one Mahnverfahren. -/
structure Section691Facts where
  /-- Trigger: durch die Zustellung des Mahnbescheids wird eine Frist gewahrt, die Verjährung
      neu begonnen oder nach § 204 BGB gehemmt. -/
  serviceHasEffect : Bool
  /-- Innerhalb eines Monats seit der Zustellung der Zurückweisung ist Klage eingereicht. -/
  suitFiledWithinMonth : Bool
  /-- Die Klage wird demnächst zugestellt. -/
  suitServedDemnaechst : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the service of the Mahnbescheid has no such effect;
    Holds only when the suit was filed within one month and is served demnächst;
    otherwise Negated. -/
def section691Verdict (f : Section691Facts) : StatutoryVerdict :=
  if f.serviceHasEffect then
    (if f.suitFiledWithinMonth && f.suitServedDemnaechst
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Service has no effect on a period or limitation: § 691 Abs. 2 is not engaged. -/
def factsSilent : Section691Facts :=
  { serviceHasEffect := false, suitFiledWithinMonth := false, suitServedDemnaechst := false }

/-- Service has the effect, the suit is filed within one month and served demnächst. -/
def factsHolds : Section691Facts :=
  { serviceHasEffect := true, suitFiledWithinMonth := true, suitServedDemnaechst := true }

/-- Same as factsHolds, but the suit was not filed within one month. -/
def factsLate : Section691Facts :=
  { serviceHasEffect := true, suitFiledWithinMonth := false, suitServedDemnaechst := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section691Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: service has the effect, but no suit was filed in time and
    served demnächst. -/
theorem negated_witness :
    section691Verdict
      { serviceHasEffect := true, suitFiledWithinMonth := false, suitServedDemnaechst := false }
      = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section691Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-month filing from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section691Verdict factsHolds = StatutoryVerdict.holds ∧
    section691Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2. -/
theorem holds_requires_all_elements (f : Section691Facts)
    (h : section691Verdict f = StatutoryVerdict.holds) :
    f.serviceHasEffect = true ∧ f.suitFiledWithinMonth = true ∧
    f.suitServedDemnaechst = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the service of the Mahnbescheid has no such effect. -/
theorem silent_requires_no_effect (f : Section691Facts)
    (h : section691Verdict f = StatutoryVerdict.silent) :
    f.serviceHasEffect = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS691

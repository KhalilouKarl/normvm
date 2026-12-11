import NormVM.DeonticCore

-- VwVfG § 74a Abs. 1 (Plangenehmigung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS74a

open NormVM.DeonticCore

/-- Conditions of VwVfG § 74a Abs. 1 as Boolean facts about one planning matter. -/
structure Section74aFacts where
  /-- Trigger: anstelle eines Planfeststellungsbeschlusses kommt eine Plangenehmigung in Betracht. -/
  anstellePlanfeststellung : Bool
  /-- Nr. 1: Rechte anderer nicht oder nur unwesentlich beeinträchtigt, oder Einverständnis der Betroffenen. -/
  rechteUnberuehrtOderEinverstanden : Bool
  /-- Nr. 2: das Benehmen mit den Trägern öffentlicher Belange ist hergestellt. -/
  benehmenHergestellt : Bool
  /-- Nr. 3: keine andere Rechtsvorschrift schreibt eine Öffentlichkeitsbeteiligung vor, die den Anforderungen des § 73 entspricht. -/
  keineAndereOeffentlichkeitsbeteiligung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Planfeststellungsbeschluss is replaced;
    Holds only when every condition of Abs. 1 Nr. 1 to 3 holds;
    otherwise Negated. -/
def section74aVerdict (f : Section74aFacts) : StatutoryVerdict :=
  if f.anstellePlanfeststellung then
    (if f.rechteUnberuehrtOderEinverstanden && f.benehmenHergestellt
        && f.keineAndereOeffentlichkeitsbeteiligung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Plangenehmigung in place of a Planfeststellungsbeschluss: § 74a Abs. 1 is not engaged. -/
def factsSilent : Section74aFacts :=
  { anstellePlanfeststellung := false, rechteUnberuehrtOderEinverstanden := false,
    benehmenHergestellt := false, keineAndereOeffentlichkeitsbeteiligung := false }

/-- Plangenehmigung considered, all three conditions of Abs. 1 met. -/
def factsHolds : Section74aFacts :=
  { anstellePlanfeststellung := true, rechteUnberuehrtOderEinverstanden := true,
    benehmenHergestellt := true, keineAndereOeffentlichkeitsbeteiligung := true }

/-- Same as factsHolds, but another legal provision prescribes a public participation
    that meets the requirements of § 73 and § 73b. -/
def factsParticipationMandate : Section74aFacts :=
  { anstellePlanfeststellung := true, rechteUnberuehrtOderEinverstanden := true,
    benehmenHergestellt := true, keineAndereOeffentlichkeitsbeteiligung := false }

/-- Plangenehmigung considered with several conditions failing. -/
def factsMultiFail : Section74aFacts :=
  { anstellePlanfeststellung := true, rechteUnberuehrtOderEinverstanden := false,
    benehmenHergestellt := false, keineAndereOeffentlichkeitsbeteiligung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section74aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section74aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section74aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 3 condition from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section74aVerdict factsHolds = StatutoryVerdict.holds ∧
    section74aVerdict factsParticipationMandate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Nr. 1 to 3 and the trigger. -/
theorem holds_requires_all_elements (f : Section74aFacts)
    (h : section74aVerdict f = StatutoryVerdict.holds) :
    f.anstellePlanfeststellung = true ∧ f.rechteUnberuehrtOderEinverstanden = true ∧
    f.benehmenHergestellt = true ∧ f.keineAndereOeffentlichkeitsbeteiligung = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section74aFacts)
    (h : section74aVerdict f = StatutoryVerdict.silent) :
    f.anstellePlanfeststellung = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS74a

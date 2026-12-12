import NormVM.DeonticCore

-- ZPO § 586 Abs. 2 Satz 1 (Beginn der Klagefrist bei Anfechtungsgrund): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS586

open NormVM.DeonticCore

/-- Conditions of ZPO § 586 Abs. 2 Satz 1 as Boolean facts about one Klage. -/
structure Section586Facts where
  /-- Trigger: ein Anfechtungsgrund liegt vor (Abs. 2 Satz 1). -/
  anfechtungsgrundVorliegend : Bool
  /-- Die Partei hat von dem Anfechtungsgrund Kenntnis erhalten. -/
  parteiKenntnis : Bool
  /-- Rechtskraft des Urteils ist eingetreten. -/
  rechtskraftEingetreten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Anfechtungsgrund is present;
    Holds only when the Partei has knowledge and the Urteil is rechtskräftig;
    otherwise Negated. -/
def section586Verdict (f : Section586Facts) : StatutoryVerdict :=
  if f.anfechtungsgrundVorliegend then
    (if f.parteiKenntnis && f.rechtskraftEingetreten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Anfechtungsgrund: Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section586Facts :=
  { anfechtungsgrundVorliegend := false, parteiKenntnis := false,
    rechtskraftEingetreten := false }

/-- Anfechtungsgrund present, Kenntnis and Rechtskraft both present. -/
def factsHolds : Section586Facts :=
  { anfechtungsgrundVorliegend := true, parteiKenntnis := true,
    rechtskraftEingetreten := true }

/-- Anfechtungsgrund present, Kenntnis missing, Rechtskraft present. -/
def factsNoKenntnis : Section586Facts :=
  { anfechtungsgrundVorliegend := true, parteiKenntnis := false,
    rechtskraftEingetreten := true }

/-- Anfechtungsgrund present, Kenntnis present, Rechtskraft not yet eingetreten. -/
def factsNoRechtskraft : Section586Facts :=
  { anfechtungsgrundVorliegend := true, parteiKenntnis := true,
    rechtskraftEingetreten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section586Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section586Verdict factsNoKenntnis = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section586Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Rechtskraft from present to absent turns Holds into Negated
    (the Frist does not begin before eingetretener Rechtskraft). -/
theorem boundary_witness :
    section586Verdict factsHolds = StatutoryVerdict.holds ∧
    section586Verdict factsNoRechtskraft = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Anfechtungsgrund, the Partei's Kenntnis and the Rechtskraft. -/
theorem holds_requires_all_elements (f : Section586Facts)
    (h : section586Verdict f = StatutoryVerdict.holds) :
    f.anfechtungsgrundVorliegend = true ∧ f.parteiKenntnis = true ∧
    f.rechtskraftEingetreten = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Anfechtungsgrund is present. -/
theorem silent_requires_no_grund (f : Section586Facts)
    (h : section586Verdict f = StatutoryVerdict.silent) :
    f.anfechtungsgrundVorliegend = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS586

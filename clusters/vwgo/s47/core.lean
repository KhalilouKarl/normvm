import NormVM.DeonticCore

-- VwGO § 47 Abs. 2 Satz 1 (Antragsbefugnis im Normenkontrollverfahren).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS47

open NormVM.DeonticCore

/-- Five Boolean conditions of VwGO § 47 Abs. 2 Satz 1 about one application. -/
structure Section47Facts where
  /-- E1: Gegenstand ist eine Rechtsvorschrift im Sinne von Abs. 1. -/
  rechtsvorschriftNachAbs1 : Bool
  /-- E2: Antrag innerhalb eines Jahres nach Bekanntmachung der Rechtsvorschrift. -/
  innerhalbEinesJahres : Bool
  /-- E3: der Antragsteller ist eine Behörde. -/
  behoerde : Bool
  /-- E4: der Antragsteller ist eine natürliche oder juristische Person. -/
  natuerlichOderJuristischePerson : Bool
  /-- E5: der Antragsteller macht geltend, in seinen Rechten verletzt zu sein oder in absehbarer Zeit verletzt zu werden. -/
  rechtsverletzungGeltend : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict for VwGO § 47 Abs. 2 Satz 1.
    Silent when E1 fails; Holds when E1 and E2 hold and either E3 holds or
    both E4 and E5 hold; otherwise Negated. -/
def section47Verdict (f : Section47Facts) : StatutoryVerdict :=
  if f.rechtsvorschriftNachAbs1 then
    (if f.innerhalbEinesJahres &&
        (f.behoerde || (f.natuerlichOderJuristischePerson && f.rechtsverletzungGeltend))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Provision outside Abs. 1: § 47 Abs. 2 is not engaged. -/
def factsSilent : Section47Facts :=
  { rechtsvorschriftNachAbs1 := false, innerhalbEinesJahres := false, behoerde := false,
    natuerlichOderJuristischePerson := false, rechtsverletzungGeltend := false }

/-- Person without a claimed rights violation, filed in time (Negated). -/
def factsNoClaim : Section47Facts :=
  { rechtsvorschriftNachAbs1 := true, innerhalbEinesJahres := true, behoerde := false,
    natuerlichOderJuristischePerson := true, rechtsverletzungGeltend := false }

/-- Natural or legal person with a claimed rights violation, filed in time (Holds). -/
def factsHolds : Section47Facts :=
  { rechtsvorschriftNachAbs1 := true, innerhalbEinesJahres := true, behoerde := false,
    natuerlichOderJuristischePerson := true, rechtsverletzungGeltend := true }

/-- Same person as factsHolds, but filed after the one-year period (Negated). -/
def factsLate : Section47Facts :=
  { rechtsvorschriftNachAbs1 := true, innerhalbEinesJahres := false, behoerde := false,
    natuerlichOderJuristischePerson := true, rechtsverletzungGeltend := true }

/-- Authority applicant filed in time, without any claimed rights violation (Holds). -/
def factsAuthority : Section47Facts :=
  { rechtsvorschriftNachAbs1 := true, innerhalbEinesJahres := true, behoerde := true,
    natuerlichOderJuristischePerson := false, rechtsverletzungGeltend := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a person without a claimed rights violation. -/
theorem negated_witness : section47Verdict factsNoClaim = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a person with a claimed rights violation, filed in time. -/
theorem holds_witness : section47Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Authority witness: Holds without a claimed rights violation. -/
theorem authority_holds_witness : section47Verdict factsAuthority = StatutoryVerdict.holds := by
  decide

/-- Boundary at the one-year period: factsHolds and factsLate differ only in
    E2 (innerhalbEinesJahres), and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    section47Verdict factsHolds = StatutoryVerdict.holds ∧
    section47Verdict factsLate = StatutoryVerdict.negated ∧
    factsLate.innerhalbEinesJahres = false ∧
    factsHolds.innerhalbEinesJahres = true := by
  decide

/-- Holds forces E1 (a provision under Abs. 1) and E2 (filing within one year). -/
theorem holds_requires_trigger_and_timeliness (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.rechtsvorschriftNachAbs1 = true ∧ f.innerhalbEinesJahres = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Holds requires standing: E3 (authority), or E4 together with E5 (person with claimed violation). -/
theorem holds_requires_standing (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.behoerde = true ∨
      (f.natuerlichOderJuristischePerson = true ∧ f.rechtsverletzungGeltend = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS47

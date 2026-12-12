import NormVM.DeonticCore

-- VwGO § 24 Abs. 5 (Aufhebung einer Entscheidung auf Antrag des ehrenamtlichen Richters): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS24

open NormVM.DeonticCore

/-- Conditions of VwGO § 24 Abs. 5 as Boolean facts about one request. -/
structure Section24Facts where
  /-- Trigger: auf Antrag des ehrenamtlichen Richters. -/
  antragDesEhrenamtlichenRichters : Bool
  /-- Anklage nach § 21 Nr. 2 war erhoben. -/
  anklageNach21Nr2Erhoben : Bool
  /-- Der Angeschuldigte ist rechtskräftig außer Verfolgung gesetzt oder freigesprochen worden. -/
  rechtskraeftigAusserVerfolgungOderFreigesprochen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no request of the honorary judge is made;
    Holds only when the request is made and both conditions hold;
    otherwise Negated. -/
def section24Verdict (f : Section24Facts) : StatutoryVerdict :=
  if f.antragDesEhrenamtlichenRichters then
    (if f.anklageNach21Nr2Erhoben && f.rechtskraeftigAusserVerfolgungOderFreigesprochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No request of the honorary judge: § 24 Abs. 5 is not engaged. -/
def factsSilent : Section24Facts :=
  { antragDesEhrenamtlichenRichters := false, anklageNach21Nr2Erhoben := false,
    rechtskraeftigAusserVerfolgungOderFreigesprochen := false }

/-- Request made, indictment filed, and the accused finally discontinued or acquitted. -/
def factsHolds : Section24Facts :=
  { antragDesEhrenamtlichenRichters := true, anklageNach21Nr2Erhoben := true,
    rechtskraeftigAusserVerfolgungOderFreigesprochen := true }

/-- Same as factsHolds, but no indictment under § 21 Nr. 2 was filed. -/
def factsNoIndictment : Section24Facts :=
  { antragDesEhrenamtlichenRichters := true, anklageNach21Nr2Erhoben := false,
    rechtskraeftigAusserVerfolgungOderFreigesprochen := true }

/-- Request made, but neither condition is met. -/
def factsMultiFail : Section24Facts :=
  { antragDesEhrenamtlichenRichters := true, anklageNach21Nr2Erhoben := false,
    rechtskraeftigAusserVerfolgungOderFreigesprochen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section24Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section24Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section24Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the indictment condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section24Verdict factsHolds = StatutoryVerdict.holds ∧
    section24Verdict factsNoIndictment = StatutoryVerdict.negated := by
  decide

/-- Holds forces the request of the honorary judge and both conditions of Abs. 5. -/
theorem holds_requires_all_elements (f : Section24Facts)
    (h : section24Verdict f = StatutoryVerdict.holds) :
    f.antragDesEhrenamtlichenRichters = true ∧ f.anklageNach21Nr2Erhoben = true ∧
    f.rechtskraeftigAusserVerfolgungOderFreigesprochen = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no request of the honorary judge is made. -/
theorem silent_requires_no_request (f : Section24Facts)
    (h : section24Verdict f = StatutoryVerdict.silent) :
    f.antragDesEhrenamtlichenRichters = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS24

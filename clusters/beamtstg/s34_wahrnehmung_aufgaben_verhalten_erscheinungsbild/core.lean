import NormVM.DeonticCore

-- BeamtStG § 34 Abs. 2 Satz 6 (Verhüllung des Gesichts im Dienst): formal condition set.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeamtstgS34

open NormVM.DeonticCore

/-- The four conditions of BeamtStG § 34 Abs. 2 Satz 6 as Boolean facts about one case. -/
structure Section34Facts where
  /-- Trigger: Verhüllung des Gesichts. -/
  faceCovered : Bool
  /-- Ausübung des Dienstes oder Tätigkeit mit unmittelbarem Dienstbezug. -/
  serviceContext : Bool
  /-- Dienstliche Gründe erfordern die Verhüllung. -/
  dienstlicherGrund : Bool
  /-- Gesundheitliche Gründe erfordern die Verhüllung. -/
  gesundheitlicherGrund : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no face covering is present;
    Holds when the covering occurs in the service context and neither reason applies;
    otherwise Negated. -/
def section34Verdict (f : Section34Facts) : StatutoryVerdict :=
  if f.faceCovered then
    (if f.serviceContext && !f.dienstlicherGrund && !f.gesundheitlicherGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No face covering at all: the sentence is not engaged. -/
def factsSilent : Section34Facts :=
  { faceCovered := false, serviceContext := false, dienstlicherGrund := false,
    gesundheitlicherGrund := false }

/-- Covering in the service context with no justifying reason (all conditions met). -/
def factsProhibited : Section34Facts :=
  { faceCovered := true, serviceContext := true, dienstlicherGrund := false,
    gesundheitlicherGrund := false }

/-- Covering outside the service context (no Dienstbezug). -/
def factsOutsideService : Section34Facts :=
  { faceCovered := true, serviceContext := false, dienstlicherGrund := false,
    gesundheitlicherGrund := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section34Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: covering outside the service context. -/
theorem negated_witness : section34Verdict factsOutsideService = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: covering in the service context without a justifying reason. -/
theorem holds_witness : section34Verdict factsProhibited = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the service context from true to false
    moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    section34Verdict factsProhibited = StatutoryVerdict.holds ∧
    section34Verdict factsOutsideService = StatutoryVerdict.negated ∧
    factsProhibited.serviceContext = true ∧ factsOutsideService.serviceContext = false ∧
    factsProhibited.faceCovered = factsOutsideService.faceCovered ∧
    factsProhibited.dienstlicherGrund = factsOutsideService.dienstlicherGrund ∧
    factsProhibited.gesundheitlicherGrund = factsOutsideService.gesundheitlicherGrund := by
  decide

/-- Holds forces every condition: face covering, service context, and no justifying reason. -/
theorem holds_requires_all_conditions (f : Section34Facts)
    (h : section34Verdict f = StatutoryVerdict.holds) :
    f.faceCovered = true ∧ f.serviceContext = true ∧
    f.dienstlicherGrund = false ∧ f.gesundheitlicherGrund = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no face covering is present. -/
theorem silent_requires_no_covering (f : Section34Facts)
    (h : section34Verdict f = StatutoryVerdict.silent) :
    f.faceCovered = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BeamtstgS34

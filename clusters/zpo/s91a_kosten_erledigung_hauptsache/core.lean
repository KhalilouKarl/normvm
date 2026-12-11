import NormVM.DeonticCore

-- ZPO § 91a Abs. 1 (Kosten bei Erledigung der Hauptsache): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS91a

open NormVM.DeonticCore

/-- Conditions of ZPO § 91a Abs. 1 Satz 1 and Satz 2 as Boolean facts about one settlement. -/
structure Section91aFacts where
  /-- Trigger: der Rechtsstreit in der Hauptsache ist für erledigt erklärt. -/
  erledigungErklaert : Bool
  /-- Satz 1: die Parteien haben die Erledigung erklärt (beide Parteien). -/
  beideParteienErklaeren : Bool
  /-- Satz 1: Erklärung in der mündlichen Verhandlung, durch Schriftsatz oder zu Protokoll der Geschäftsstelle. -/
  erklaerungFormZulaessig : Bool
  /-- Satz 2: kein fristgerechter Widerspruch des Beklagten (Notfrist von zwei Wochen). -/
  keinFristgerechterWiderspruch : Bool
  /-- Satz 2: der Beklagte wurde zuvor auf diese Folge hingewiesen. -/
  beklagterZuvorHingewiesen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the main matter is not declared settled;
    Holds when the declaration is present and either Satz 1 (both parties, valid form)
    or Satz 2 (no timely objection after prior notice) is met; otherwise Negated. -/
def section91aVerdict (f : Section91aFacts) : StatutoryVerdict :=
  if f.erledigungErklaert then
    (if (f.beideParteienErklaeren && f.erklaerungFormZulaessig)
        || (f.keinFristgerechterWiderspruch && f.beklagterZuvorHingewiesen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No declaration of settlement: § 91a Abs. 1 is not engaged. -/
def factsSilent : Section91aFacts :=
  { erledigungErklaert := false, beideParteienErklaeren := false, erklaerungFormZulaessig := false,
    keinFristgerechterWiderspruch := false, beklagterZuvorHingewiesen := false }

/-- Satz 1 path: both parties declared, in a permitted form. -/
def factsHoldsSatz1 : Section91aFacts :=
  { erledigungErklaert := true, beideParteienErklaeren := true, erklaerungFormZulaessig := true,
    keinFristgerechterWiderspruch := false, beklagterZuvorHingewiesen := false }

/-- Satz 2 path: plaintiff declared, no timely objection, defendant was instructed beforehand. -/
def factsHoldsSatz2 : Section91aFacts :=
  { erledigungErklaert := true, beideParteienErklaeren := false, erklaerungFormZulaessig := false,
    keinFristgerechterWiderspruch := true, beklagterZuvorHingewiesen := true }

/-- Declaration made, but neither alternative is met. -/
def factsMultiFail : Section91aFacts :=
  { erledigungErklaert := true, beideParteienErklaeren := false, erklaerungFormZulaessig := false,
    keinFristgerechterWiderspruch := false, beklagterZuvorHingewiesen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section91aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section91aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness (Satz 1 path). -/
theorem holds_witness : section91aVerdict factsHoldsSatz1 = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 1 form element from permitted to not permitted turns Holds
    into Negated (the Satz 2 path is not met in that vector). -/
theorem boundary_witness :
    section91aVerdict factsHoldsSatz1 = StatutoryVerdict.holds ∧
    section91aVerdict { factsHoldsSatz1 with erklaerungFormZulaessig := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger: without a declaration of settlement the verdict is never Holds. -/
theorem holds_requires_trigger (f : Section91aFacts)
    (h : section91aVerdict f = StatutoryVerdict.holds) :
    f.erledigungErklaert = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Holds requires one complete alternative: Satz 1 (both parties, permitted form) or
    Satz 2 (no timely objection and prior notice). -/
theorem holds_requires_path (f : Section91aFacts)
    (h : section91aVerdict f = StatutoryVerdict.holds) :
    (f.beideParteienErklaeren = true ∧ f.erklaerungFormZulaessig = true) ∨
    (f.keinFristgerechterWiderspruch = true ∧ f.beklagterZuvorHingewiesen = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_declaration (f : Section91aFacts)
    (h : section91aVerdict f = StatutoryVerdict.silent) :
    f.erledigungErklaert = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.ZpoS91a

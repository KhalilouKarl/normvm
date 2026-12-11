import NormVM.DeonticCore

-- Public verified interface for the JGG § 21 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS21.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s21_strafaussetzung"
def statutoryCitation : String := "JGG § 21 Abs. 1 Satz 1"

/-- Verdict from the three JGG § 21 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (verurteilungJugendstrafe strafeHoechstensEinJahr prognoseRechtschaffenerLebenswandel : Bool) :
    StatutoryVerdict :=
  if verurteilungJugendstrafe then
    (if strafeHoechstensEinJahr && prognoseRechtschaffenerLebenswandel
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JggS21.Export

# BEEG § 21 — Befristete Arbeitsverträge

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beeg, § 21, 81341, 83517, 4b4f14b75f9b03433133aa4fc348f1ae753aeb5f92c3fbc44a8b8c857f2bad55) -->
```xml-slice
<Content><P>(1) Ein sachlicher Grund, der die Befristung eines Arbeitsverhältnisses rechtfertigt, liegt vor, wenn ein Arbeitnehmer oder eine Arbeitnehmerin zur Vertretung eines anderen Arbeitnehmers oder einer anderen Arbeitnehmerin für die Dauer eines Beschäftigungsverbotes nach dem Mutterschutzgesetz, einer Elternzeit, einer auf Tarifvertrag, Betriebsvereinbarung oder einzelvertraglicher Vereinbarung beruhenden Arbeitsfreistellung zur Betreuung eines Kindes oder für diese Zeiten zusammen oder für Teile davon eingestellt wird.</P><P>(2) Über die Dauer der Vertretung nach Absatz 1 hinaus ist die Befristung für notwendige Zeiten einer Einarbeitung zulässig.</P><P>(3) Die Dauer der Befristung des Arbeitsvertrags muss kalendermäßig bestimmt oder bestimmbar oder den in den Absätzen 1 und 2 genannten Zwecken zu entnehmen sein.</P><P>(4) Der Arbeitgeber kann den befristeten Arbeitsvertrag unter Einhaltung einer Frist von mindestens drei Wochen, jedoch frühestens zum Ende der Elternzeit, kündigen, wenn die Elternzeit ohne Zustimmung des Arbeitgebers vorzeitig endet und der Arbeitnehmer oder die Arbeitnehmerin die vorzeitige Beendigung der Elternzeit mitgeteilt hat. Satz 1 gilt entsprechend, wenn der Arbeitgeber die vorzeitige Beendigung der Elternzeit in den Fällen des § 16 Absatz 3 Satz 2 nicht ablehnen darf.</P><P>(5) Das Kündigungsschutzgesetz ist im Falle des Absatzes 4 nicht anzuwenden.</P><P>(6) Absatz 4 gilt nicht, soweit seine Anwendung vertraglich ausgeschlossen ist.</P><P>(7) Wird im Rahmen arbeitsrechtlicher Gesetze oder Verordnungen auf die Zahl der beschäftigten Arbeitnehmer und Arbeitnehmerinnen abgestellt, so sind bei der Ermittlung dieser Zahl Arbeitnehmer und Arbeitnehmerinnen, die sich in der Elternzeit befinden oder zur Betreuung eines Kindes freigestellt sind, nicht mitzuzählen, solange für sie aufgrund von Absatz 1 ein Vertreter oder eine Vertreterin eingestellt ist. Dies gilt nicht, wenn der Vertreter oder die Vertreterin nicht mitzuzählen ist. Die Sätze 1 und 2 gelten entsprechend, wenn im Rahmen arbeitsrechtlicher Gesetze oder Verordnungen auf die Zahl der Arbeitsplätze abgestellt wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 1** (sachlicher Grund für die Befristung bei Vertretung). It is a single sentence whose conditions are the three elements below. The consequence (`Ein sachlicher Grund … liegt vor`) is not an input element; `Holds` means that the conditions of Abs. 1 are met.

Out of scope: Abs. 2 (Einarbeitung), Abs. 3 (Bestimmbarkeit der Dauer), Abs. 4 to 6 (Kündigung bei vorzeitig endender Elternzeit), Abs. 7 (Zählung der Arbeitnehmer). Abs. 3 and Abs. 2 refer back to the Vertretung of Abs. 1 and are not modelled as conditions of Abs. 1.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `replacement_hire` (trigger) | BOOL | `zur Vertretung eines anderen Arbeitnehmers oder einer anderen Arbeitnehmerin … eingestellt wird` | `replacementHire` |
| `absence_cause_listed` | BOOL | `eines Beschäftigungsverbotes nach dem Mutterschutzgesetz, einer Elternzeit, einer auf Tarifvertrag, Betriebsvereinbarung oder einzelvertraglicher Vereinbarung beruhenden Arbeitsfreistellung zur Betreuung eines Kindes` | `absenceCauseListed` |
| `hire_covers_absence` | BOOL | `für die Dauer … für diese Zeiten zusammen oder für Teile davon` | `hireCoversAbsence` |

The three listed causes of `absence_cause_listed` are alternatives of one element: a Mutterschutz ban, parental leave, or a release to care for a child based on a collective agreement, a works agreement or an individual contract. The element is true if the replaced absence falls under one of them.

No element is an integer: the slice states no amount, day count or period in numbers for Abs. 1. The durations are expressed only by reference to the replaced absence, so they are modelled as the Boolean `hire_covers_absence`.

## Verdict rule

- **`Holds`:** `replacement_hire`, `absence_cause_listed` and `hire_covers_absence` all hold (`holds` = `all` of the three elements).
- **`Negated`:** `replacement_hire` holds, but `absence_cause_listed` or `hire_covers_absence` fails.
- **`Silent`:** `replacement_hire` fails. The hire is not a Vertretung, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.BeegS21`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same replacement hire with a listed absence cause and matching duration, `Holds`, versus the same hire with a non-matching duration, `Negated`. Only `hire_covers_absence` differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_replacement`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitgeber.json` (Arbeitgeber) and `seats/arbeitnehmer.json` (Arbeitnehmer). Each seat question covers all three listed causes of `absence_cause_listed`. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (cause not listed, duration not covered, both failing), `Silent` (trigger false, with and without the other conditions), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model whether a replaced person's absence actually occurred, whether a fixed term is otherwise lawful, the duration limits in other provisions, or the consequences of Abs. 2 to 7.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

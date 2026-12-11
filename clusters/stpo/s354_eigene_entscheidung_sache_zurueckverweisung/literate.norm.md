# StPO § 354 — Eigene Entscheidung in der Sache; Zurückverweisung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 354, 754949, 756818, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Erfolgt die Aufhebung des Urteils nur wegen Gesetzesverletzung bei Anwendung des Gesetzes auf die dem Urteil zugrunde liegenden Feststellungen, so hat das Revisionsgericht in der Sache selbst zu entscheiden, sofern ohne weitere tatsächliche Erörterungen nur auf Freisprechung oder auf Einstellung oder auf eine absolut bestimmte Strafe zu erkennen ist oder das Revisionsgericht in Übereinstimmung mit dem Antrag der Staatsanwaltschaft die gesetzlich niedrigste Strafe oder das Absehen von Strafe für angemessen erachtet.</P><P>(1a) Wegen einer Gesetzesverletzung nur bei Zumessung der Rechtsfolgen kann das Revisionsgericht von der Aufhebung des angefochtenen Urteils absehen, sofern die verhängte Rechtsfolge angemessen ist. Auf Antrag der Staatsanwaltschaft kann es die Rechtsfolgen angemessen herabsetzen.</P><P>(1b) Hebt das Revisionsgericht das Urteil nur wegen Gesetzesverletzung bei Bildung einer Gesamtstrafe (§§ 53, 54, 55 des Strafgesetzbuches) auf, kann dies mit der Maßgabe geschehen, dass eine nachträgliche gerichtliche Entscheidung über die Gesamtstrafe nach den §§ 460, 462 zu treffen ist. Entscheidet das Revisionsgericht nach Absatz 1 oder Absatz 1a hinsichtlich einer Einzelstrafe selbst, gilt Satz 1 entsprechend. Die Absätze 1 und 1a bleiben im Übrigen unberührt.</P><P>(2) In anderen Fällen ist die Sache an eine andere Abteilung oder Kammer des Gerichtes, dessen Urteil aufgehoben wird, oder an ein zu demselben Land gehörendes anderes Gericht gleicher Ordnung zurückzuverweisen. In Verfahren, in denen ein Oberlandesgericht im ersten Rechtszug entschieden hat, ist die Sache an einen anderen Senat dieses Gerichts zurückzuverweisen.</P><P>(3) Die Zurückverweisung kann an ein Gericht niederer Ordnung erfolgen, wenn die noch in Frage kommende strafbare Handlung zu dessen Zuständigkeit gehört.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 354 Abs. 1 only**. Subsections (1a), (1b), (2) and (3) are out of scope and are not encoded here.

| Element id | Statutory words (Abs. 1, slice above) | Kind |
|---|---|---|
| `quashed_for_law_violation_only` (trigger) | „Erfolgt die Aufhebung des Urteils nur wegen Gesetzesverletzung bei Anwendung des Gesetzes auf die dem Urteil zugrunde liegenden Feststellungen" | BOOL |
| `no_further_factual_discussion` | „ohne weitere tatsächliche Erörterungen" | BOOL |
| `outcome_acquittal_discontinuance_or_fixed_penalty` | „nur auf Freisprechung oder auf Einstellung oder auf eine absolut bestimmte Strafe zu erkennen ist" | BOOL |
| `prosecution_motion_lowest_or_no_penalty` | „das Revisionsgericht in Übereinstimmung mit dem Antrag der Staatsanwaltschaft die gesetzlich niedrigste Strafe oder das Absehen von Strafe für angemessen erachtet" | BOOL |

The slice states no numbers in Abs. 1, so every element is BOOL and no integer thresholds are used.

## Verdict rule

- **trigger:** `quashed_for_law_violation_only`. If false, the verdict is **Silent** (§ 354 Abs. 1 is not engaged).
- **holds:** `quashed_for_law_violation_only` AND ( (`no_further_factual_discussion` AND `outcome_acquittal_discontinuance_or_fixed_penalty`) OR `prosecution_motion_lowest_or_no_penalty` ). If the trigger holds and this combination holds, the verdict is **Holds**.
- Otherwise (trigger true, holds false), the verdict is **Negated**.

The slice's sentence structure gives two routes after „sofern": (A) no further factual discussion and a decision limited to acquittal, discontinuance or an absolutely fixed penalty; (B) the prosecution motion together with the court's view that the lowest statutory penalty or no punishment is appropriate. The model treats these as alternatives.

## Element-level alternatives

- `outcome_acquittal_discontinuance_or_fixed_penalty` lists three outcomes: Freisprechung, Einstellung, absolut bestimmte Strafe. The seat questions cover each.
- `prosecution_motion_lowest_or_no_penalty` lists two outcomes: die gesetzlich niedrigste Strafe, Absehen von Strafe. Both are covered by the seat questions.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StpoS354`, imports `NormVM.DeonticCore`):
- `silent_witness`: trigger absent, Silent.
- `negated_witness`: trigger present, further factual discussion needed, no motion route, Negated.
- `holds_witness` (route A) and `holds_motion_witness` (route B), both Holds.
- `boundary_witness`: the route-A Holds vector with `no_further_factual_discussion` flipped to false gives Negated.
- `holds_requires_trigger` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Mirror seats and test cases

- `seats/staatsanwaltschaft.json` (party: Staatsanwaltschaft) and `seats/angeklagte.json` (party: accused person) map the same four core fields under their own wording.
- `tests/mirror_cases.json` holds eight cases: three Holds (two routes and both at once), two Silent (trigger off), and three Negated, including an isolated flip of each element from a Holds vector.

## Scope and limits

- Only § 354 Abs. 1 is modelled. Abs. 1a (Rechtsfolgenzumessung, Absehen von Aufhebung, Herabsetzung auf Antrag), Abs. 1b (Gesamtstrafe, Verweis auf §§ 460, 462), Abs. 2 (Zurückverweisung an eine andere Abteilung oder Kammer) and Abs. 3 (Zurückverweisung an ein Gericht niederer Ordnung) are out of scope.
- The consequence „hat das Revisionsgericht in der Sache selbst zu entscheiden" is not an element. Holds means only that the condition set of Abs. 1 is met.
- The notion of „ohne weitere tatsächliche Erörterungen" is treated as a Boolean input and is not interpreted here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

# BGB § 622 — Kündigungsfristen bei Arbeitsverhältnissen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 622, 940772, 943731, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Das Arbeitsverhältnis eines Arbeiters oder eines Angestellten (Arbeitnehmers) kann mit einer Frist von vier Wochen zum Fünfzehnten oder zum Ende eines Kalendermonats gekündigt werden.</P><P>(2) Für eine Kündigung durch den Arbeitgeber beträgt die Kündigungsfrist, wenn das Arbeitsverhältnis in dem Betrieb oder Unternehmen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zwei Jahre bestanden hat, einen Monat zum Ende eines Kalendermonats,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">fünf Jahre bestanden hat, zwei Monate zum Ende eines Kalendermonats,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">acht Jahre bestanden hat, drei Monate zum Ende eines Kalendermonats,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">zehn Jahre bestanden hat, vier Monate zum Ende eines Kalendermonats,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">zwölf Jahre bestanden hat, fünf Monate zum Ende eines Kalendermonats,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">15 Jahre bestanden hat, sechs Monate zum Ende eines Kalendermonats,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">20 Jahre bestanden hat, sieben Monate zum Ende eines Kalendermonats.</LA></DD></DL></P><P>(3) Während einer vereinbarten Probezeit, längstens für die Dauer von sechs Monaten, kann das Arbeitsverhältnis mit einer Frist von zwei Wochen gekündigt werden.</P><P>(4) Von den Absätzen 1 bis 3 abweichende Regelungen können durch Tarifvertrag vereinbart werden. Im Geltungsbereich eines solchen Tarifvertrags gelten die abweichenden tarifvertraglichen Bestimmungen zwischen nicht tarifgebundenen Arbeitgebern und Arbeitnehmern, wenn ihre Anwendung zwischen ihnen vereinbart ist.</P><P>(5) Einzelvertraglich kann eine kürzere als die in Absatz 1 genannte Kündigungsfrist nur vereinbart werden, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn ein Arbeitnehmer zur vorübergehenden Aushilfe eingestellt ist; dies gilt nicht, wenn das Arbeitsverhältnis über die Zeit von drei Monaten hinaus fortgesetzt wird;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn der Arbeitgeber in der Regel nicht mehr als 20 Arbeitnehmer ausschließlich der zu ihrer Berufsbildung Beschäftigten beschäftigt und die Kündigungsfrist vier Wochen nicht unterschreitet.</LA></DD></DL>Bei der Feststellung der Zahl der beschäftigten Arbeitnehmer sind teilzeitbeschäftigte Arbeitnehmer mit einer regelmäßigen wöchentlichen Arbeitszeit von nicht mehr als 20 Stunden mit 0,5 und nicht mehr als 30 Stunden mit 0,75 zu berücksichtigen. Die einzelvertragliche Vereinbarung längerer als der in den Absätzen 1 bis 3 genannten Kündigungsfristen bleibt hiervon unberührt.</P><P>(6) Für die Kündigung des Arbeitsverhältnisses durch den Arbeitnehmer darf keine längere Frist vereinbart werden als für die Kündigung durch den Arbeitgeber.</P></Content>
```

## Modelled subsection

This cluster models **§ 622 Abs. 5 Satz 1 and 2**: an individual contract may shorten the notice period below that of Abs. 1 only for a temporary aide (unless continued beyond three months) or in a business with normally no more than 20 employees (part-timers weighted 0.5 or 0.75 under Satz 2) with a notice period of at least four weeks. Longer periods (Satz 3) are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("kann eine kürzere als die in Absatz 1 genannte Kündigungsfrist nur vereinbart werden") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `kuerzere_frist_vereinbart` (trigger) | BOOL | "Einzelvertraglich kann eine kürzere als die in Absatz 1 genannte Kündigungsfrist" | A shorter period than that of Abs. 1 is agreed individually. If false the verdict is `Silent`. |
| `aushilfe` | BOOL | "wenn ein Arbeitnehmer zur vorübergehenden Aushilfe eingestellt ist" | Nr. 1: the employee is hired for temporary assistance. |
| `fortgesetzt_ueber_drei_monate` | BOOL | "dies gilt nicht, wenn das Arbeitsverhältnis über die Zeit von drei Monaten hinaus fortgesetzt wird" | Nr. 1 exception: if true the aide alternative does not apply. |
| `arbeitnehmer_gewichtet_x100` | ENUM (0 to 10000000) | "in der Regel nicht mehr als 20 Arbeitnehmer ausschließlich der zu ihrer Berufsbildung Beschäftigten" | Headcount ×100: part-timers with no more than 20 hours a week count 50, with no more than 30 hours 75, others 100 (Satz 2). ENUM is used as a counter (workaround). Threshold `le 2000`. |
| `frist_tage` | DAYS (0 to 3650) | "die Kündigungsfrist vier Wochen nicht unterschreitet" | Agreed notice period in days; four weeks = 28 days (threshold `ge 28`). |

## Verdict rule

- **`Silent`:** the trigger `kuerzere_frist_vereinbart` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and ((`aushilfe` and not `fortgesetzt_ueber_drei_monate`) or (`arbeitnehmer_gewichtet_x100` ≤ 2000 and `frist_tage` ≥ 28)) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `frist_tage` from 28 to 27, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 21 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/arbeitgeber.json` (Employer) and `seats/arbeitnehmer.json` (Employee) map the same 5 core fields.

## Scope limits

- Abs. 5 Satz 1 and the weighting of Satz 2 are modelled; Satz 3 is out of scope.
- The weighted headcount is entered ×100 so that 0.5 and 0.75 are whole numbers.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

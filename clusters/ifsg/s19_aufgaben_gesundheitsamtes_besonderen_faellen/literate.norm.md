# IfSG § 19 — Aufgaben des Gesundheitsamtes in besonderen Fällen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 19, 155839, 157463, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Das Gesundheitsamt bietet bezüglich sexuell übertragbarer Krankheiten und Tuberkulose Beratung und Untersuchung an oder stellt diese in Zusammenarbeit mit anderen medizinischen Einrichtungen sicher. In Bezug auf andere übertragbare Krankheiten kann das Gesundheitsamt Beratung und Untersuchung anbieten oder diese in Zusammenarbeit mit anderen medizinischen Einrichtungen sicherstellen. Die Beratung und Untersuchung sollen für Personen, deren Lebensumstände eine erhöhte Ansteckungsgefahr für sich oder andere mit sich bringen, auch aufsuchend angeboten werden. Im Einzelfall können die Beratung und Untersuchung nach Satz 1 bezüglich sexuell übertragbarer Krankheiten und Tuberkulose die ambulante Behandlung durch eine Ärztin oder einen Arzt umfassen, soweit dies zur Verhinderung der Weiterverbreitung der übertragbaren Krankheit erforderlich ist. Die Angebote können bezüglich sexuell übertragbarer Krankheiten anonym in Anspruch genommen werden, soweit hierdurch die Geltendmachung von Kostenerstattungsansprüchen nicht gefährdet wird. Die zuständigen Behörden können mit den Maßnahmen nach den Sätzen 1 bis 4 Dritte beauftragen.</P><P>(2) Soweit die von der Maßnahme betroffene Person gegen einen anderen Kostenträger einen Anspruch auf entsprechende Leistungen hat oder einen Anspruch auf Erstattung der Aufwendungen für entsprechende Leistungen hätte, ist dieser zur Tragung der Sachkosten verpflichtet. Wenn Dritte nach Absatz 1 Satz 6 beauftragt wurden, ist der andere Kostenträger auch zur Tragung dieser Kosten verpflichtet, soweit diese angemessen sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 19 Abs. 1 Satz 4** (`Im Einzelfall können die Beratung und Untersuchung nach Satz 1 bezüglich sexuell übertragbarer Krankheiten und Tuberkulose die ambulante Behandlung durch eine Ärztin oder einen Arzt umfassen, soweit dies zur Verhinderung der Weiterverbreitung der übertragbaren Krankheit erforderlich ist.`). The consequence (`die ambulante Behandlung ... umfassen`) is not an input element.

Out of scope: Abs. 1 Satz 1 to 3 (the offer of counselling and examination, the outreach wording and the general offer for other diseases), Abs. 1 Satz 5 (anonymous use of offers), Abs. 1 Satz 6 (commissioning of third parties) and Abs. 2 (cost obligations of other payers). The disease alternatives `sexuell übertragbarer Krankheiten und Tuberkulose` are merged into one element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `disease_sti_or_tb` (trigger) | BOOL | `die Beratung und Untersuchung nach Satz 1 bezüglich sexuell übertragbarer Krankheiten und Tuberkulose` | `diseaseStiOrTb` |
| `im_einzelfall` | BOOL | `Im Einzelfall` | `imEinzelfall` |
| `erforderlich_weiterverbreitung` | BOOL | `soweit dies zur Verhinderung der Weiterverbreitung der übertragbaren Krankheit erforderlich ist` | `erforderlichWeiterverbreitung` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `im_einzelfall` holds and `erforderlich_weiterverbreitung` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but `im_einzelfall` or `erforderlich_weiterverbreitung` fails.
- **`Silent`:** the trigger fails. The counselling and examination do not concern a sexually transmitted disease or tuberculosis, so Satz 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS19`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met, `Holds`, versus the same case with `im_einzelfall` absent, `Negated`. Only `im_einzelfall` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both further conditions.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesundheitsamt.json` (Gesundheitsamt) and `seats/betroffene_person.json` (Betroffene Person). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases with one or both further conditions absent, `Silent` with the trigger absent (one isolated flip from the `Holds` vector) and `Silent` with all elements absent.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 4 are met in the input facts. It does not model whether a measure is in fact taken, the content of the outpatient treatment, or the costs of any measure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

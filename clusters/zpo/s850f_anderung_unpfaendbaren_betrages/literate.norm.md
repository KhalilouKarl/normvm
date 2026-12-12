# ZPO § 850f — Änderung des unpfändbaren Betrages

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 850f, 983843, 985418, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Vollstreckungsgericht kann dem Schuldner auf Antrag von dem nach den Bestimmungen der §§ 850c, 850d und 850i pfändbaren Teil seines Arbeitseinkommens einen Teil belassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Schuldner nachweist, dass bei Anwendung der Pfändungsfreigrenzen entsprechend § 850c der notwendige Lebensunterhalt im Sinne des Dritten und Vierten Kapitels des Zwölften Buches Sozialgesetzbuch oder nach Kapitel 3 Abschnitt 2 des Zweiten Buches Sozialgesetzbuch für sich und für die Personen, denen er gesetzlich zum Unterhalt verpflichtet ist, nicht gedeckt ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">besondere Bedürfnisse des Schuldners aus persönlichen oder beruflichen Gründen oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der besondere Umfang der gesetzlichen Unterhaltspflichten des Schuldners, insbesondere die Zahl der Unterhaltsberechtigten, dies erfordern</LA></DD></DL>und überwiegende Belange des Gläubigers nicht entgegenstehen.</P><P>(2) Wird die Zwangsvollstreckung wegen einer Forderung aus einer vorsätzlich begangenen unerlaubten Handlung betrieben, so kann das Vollstreckungsgericht auf Antrag des Gläubigers den pfändbaren Teil des Arbeitseinkommens ohne Rücksicht auf die in § 850c vorgesehenen Beschränkungen bestimmen; dem Schuldner ist jedoch so viel zu belassen, wie er für seinen notwendigen Unterhalt und zur Erfüllung seiner laufenden gesetzlichen Unterhaltspflichten bedarf.</P><P>(3) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 850f Abs. 1** (Belassung eines Teils des pfändbaren Arbeitseinkommens durch das Vollstreckungsgericht auf Antrag des Schuldners). The operative sentence reads: `Das Vollstreckungsgericht kann dem Schuldner auf Antrag von dem … pfändbaren Teil seines Arbeitseinkommens einen Teil belassen, wenn` followed by Nr. 1 to 3 and `und überwiegende Belange des Gläubigers nicht entgegenstehen.`

Out of scope: Abs. 2 (the court-determined share for claims from an intentional unlawful act, which uses a different rule and different conditions) and Abs. 3 (`weggefallen`, no text). The cross-references to §§ 850c, 850d, 850i and to the Sozialgesetzbuch are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `schuldner_antrag` (trigger) | BOOL | `auf Antrag` (the debtor's application, `dem Schuldner auf Antrag`) | `schuldnerAntrag` |
| `lebensunterhalt_nicht_gedeckt` | BOOL | `1. der Schuldner nachweist, dass … der notwendige Lebensunterhalt … nicht gedeckt ist` | `lebensunterhaltNichtGedeckt` |
| `besondere_beduerfnisse` | BOOL | `2. besondere Bedürfnisse des Schuldners aus persönlichen oder beruflichen Gründen` | `besondereBeduerfnisse` |
| `unterhaltspflichten_umfang` | BOOL | `3. der besondere Umfang der gesetzlichen Unterhaltspflichten des Schuldners, insbesondere die Zahl der Unterhaltsberechtigten, dies erfordern` | `unterhaltspflichtenUmfang` |
| `glaeubiger_belange_nicht_entgegen` | BOOL | `und überwiegende Belange des Gläubigers nicht entgegenstehen` | `glaeubigerBelangeNichtEntgegen` |

Nr. 1 to 3 are joined by `wenn` and the alternatives are separated by `oder` (Nr. 2 and Nr. 3) and by the list form (Nr. 1); they are modelled as one disjunction (`any`). No element is an integer: the slice states no amount, period or count as a threshold. The consequence (`belassen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, at least one of `lebensunterhalt_nicht_gedeckt`, `besondere_beduerfnisse`, `unterhaltspflichten_umfang` holds, and `glaeubiger_belange_nicht_entgegen` holds (`holds` = `all` of the trigger, `any` of Nr. 1 to 3, and the creditor element).
- **`Negated`:** the trigger holds but no alternative of Nr. 1 to 3 holds, or the creditor's overriding interests oppose the retention.
- **`Silent`:** the trigger fails. No application by the debtor is made, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS850f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with Nr. 1 proven and no creditor opposition, `Holds`, versus the same application with the creditor's overriding interests opposing, `Negated`. Only `glaeubiger_belange_nicht_entgegen` differs.
- `holds_requires_all_elements`: `Holds` forces the application, at least one of Nr. 1 to 3, and the creditor element.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/schuldner.json` (Schuldner) and `seats/glaeubiger.json` (Gläubiger). Each alternative of Nr. 1 to 3 has its own seat question in both seats. `tests/mirror_cases.json` holds ten cases: `Holds` with each single alternative (`C4`, `C5`), `Holds` with Nr. 1 and the creditor element (`C1`), `Negated` (no alternative, and creditor opposition), `Silent` (no application, and the trigger flip), and one flip per element from the `Holds` vector. Flipping a disjunct that is false in the `Holds` vector while another disjunct holds yields `Holds`, as the test cases record.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the amount of the retained part, the calculation under §§ 850c, 850d, 850i, the Abs. 2 rule for unlawful acts, or the procedural consequences of a decision under Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

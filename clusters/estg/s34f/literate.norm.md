# EStG § 34f — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 34f, 765557, 769299, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Bei Steuerpflichtigen, die erhöhte Absetzungen nach § 7b oder nach § 15 des Berlinförderungsgesetzes in Anspruch nehmen, ermäßigt sich die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen mit Ausnahme der §§ 34g und 35, auf Antrag um je 600 Deutsche Mark für das zweite und jedes weitere Kind des Steuerpflichtigen oder seines Ehegatten. <SUP class="Rec">2</SUP>Voraussetzung ist, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">dass der Steuerpflichtige das Objekt, bei einem Zweifamilienhaus mindestens eine Wohnung, zu eigenen Wohnzwecken nutzt oder wegen des Wechsels des Arbeitsortes nicht zu eigenen Wohnzwecken nutzen kann und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">dass es sich einschließlich des ersten Kindes um Kinder im Sinne des § 32 Absatz 1 bis 5 oder 6 Satz 7 handelt, die zum Haushalt des Steuerpflichtigen gehören oder in dem für die erhöhten Absetzungen maßgebenden Begünstigungszeitraum gehört haben, wenn diese Zugehörigkeit auf Dauer angelegt ist oder war.</LA></DD></DL></P><P>(2) <SUP class="Rec">1</SUP>Bei Steuerpflichtigen, die die Steuerbegünstigung nach § 10e Absatz 1 bis 5 oder nach § 15b des Berlinförderungsgesetzes in Anspruch nehmen, ermäßigt sich die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen mit Ausnahme des § 34g, auf Antrag um je 512 Euro für jedes Kind des Steuerpflichtigen oder seines Ehegatten im Sinne des § 32 Absatz 1 bis 5 oder 6 Satz 7. <SUP class="Rec">2</SUP>Voraussetzung ist, dass das Kind zum Haushalt des Steuerpflichtigen gehört oder in dem für die Steuerbegünstigung maßgebenden Zeitraum gehört hat, wenn diese Zugehörigkeit auf Dauer angelegt ist oder war.</P><P>(3) <SUP class="Rec">1</SUP>Bei Steuerpflichtigen, die die Steuerbegünstigung nach § 10e Absatz 1, 2, 4 und 5 in Anspruch nehmen, ermäßigt sich die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen, auf Antrag um je 512 Euro für jedes Kind des Steuerpflichtigen oder seines Ehegatten im Sinne des § 32 Absatz 1 bis 5 oder 6 Satz 7. <SUP class="Rec">2</SUP>Voraussetzung ist, dass das Kind zum Haushalt des Steuerpflichtigen gehört oder in dem für die Steuerbegünstigung maßgebenden Zeitraum gehört hat, wenn diese Zugehörigkeit auf Dauer angelegt ist oder war. <SUP class="Rec">3</SUP>Soweit sich der Betrag der Steuerermäßigung nach Satz 1 bei der Ermittlung der festzusetzenden Einkommensteuer nicht steuerentlastend auswirkt, ist er von der tariflichen Einkommensteuer der zwei vorangegangenen Veranlagungszeiträume abzuziehen. <SUP class="Rec">4</SUP>Steuerermäßigungen, die nach den Sätzen 1 und 3 nicht berücksichtigt werden können, können bis zum Ende des Abzugszeitraums im Sinne des § 10e und in den zwei folgenden Veranlagungszeiträumen abgezogen werden. <SUP class="Rec">5</SUP>Ist für einen Veranlagungszeitraum bereits ein Steuerbescheid erlassen worden, so ist er insoweit zu ändern, als die Steuerermäßigung nach den Sätzen 3 und 4 zu gewähren oder zu berichtigen ist; die Verjährungsfristen enden insoweit nicht, bevor die Verjährungsfrist für den Veranlagungszeitraum abgelaufen ist, für den die Steuerermäßigung nach Satz 1 beantragt worden ist.</P><P>(4) <SUP class="Rec">1</SUP>Die Steuerermäßigungen nach den Absätzen 2 oder 3 kann der Steuerpflichtige insgesamt nur bis zur Höhe der Bemessungsgrundlage der Abzugsbeträge nach § 10e Absatz 1 oder 2 in Anspruch nehmen. <SUP class="Rec">2</SUP>Die Steuerermäßigung nach den Absätzen 1, 2 und 3 Satz 1 kann der Steuerpflichtige im Kalenderjahr nur für ein Objekt in Anspruch nehmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 34f Abs. 1** (Steuerermäßigung bei erhöhten Absetzungen nach § 7b oder § 15 BerlinFG). Sentence 1 carries the trigger and the consequence (`auf Antrag um je 600 Deutsche Mark`). Sentence 2 Nr. 1 and Nr. 2 carry the two conditions that the text introduces with `Voraussetzung ist`.

Out of scope: Abs. 2 and Abs. 3 (the § 10e and § 15b BerlinFG regimes, the 512 Euro amounts, the carry-back and the assessment rules), Abs. 4 (the cap and the one-property rule). The amounts (600 Deutsche Mark, 512 Euro) and the consequence (the reduction of the tax) are not modelled as elements. The Deutsche Mark amount is stated as written in the slice and is not converted.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `erhoehte_absetzungen_berlinfg` (trigger) | BOOL | `Bei Steuerpflichtigen, die erhöhte Absetzungen nach § 7b oder nach § 15 des Berlinförderungsgesetzes in Anspruch nehmen` | `erhoehteAbsetzungenBerlinfg` |
| `objekt_eigene_wohnzwecke` | BOOL | `dass der Steuerpflichtige das Objekt, bei einem Zweifamilienhaus mindestens eine Wohnung, zu eigenen Wohnzwecken nutzt oder wegen des Wechsels des Arbeitsortes nicht zu eigenen Wohnzwecken nutzen kann` (Satz 2 Nr. 1) | `objektEigeneWohnzwecke` |
| `kinder_haushalt_dauerhaft` | BOOL | `dass es sich einschließlich des ersten Kindes um Kinder im Sinne des § 32 Absatz 1 bis 5 oder 6 Satz 7 handelt, die zum Haushalt des Steuerpflichtigen gehören oder in dem für die erhöhten Absetzungen maßgebenden Begünstigungszeitraum gehört haben, wenn diese Zugehörigkeit auf Dauer angelegt ist oder war` (Satz 2 Nr. 2) | `kinderHaushaltDauerhaft` |

Each element is one statutory fact. The alternatives `nutzt` and `nicht nutzen kann` are one element, and the household and benefit-period alternatives are one element. No element is an integer: the conditions state no count or period that the model needs. The consequence (`ermäßigt sich`, `auf Antrag`) is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `objekt_eigene_wohnzwecke` holds and `kinder_haushalt_dauerhaft` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two Satz 2 conditions fails.
- **`Silent`:** the trigger fails. The taxpayer does not claim the accelerated depreciation under § 7b or § 15 BerlinFG, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS34f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same taxpayer with both conditions met, `Holds`, versus the same taxpayer with only the Nr. 1 condition failing, `Negated`. Only `objekt_eigene_wohnzwecke` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both Satz 2 conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). Each seat question covers both alternatives of its element. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (both Satz 2 conditions failing), two `Silent` cases with the trigger absent, and one isolated flip per element from the `Holds` vector (the Nr. 1 flip and the Nr. 2 flip give `Negated`, the trigger flip gives `Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 2 are met in the input facts. It does not model the amount of the reduction, the request (`auf Antrag`), the household or the period facts beyond the stated conditions, or the other subsections. Whether the amounts and the referenced regimes are still applicable to a given assessment period is not checked by this model.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

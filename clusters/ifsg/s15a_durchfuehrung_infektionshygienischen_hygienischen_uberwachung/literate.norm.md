# IfSG § 15a — Durchführung der infektionshygienischen und hygienischen Überwachung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 15a, 135973, 139266, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Bei der Durchführung der folgenden infektionshygienischen oder hygienischen Überwachung unterliegen Personen, die über Tatsachen Auskunft geben können, die für die jeweilige Überwachung von Bedeutung sind, den in Absatz 2 genannten Pflichten und haben die mit der jeweiligen Überwachung beauftragten Personen die in Absatz 3 genannten Befugnisse: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">infektionshygienische Überwachung durch das Gesundheitsamt nach § 23 Absatz 6,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">infektionshygienische Überwachung durch das Gesundheitsamt nach § 35 Absatz 1 Satz 3 und § 36 Absatz 1 und 2,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">hygienische Überwachung durch das Gesundheitsamt oder die sonst zuständige Behörde nach § 37 Absatz 3 und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">infektionshygienische Überwachung durch die zuständige Behörde nach § 41 Absatz 1 Satz 2.</LA></DD></DL></P><P>(2) Personen, die über Tatsachen Auskunft geben können, die für die Überwachung von Bedeutung sind, sind verpflichtet, den mit der Überwachung beauftragten Personen auf Verlangen die erforderlichen Auskünfte insbesondere über den Betrieb und den Betriebsablauf einschließlich dessen Kontrolle zu erteilen und Unterlagen einschließlich des tatsächlichen Standes entsprechende technische Pläne vorzulegen. Der Verpflichtete kann die Auskunft auf solche Fragen verweigern, deren Beantwortung ihn selbst oder einen der in § 52 Absatz 1 der Strafprozessordnung bezeichneten Angehörigen der Gefahr aussetzen würde, wegen einer Straftat oder einer Ordnungswidrigkeit verfolgt zu werden; Entsprechendes gilt für die Vorlage von Unterlagen.</P><P>(3) Die mit der Überwachung beauftragten Personen sind, soweit dies zur Erfüllung ihrer Aufgaben erforderlich ist, befugt, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Betriebsgrundstücke, Betriebs- und Geschäftsräume, zum Betrieb gehörende Anlagen und Einrichtungen sowie Verkehrsmittel zu Betriebs-und Geschäftszeiten zu betreten und zu besichtigen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sonstige Grundstücke sowie Wohnräume tagsüber an Werktagen zu betreten und zu besichtigen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">in die Bücher oder sonstigen Unterlagen Einsicht zu nehmen und hieraus Abschriften, Ablichtungen oder Auszüge anzufertigen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">sonstige Gegenstände zu untersuchen oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Proben zur Untersuchung zu fordern oder zu entnehmen.</LA></DD></DL>Der Inhaber der tatsächlichen Gewalt ist verpflichtet, den Beauftragten der zuständigen Behörde oder des Gesundheitsamtes die Grundstücke, Räume, Anlagen, Einrichtungen und Verkehrsmittel sowie sonstigen Gegenstände zugänglich zu machen. Das Grundrecht der Unverletzlichkeit der Wohnung (Artikel 13 Absatz 1 des Grundgesetzes) wird insoweit eingeschränkt.</P><P>(4) Weitergehende Pflichten und Befugnisse, insbesondere unter den Voraussetzungen der §§ 16 oder 17 oder nach den Vorschriften des 5. Abschnitts, bleiben unberührt.</P></Content>
```

## Tatbestand → elements

## Tatbestand → elements

Modelled subsection: **§ 15a Abs. 2** (Auskunfts- und Vorlagepflicht der Personen, die über Tatsachen Auskunft geben können, mit dem Verweigerungsrecht in Satz 2). Its operative text is `Personen, die über Tatsachen Auskunft geben können, die für die Überwachung von Bedeutung sind, sind verpflichtet, den mit der Überwachung beauftragten Personen auf Verlangen die erforderlichen Auskünfte … zu erteilen und Unterlagen … vorzulegen.`

Out of scope: Abs. 1 (enumeration of the monitoring types and the allocation of duties and powers), Abs. 3 (powers of the commissioned persons, including access and sampling) and Abs. 4 (reservation of further duties under §§ 16, 17 and Abschnitt 5). Abs. 1 Nr. 1 to 4 enter only as the Boolean trigger `monitoring_abs1_type`; the other subsections are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `monitoring_abs1_type` (trigger) | BOOL | `Bei der Durchführung der folgenden infektionshygienischen oder hygienischen Überwachung` (Abs. 1 Nr. 1 bis 4, alternatives: `nach § 23 Absatz 6`, `nach § 35 Absatz 1 Satz 3 und § 36 Absatz 1 und 2`, `nach § 37 Absatz 3`, `nach § 41 Absatz 1 Satz 2`) | `monitoringAbs1Type` |
| `person_holds_relevant_facts` | BOOL | `Personen, die über Tatsachen Auskunft geben können, die für die Überwachung von Bedeutung sind` | `personHoldsRelevantFacts` |
| `information_demanded` | BOOL | `den mit der Überwachung beauftragten Personen auf Verlangen die erforderlichen Auskünfte` and `Unterlagen vorzulegen` | `informationDemanded` |
| `exposes_to_prosecution` | BOOL | `Der Verpflichtete kann die Auskunft auf solche Fragen verweigern, deren Beantwortung ihn selbst oder einen der in § 52 Absatz 1 der Strafprozessordnung bezeichneten Angehörigen der Gefahr aussetzen würde, wegen einer Straftat oder einer Ordnungswidrigkeit verfolgt zu werden` (exception; the same applies to documents by `Entsprechendes gilt für die Vorlage von Unterlagen`) | `exposesToProsecution` |

No element is an integer: the slice states no amount, period or count for this subsection. The duty itself (`sind verpflichtet … zu erteilen`) is not an input element; `Holds` means that the duty applies. The refusal right is modelled as the Boolean `exposes_to_prosecution`, so that its presence removes the duty for the affected questions.

## Verdict rule

- **`Holds`:** the trigger holds, `person_holds_relevant_facts` and `information_demanded` hold, and `exposes_to_prosecution` does not hold (`holds` = `all` of the three positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but a positive condition fails, or the prosecution exposure is present.
- **`Silent`:** the trigger fails. The monitoring is not one of those listed in Abs. 1 Nr. 1 to 4, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS15a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same monitoring situation with the conditions met, `Holds`, versus the same situation with the prosecution exposure present, `Negated`. Only `exposes_to_prosecution` differs.
- `holds_requires_all_elements`: `Holds` forces the three positive conditions and the absence of the exception.
- `silent_requires_no_monitoring`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/verpflichteter.json` (obligated person) and `seats/ueberwachungsbehoerde.json` (monitoring authority). Each seat question for `monitoring_abs1_type` lists all four alternatives of Abs. 1 Nr. 1 to 4, and the question for `exposes_to_prosecution` covers both the person and the relative under § 52 Abs. 1 StPO and both a criminal offence and an administrative offence.

`tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (no relevant facts), `Negated` (no demand), `Negated` (prosecution exposure), `Negated` (multiple failures), `Silent` (trigger flip from the `Holds` vector) and `Silent` (no condition met). Each `Holds` element is flipped in isolation from the `Holds` vector, giving `Silent` for the trigger and `Negated` for the other conditions.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, what counts as a required information in the individual case, the content of § 52 Abs. 1 StPO, the powers of Abs. 3, or the consequences of a refusal beyond the removal of the duty.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

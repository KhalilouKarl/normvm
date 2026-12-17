# TierSchG § 4c — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 4c, 22742, 24724, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Es ist verboten, Küken von Haushühnern der Art Gallus gallus zu töten.</P><P>(2) Das Verbot gilt nicht <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für den Fall, dass eine Tötung der Küken <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">nach tierseuchenrechtlichen Bestimmungen vorgeschrieben oder angeordnet worden ist oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">im Einzelfall aus Gründen des Tierschutzes erforderlich ist,</LA></DD></DL></LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">für nicht schlupffähige Küken,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">für Stubenküken nach Artikel 1 Nummer 1 Buchstabe a der Verordnung (EG) Nr. 543/2008 der Kommission vom 16. Juni 2008 mit Durchführungsvorschriften zur Verordnung (EG) Nr. 1234/2007 des Rates hinsichtlich der Vermarktungsnormen für Geflügelfleisch (ABl. L 157 vom 17.6.2008, S. 46; L 8 vom 13.1.2009, S. 33), die zuletzt durch die Verordnung (EU) Nr. 519/2013 (ABl. L 158 vom 10.6.2013, S. 74) geändert worden ist, und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">für Küken, <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">die zur Verwendung in Tierversuchen bestimmt sind oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">deren Gewebe oder Organe dazu bestimmt sind, zu wissenschaftlichen Zwecken verwendet zu werden.</LA></DD></DL></LA></DD></DL></P><P>(3) Ab dem 13. Bebrütungstag ist es verboten, bei oder nach der Anwendung eines Verfahrens zur Geschlechtsbestimmung im Hühnerei <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">einen Eingriff an einem Hühnerei vorzunehmen, der den Tod des Hühnerembryos verursacht, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">einen Abbruch des Brutvorgangs vorzunehmen, der den Tod des Hühnerembryos verursacht.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4c Abs. 1** (Verbot, Küken von Haushühnern der Art Gallus gallus zu töten) together with the exceptions of **Abs. 2 Nr. 1 bis 4**, which the text introduces with `Das Verbot gilt nicht`. Abs. 3 (Verbot ab dem 13. Bebrütungstag bei der Geschlechtsbestimmung im Hühnerei) is out of scope and is not modelled.

Abs. 1 states the prohibition in the words `Es ist verboten, Küken von Haushühnern der Art Gallus gallus zu töten.` The prohibition itself (`verboten`) is the consequence and is not an input element. `Holds` means that the prohibition applies to the act.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `chick_killing_act` (trigger) | BOOL | `Küken ... zu töten` (Abs. 1) | trigger |
| `gallus_gallus_chicks` | BOOL | `Küken von Haushühnern der Art Gallus gallus` (Abs. 1) | positive condition |
| `exception_nr1_veterinary_or_welfare` | BOOL | `für den Fall, dass eine Tötung der Küken ... a) nach tierseuchenrechtlichen Bestimmungen vorgeschrieben oder angeordnet worden ist oder b) im Einzelfall aus Gründen des Tierschutzes erforderlich ist` (Abs. 2 Nr. 1 a und b) | exception |
| `exception_nr2_not_hatchable` | BOOL | `für nicht schlupffähige Küken` (Abs. 2 Nr. 2) | exception |
| `exception_nr3_stubenkueken` | BOOL | `für Stubenküken nach Artikel 1 Nummer 1 Buchstabe a der Verordnung (EG) Nr. 543/2008 ...` (Abs. 2 Nr. 3) | exception |
| `exception_nr4_research` | BOOL | `für Küken, a) die zur Verwendung in Tierversuchen bestimmt sind oder b) deren Gewebe oder Organe dazu bestimmt sind, zu wissenschaftlichen Zwecken verwendet zu werden` (Abs. 2 Nr. 4 a und b) | exception |

No element is an integer: the slice states no amount, period or count for this subsection. Each exception element is one Boolean that combines the alternatives of its own number (for example Nr. 1 a and b); the seat questions cover each alternative.

## Verdict rule

- **`Holds`:** the trigger holds, `gallus_gallus_chicks` holds, and none of the four exception elements holds (`holds` = `all` of the trigger and the positive condition, plus `not` of each exception).
- **`Negated`:** the trigger holds but the chicks are not Gallus gallus chicks, or at least one exception applies.
- **`Silent`:** the trigger fails. The act is not a killing of chicks, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TierschgS4c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same killing of Gallus gallus chicks, `Holds`, versus the same act with the Abs. 2 Nr. 1 exception present, `Negated`. Only `exception_nr1_veterinary_or_welfare` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the Gallus gallus condition and the absence of every exception.
- `silent_requires_no_killing`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/behoerde.json` (Behörde) and `seats/halter.json` (Betreiber des Brütereibetriebs). `tests/mirror_cases.json` holds ten cases: `Holds` (C1), `Silent` with no killing (C2), `Negated` with another species and Nr. 2 (C3), `Negated` with all exceptions present (C4), and one isolated flip per element from the `Holds` vector (C5 trigger flip gives `Silent`; C6 to C10 give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 and Abs. 2 are met in the input facts. It does not model how the facts are established, whether a killing is justified beyond the listed exceptions, or the content of the regulation named in Abs. 2 Nr. 3 and of the animal disease law referred to in Abs. 2 Nr. 1. It does not model Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

# VwGO § 114 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 114, 160564, 161111, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Soweit die Verwaltungsbehörde ermächtigt ist, nach ihrem Ermessen zu handeln, prüft das Gericht auch, ob der Verwaltungsakt oder die Ablehnung oder Unterlassung des Verwaltungsakts rechtswidrig ist, weil die gesetzlichen Grenzen des Ermessens überschritten sind oder von dem Ermessen in einer dem Zweck der Ermächtigung nicht entsprechenden Weise Gebrauch gemacht ist. Die Verwaltungsbehörde kann ihre Ermessenserwägungen hinsichtlich des Verwaltungsaktes auch noch im verwaltungsgerichtlichen Verfahren ergänzen.</P></Content>
```

## Modelled subsection

The pinned slice contains no `(1)` label. It has two sentences. This cluster models the **first sentence** (court review of discretion: the review extends to whether the legal limits of discretion are exceeded, or discretion is used in a manner not matching the purpose of the authorisation). The **second sentence** (supplementing discretionary considerations during the court proceedings) is out of scope and is not modelled.

## Tatbestand → elements

| Element id | Statutory words (verbatim from the slice) | Kind |
|---|---|---|
| `discretion_granted` (E1, trigger) | "Soweit die Verwaltungsbehörde ermächtigt ist, nach ihrem Ermessen zu handeln" | BOOL |
| `measure_reviewed` (E2) | "ob der Verwaltungsakt oder die Ablehnung oder Unterlassung des Verwaltungsakts rechtswidrig ist" | BOOL |
| `limits_exceeded` (E3) | "weil die gesetzlichen Grenzen des Ermessens überschritten sind" | BOOL |
| `purpose_missed` (E4) | "von dem Ermessen in einer dem Zweck der Ermächtigung nicht entsprechenden Weise Gebrauch gemacht ist" | BOOL |

The slice states no number, period, or amount. No integer element is declared.

The elements are conditions only. The finding of unlawfulness is not an input element.

## Verdict rule

- **`Silent`:** E1 is false. The norm is not engaged (trigger).
- **`Holds`:** E1 is true, E2 is true, and at least one of E3 or E4 is true (`all[E1, E2, any[E3, E4]]`).
- **`Negated`:** E1 is true but the `Holds` condition is not met.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no discretion granted (E1 false).
- `negated_witness`: discretion granted and measure reviewed, neither E3 nor E4.
- `holds_witness`: E3 true.
- `boundary_witness`: flipping only E3 from false to true changes Negated to Holds.
- `holds_requires_elements` and `silent_requires_no_discretion` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven cases covering Holds (E3 only, E3 with E4, E4 only), Negated (no defect; measure not reviewed) and Silent (no discretion; boundary with E1 flipped). The E3 and E4 boundaries are covered by the pairs C3/C1 and C3/C6.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagte_behoerde.json` (beklagte Behörde) map the same four core fields under distinct wording.

## Scope limits

- Only the first sentence of the slice is modelled. Sentence 2 is out of scope.
- The `Holds` verdict encodes the review condition of sentence 1. It does not decide what follows from it in a particular proceeding.
- The degree of the court's review, the burden of proof, and any procedural consequence are not modelled.
- E3 and E4 are taken as Boolean inputs. The doctrinal distinction between the two is not decided here.

## Contested doctrine (*Streitstand*)

No Streitstand is recorded for this cluster. `registers/forks.json` is outside the target folder and is not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

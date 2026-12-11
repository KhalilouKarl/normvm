# StBerG § 14 — Anerkennung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 14, 103176, 104038, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Ein Lohnsteuerhilfeverein bedarf der Anerkennung durch die zuständige Aufsichtsbehörde.</P><P>(2) Die Anerkennung ist zu erteilen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Verein im Vereinsregister eingetragen ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Satzung des Lohnsteuerhilfevereins die Voraussetzungen des § 18 erfüllt,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">mindestens eine Beratungsstelle nach § 19 eingerichtet ist und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">der Abschluss der Haftpflichtversicherung nach § 25 nachgewiesen ist oder eine vorläufige Deckungszusage vorliegt.</LA></DD></DL></P><P>(3) Der Lohnsteuerhilfeverein darf erst nach der Anerkennung geschäftsmäßig Hilfeleistung in Steuersachen erbringen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 14 Abs. 2** (Bedingungen, unter denen die Anerkennung zu erteilen ist). Abs. 2 Satz 1 lists four conditions (Nr. 1 to 4), joined by `und` between Nr. 3 and Nr. 4. The trigger is taken from Abs. 1 (`bedarf der Anerkennung durch die zuständige Aufsichtsbehörde`): the question whether recognition is to be assessed at all. Abs. 1 is used only as this trigger.

Out of scope: the content of § 18 (Satzung requirements), § 19 (Beratungsstelle) and § 25 (Haftpflichtversicherung), which appear in the slice only as cross-references; each is entered as a Boolean fact and not modelled further. Abs. 3 (`darf erst nach der Anerkennung geschäftsmäßig Hilfeleistung in Steuersachen erbringen`) is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `recognition_sought` (trigger) | BOOL | `bedarf der Anerkennung` (Abs. 1), `Die Anerkennung ist zu erteilen` (Abs. 2) | `recognitionSought` |
| `registered_in_register` | BOOL | `der Verein im Vereinsregister eingetragen ist` (Nr. 1) | `registeredInRegister` |
| `statute_meets_18` | BOOL | `die Satzung des Lohnsteuerhilfevereins die Voraussetzungen des § 18 erfüllt` (Nr. 2) | `statuteMeets18` |
| `advice_office_established` | BOOL | `mindestens eine Beratungsstelle nach § 19 eingerichtet ist` (Nr. 3) | `adviceOfficeEstablished` |
| `liability_insurance_proven` | BOOL | `der Abschluss der Haftpflichtversicherung nach § 25 nachgewiesen ist oder eine vorläufige Deckungszusage vorliegt` (Nr. 4) | `liabilityInsuranceProven` |

The alternatives of Nr. 4 (`nachgewiesen ist` or `vorläufige Deckungszusage vorliegt`) are one condition in the element, so that one fact is not split over two elements. No element is an integer: the slice states no amount, count or period. The consequence (`ist ... zu erteilen`) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds and all four conditions of Abs. 2 Satz 1 hold (`holds` = `all` of the five elements).
- **`Negated`:** the trigger holds but at least one of the four conditions fails.
- **`Silent`:** the trigger fails. Recognition is not to be assessed under Abs. 2, so the norm is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS14`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met, `Holds`, versus the same case with `liability_insurance_proven` absent, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and all four conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/antragsteller.json` (Antragsteller, the association seeking recognition) and `seats/aufsichtsbehoerde.json` (zuständige Aufsichtsbehörde). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (no trigger, all false), a `Silent` trigger-absent case, and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the four condition flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the content of §§ 18, 19 and 25, the procedure of the Aufsichtsbehörde, or the consequences of a recognition under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

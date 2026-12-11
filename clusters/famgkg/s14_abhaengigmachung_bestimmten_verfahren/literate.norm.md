# FamGKG § 14 — Abhängigmachung in bestimmten Verfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famgkg, § 14, 30703, 31509, 2e8974b9acf3e4e385f40006eedf66e534651a482eab424d85894f6d456c9cd3) -->
```xml-slice
<Content><P>(1) In Ehesachen und selbständigen Familienstreitsachen soll die Antragsschrift erst nach Zahlung der Gebühr für das Verfahren im Allgemeinen zugestellt werden. Wird der Antrag erweitert, soll vor Zahlung der Gebühr für das Verfahren im Allgemeinen keine gerichtliche Handlung vorgenommen werden; dies gilt auch in der Rechtsmittelinstanz.</P><P>(2) Absatz 1 gilt nicht für den Widerantrag, ferner nicht für den Antrag auf Erlass einer einstweiligen Anordnung, auf Anordnung eines Arrests oder auf Erlass eines Europäischen Beschlusses zur vorläufigen Kontenpfändung.</P><P>(3) Im Übrigen soll in Verfahren, in denen der Antragsteller die Kosten schuldet (§ 21), vor Zahlung der Gebühr für das Verfahren im Allgemeinen keine gerichtliche Handlung vorgenommen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 14 Abs. 1 Satz 1** (In Ehesachen und selbständigen Familienstreitsachen soll die Antragsschrift erst nach Zahlung der Gebühr für das Verfahren im Allgemeinen zugestellt werden), together with the exception in **Abs. 2** as a condition, because Abs. 2 states when Abs. 1 does not apply. Out of scope: Abs. 1 Satz 2 (Erweiterung des Antrags und gerichtliche Handlungen vor Zahlung, einschließlich der Rechtsmittelinstanz), Abs. 2 as a rule of its own, and Abs. 3 (Verfahren, in denen der Antragsteller die Kosten schuldet, § 21). The legal consequence (die Antragsschrift soll erst nach Zahlung zugestellt werden) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `ehesache_oder_familienstreitsache` | „In Ehesachen und selbständigen Familienstreitsachen“ (Abs. 1 Satz 1) | BOOL | `trigger` |
| `ausnahme_nach_absatz_2` | „Absatz 1 gilt nicht für den Widerantrag, ferner nicht für den Antrag auf Erlass einer einstweiligen Anordnung, auf Anordnung eines Arrests oder auf Erlass eines Europäischen Beschlusses zur vorläufigen Kontenpfändung“ (Abs. 2) | BOOL | `not` in `holds` |
| `gebuehr_noch_nicht_gezahlt` | „nach Zahlung der Gebühr für das Verfahren im Allgemeinen“ (Abs. 1 Satz 1) | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used. The fee is modelled only as paid or not paid; no amount is stated in the slice.

## Verdict rule

- **`Silent`:** `ehesache_oder_familienstreitsache` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `ausnahme_nach_absatz_2` is false, and `gebuehr_noch_nicht_gezahlt` is true.
- **`Negated`:** the trigger is true, but the Abs. 2 exception applies or the fee has already been paid.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Silent, three Negated, including one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ausnahme_nach_absatz_2` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner) map the same three core fields. The Abs. 2 question on each seat names every alternative of the exception: Widerantrag, Antrag auf einstweilige Anordnung, Antrag auf Anordnung eines Arrests, and Antrag auf Erlass eines Europäischen Beschlusses zur vorläufigen Kontenpfändung. The trigger question names both Ehesachen and selbständige Familienstreitsachen.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

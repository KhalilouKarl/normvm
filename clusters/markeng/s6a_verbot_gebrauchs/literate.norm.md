# MarkenG § 6a — Verbot des Gebrauchs

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(markeng, § 6a, 60567, 61282, a9445cc09c1274d63d95abf0b5c1ddb3bcfb3f90e5aabab9d3839ed4382e0f51) -->
```xml-slice
<Content><P>Es ist verboten, im geschäftlichen Verkehr zur Kennzeichnung von Waren oder Dienstleistungen widerrechtlich in identischer oder nachgeahmter Form folgende Zeichen nach Artikel 6<SUP>ter</SUP> Absatz 1 Buchstabe a und b der Pariser Verbandsübereinkunft zu benutzen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Wappen, eine Flagge oder ein anderes staatliches Hoheitszeichen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">ein amtliches Prüf- oder Gewährzeichen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein Kennzeichen, ein Siegel oder eine Bezeichnung einer internationalen zwischenstaatlichen Organisation.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled: the single operative prohibition of **§ 6a** (the sentence `Es ist verboten, … zu benutzen:`) together with its enumerated signs Nr. 1 to 3. The whole slice is one sentence, so it is modelled as one rule. Out of scope: the content of Artikel 6ter Absatz 1 Buchstabe a and b of the Pariser Verbandsübereinkunft, which appears only as a cross-reference and is not quoted or modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `commercial_designation_use` (trigger) | BOOL | `im geschäftlichen Verkehr zur Kennzeichnung von Waren oder Dienstleistungen` … `zu benutzen` | `commercialDesignationUse` |
| `protected_official_sign` | BOOL | `folgende Zeichen` with the enumeration `1.` `ein Wappen, eine Flagge oder ein anderes staatliches Hoheitszeichen`, `2.` `ein amtliches Prüf- oder Gewährzeichen`, `3.` `ein Kennzeichen, ein Siegel oder eine Bezeichnung einer internationalen zwischenstaatlichen Organisation` (one element, three alternatives) | `protectedOfficialSign` |
| `identical_or_imitated_form` | BOOL | `in identischer oder nachgeahmter Form` | `identicalOrImitatedForm` |
| `unlawful_use` | BOOL | `widerrechtlich` | `unlawfulUse` |

The three alternatives of Nr. 1 to 3 are placed in one Boolean element, because each of them leads to the same prohibition. No element is an integer: the slice states no amount, period or count.

The prohibition itself (`Es ist verboten`) is the legal consequence and is not an input element. `Holds` means that the prohibition applies to the facts given. The trigger is a use fact (the sign is used in commercial dealings to designate goods or services), not a legal consequence.

## Verdict rule

- **`Holds`:** the trigger holds, and `protected_official_sign`, `identical_or_imitated_form` and `unlawful_use` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three other conditions fails.
- **`Silent`:** the trigger fails. There is no use in commercial dealings to designate goods or services, so § 6a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.MarkengS6a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same use with all conditions met, `Holds`, versus the same use not in identical or imitated form, `Negated`. Only `identical_or_imitated_form` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_use`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat question for `protected_official_sign` covers all three alternatives of Nr. 1 to 3. `tests/mirror_cases.json` holds eight cases: `Holds`, `Silent` (no commercial use, all false), `Negated` (multiple failures), one case per failing condition (not a protected sign, not identical, not unlawful) and a trigger-absent case with the other elements true (`Silent`).

## Scope and limits

The verdict only states whether the conditions of § 6a are met in the input facts. It does not model how the facts are established, whether a sign is protected under Artikel 6ter of the Pariser Verbandsübereinkunft, whether a use is justified by another right, or any civil-law consequence of a prohibition.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

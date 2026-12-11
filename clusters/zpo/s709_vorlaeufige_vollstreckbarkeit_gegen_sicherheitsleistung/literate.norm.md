# ZPO § 709 — Vorläufige Vollstreckbarkeit gegen Sicherheitsleistung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 709, 760017, 760565, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Andere Urteile sind gegen eine der Höhe nach zu bestimmende Sicherheit für vorläufig vollstreckbar zu erklären. Soweit wegen einer Geldforderung zu vollstrecken ist, genügt es, wenn die Höhe der Sicherheitsleistung in einem bestimmten Verhältnis zur Höhe des jeweils zu vollstreckenden Betrages angegeben wird. Handelt es sich um ein Urteil, das ein Versäumnisurteil aufrechterhält, so ist auszusprechen, dass die Vollstreckung aus dem Versäumnisurteil nur gegen Leistung der Sicherheit fortgesetzt werden darf.</P></Content>
```

## Modelled subsection

The slice above is the whole of § 709 as pinned, without separate Absatz numbering. This cluster models only the first sentence, "Andere Urteile sind gegen eine der Höhe nach zu bestimmende Sicherheit für vorläufig vollstreckbar zu erklären." The second sentence (ratio form of the security amount for money claims) and the third sentence (Versäumnisurteil) are out of scope and are not modelled.

"Andere Urteile" is read as judgments outside § 708, that is, judgments that are not among the cases § 708 lists as declared enforceable without security. § 708 itself is not in the slice. Its content is therefore not modelled here, and element E2 is a Boolean input whose extent this cluster does not decide.

## Tatbestand → elements

| Element | Statutory words (slice) | Kind | Role |
|---|---|---|---|
| `judgment_requires_enforceability_ruling` (E1) | "für vorläufig vollstreckbar zu erklären" (the judgment is one on which a ruling on provisional enforceability is to be made; subject "Andere Urteile") | BOOL | trigger |
| `listed_in_s708` (E2) | "Andere Urteile" read as judgments outside § 708 (E2 true = judgment is one of the § 708 cases) | BOOL | holds (negated) |

The consequence ("für vorläufig vollstreckbar zu erklären") and the form of the security ("gegen eine der Höhe nach zu bestimmende Sicherheit") are the legal consequence of § 709 Satz 1. They are not inputs. `Holds` already means that the consequence applies.

## Verdict rule

- **Silent:** E1 is false. No ruling on provisional enforceability is to be made, so the first sentence is not engaged.
- **Negated:** E1 is true and E2 is true. The judgment is listed in § 708, so § 709 Satz 1 does not apply.
- **Holds:** E1 is true and E2 is false. The judgment is to be declared provisionally enforceable against security.

Formally: `holds = all [judgment_requires_enforceability_ruling, not listed_in_s708]`.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (E2 flips Holds to Negated with E1 fixed), `holds_requires_all_elements`, `silent_requires_no_ruling`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Scope limits

- § 708 is not in the pinned slice. E2 is a Boolean input; which judgments fall under it is not decided here.
- The amount of the security is not modelled as a number, because the slice states no figure.
- The ratio form (second sentence) and the Versäumnisurteil rule (third sentence) are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

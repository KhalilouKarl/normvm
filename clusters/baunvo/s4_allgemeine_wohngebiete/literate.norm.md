# BauNVO § 4 — Allgemeine Wohngebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 4, 18973, 19872, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Allgemeine Wohngebiete dienen vorwiegend dem Wohnen.</P><P>(2) Zulässig sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Wohngebäude,</LA></DD><DT>2.</DT><DD Font="normal"><LA>die der Versorgung des Gebiets dienenden Läden, Schank- und Speisewirtschaften sowie nicht störenden Handwerksbetriebe,</LA></DD><DT>3.</DT><DD Font="normal"><LA>Anlagen für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke.</LA></DD></DL></P><P>(3) Ausnahmsweise können zugelassen werden <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Betriebe des Beherbergungsgewerbes,</LA></DD><DT>2.</DT><DD Font="normal"><LA>sonstige nicht störende Gewerbebetriebe,</LA></DD><DT>3.</DT><DD Font="normal"><LA>Anlagen für Verwaltungen,</LA></DD><DT>4.</DT><DD Font="normal"><LA>Gartenbaubetriebe,</LA></DD><DT>5.</DT><DD Font="normal"><LA>Tankstellen.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

## Modelled subsection

This cluster models **Abs. 2 Nr. 2** of the slice only. The Abs. 2 Nr. 2 use category is the one with the conjunctive conditions in the slice (a supply purpose plus a listed kind of business). Out of scope: Abs. 1 (purpose sentence, no testable condition), Abs. 2 Nr. 1 (`Wohngebäude,`), Abs. 2 Nr. 3 (`Anlagen für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke`) and Abs. 3 (`Ausnahmsweise können zugelassen werden`, which is a discretionary permission and not a condition list).

## Tatbestand → elements

| Element id | Statutory words (verbatim fragment) | Role |
|---|---|---|
| `in_allgemeines_wohngebiet` | `Allgemeine Wohngebiete` (Abs. 1 Satz 1) | trigger (E1): Silent when false |
| `dient_versorgung_des_gebiets` | `die der Versorgung des Gebiets dienenden` (Abs. 2 Nr. 2) | condition (E2) |
| `laden_schank_speise_oder_nicht_stoerender_handwerk` | `Läden, Schank- und Speisewirtschaften sowie nicht störenden Handwerksbetriebe` (Abs. 2 Nr. 2) | condition (E3), listed kinds treated as one alternative set |

## Verdict rule

- **`Silent`:** E1 is false. The norm is not engaged.
- **`Holds`:** E1, E2 and E3 are all true. The Abs. 2 Nr. 2 use is `zulässig` under Abs. 2 (the legal consequence is the verdict, not an input).
- **`Negated`:** E1 is true and at least one of E2 or E3 is false.

Rule in the kernel: `trigger` = `in_allgemeines_wohngebiet`; `holds` = `all[in_allgemeines_wohngebiet, dient_versorgung_des_gebiets, laden_schank_speise_oder_nicht_stoerender_handwerk]`.

## Witnesses

`core.lean` proves `holds_witness`, `negated_witness`, `silent_witness`, `boundary_witness` (E2 flipped from true to false, verdict changes from `Holds` to `Negated`), and the structural lemma `holds_requires_all_elements`. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- No integer element: the slice for the modelled subsection states no number, so no threshold is modelled.
- The element E3 groups the listed kinds into one condition. Whether a given Handwerksbetrieb is `nicht störend` is a factual question the seats answer, not a legal conclusion made by this artifact.
- Seats: `seats/bauherr.json` (applicant) and `seats/bauaufsicht.json` (building authority). Both map the same three core fields.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

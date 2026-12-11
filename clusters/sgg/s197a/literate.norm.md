# SGG § 197a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 197a, 232976, 234424, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Gehört in einem Rechtszug weder der Kläger noch der Beklagte zu den in § 183 genannten Personen oder handelt es sich um ein Verfahren wegen eines überlangen Gerichtsverfahrens (§ 202 Satz 2), werden Kosten nach den Vorschriften des Gerichtskostengesetzes erhoben; die §§ 184 bis 195 finden keine Anwendung; die §§ 154 bis 162 der Verwaltungsgerichtsordnung sind entsprechend anzuwenden. Wird die Klage zurückgenommen, findet § 161 Abs. 2 der Verwaltungsgerichtsordnung keine Anwendung. § 163 der Verwaltungsgerichtsordnung ist mit der Maßgabe entsprechend anzuwenden, dass § 138 Satz 2 bis 5 an die Stelle von § 118 Absatz 2 der Verwaltungsgerichtsordnung und § 197 Absatz 2 an die Stelle von § 165 der Verwaltungsgerichtsordnung tritt.</P><P>(2) Dem Beigeladenen werden die Kosten außer in den Fällen des § 154 Abs. 3 der Verwaltungsgerichtsordnung auch auferlegt, soweit er verurteilt wird (§ 75 Abs. 5). Ist eine der in § 183 genannten Personen beigeladen, können dieser Kosten nur unter den Voraussetzungen von § 192 auferlegt werden. Aufwendungen des Beigeladenen werden unter den Voraussetzungen des § 191 vergütet; sie gehören nicht zu den Gerichtskosten.</P><P>(3) Die Absätze 1 und 2 gelten auch für Träger der Sozialhilfe einschließlich der Leistungen nach Teil 2 des Neunten Buches Sozialgesetzbuch, soweit sie an Erstattungsstreitigkeiten mit anderen Trägern beteiligt sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 197a Abs. 1 Satz 1** (the sentence beginning "Gehört in einem Rechtszug weder der Kläger noch der Beklagte …" and ending in "… werden Kosten nach den Vorschriften des Gerichtskostengesetzes erhoben; die §§ 184 bis 195 finden keine Anwendung"). Out of scope: Abs. 1 Satz 2 (Klagerücknahme), Abs. 1 Satz 3 (§ 163 VwGO reference), Abs. 2 (Beigeladene) and Abs. 3 (Träger der Sozialhilfe). These are not formalized in this cluster.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `in_rechtszug` | BOOL | "Gehört in einem Rechtszug" | trigger |
| `klaeger_183_person` | BOOL | "weder der Kläger … zu den in § 183 genannten Personen" (Kläger part) | condition |
| `beklagter_183_person` | BOOL | "noch der Beklagte zu den in § 183 genannten Personen" (Beklagter part) | condition |
| `ueberlanges_verfahren` | BOOL | "oder handelt es sich um ein Verfahren wegen eines überlangen Gerichtsverfahrens (§ 202 Satz 2)" | condition |

Elements are conditions only. The consequence "werden Kosten nach den Vorschriften des Gerichtskostengesetzes erhoben; die §§ 184 bis 195 finden keine Anwendung" is not an input. It is the `Holds` verdict.

## Verdict rule

- **Silent:** `in_rechtszug` is false. Abs. 1 Satz 1 is not engaged.
- **Holds:** `in_rechtszug` is true and (`ueberlanges_verfahren` is true, or both `klaeger_183_person` and `beklagter_183_person` are false).
- **Negated:** `in_rechtszug` is true, `ueberlanges_verfahren` is false, and at least one of the two § 183 party elements is true.

The reading of the disjunction "weder … noch … oder" as "(neither party in § 183) or (overlong proceeding)" is the grammatical reading used for the `holds` block.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `holds_witness`, `negated_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: Kläger element flipped from `factsHolds` to `factsNegated` (Holds to Negated).
- `overlong_boundary_witness`: overlong element flipped from `factsNegated` to `factsOverlong` (Negated to Holds).
- `holds_requires_condition` and `silent_requires_no_rechtszug` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) project onto the same four core fields with perspective-specific questions. Each seat covers every statutory alternative of the element it maps to.

## Scope and limits

- The § 183 persons and the overlong-proceeding case of § 202 Satz 2 are not expanded. They enter only as Boolean facts supplied by the user.
- The Gerichtskostengesetz, §§ 154 to 162 VwGO and §§ 184 to 195 are referenced by the slice but are not formalized.
- No amounts are modelled; the slice states no numeric threshold in Abs. 1 Satz 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

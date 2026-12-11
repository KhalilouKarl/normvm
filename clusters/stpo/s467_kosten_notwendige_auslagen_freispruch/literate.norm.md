# StPO § 467 — Kosten und notwendige Auslagen bei Freispruch, Nichteröffnung und Einstellung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 467, 971274, 973108, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Soweit der Angeschuldigte freigesprochen, die Eröffnung des Hauptverfahrens gegen ihn abgelehnt oder das Verfahren gegen ihn eingestellt wird, fallen die Auslagen der Staatskasse und die notwendigen Auslagen des Angeschuldigten der Staatskasse zur Last.</P><P>(2) Die Kosten des Verfahrens, die der Angeschuldigte durch eine schuldhafte Säumnis verursacht hat, werden ihm auferlegt. Die ihm insoweit entstandenen Auslagen werden der Staatskasse nicht auferlegt.</P><P>(3) Die notwendigen Auslagen des Angeschuldigten werden der Staatskasse nicht auferlegt, wenn der Angeschuldigte die Erhebung der öffentlichen Klage dadurch veranlaßt hat, daß er in einer Selbstanzeige vorgetäuscht hat, die ihm zur Last gelegte Tat begangen zu haben. Das Gericht kann davon absehen, die notwendigen Auslagen des Angeschuldigten der Staatskasse aufzuerlegen, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Erhebung der öffentlichen Klage dadurch veranlaßt hat, daß er sich selbst in wesentlichen Punkten wahrheitswidrig oder im Widerspruch zu seinen späteren Erklärungen belastet oder wesentliche entlastende Umstände verschwiegen hat, obwohl er sich zur Beschuldigung geäußert hat, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wegen einer Straftat nur deshalb nicht verurteilt wird, weil ein Verfahrenshindernis besteht.</LA></DD></DL></P><P>(4) Stellt das Gericht das Verfahren nach einer Vorschrift ein, die dies nach seinem Ermessen zuläßt, so kann es davon absehen, die notwendigen Auslagen des Angeschuldigten der Staatskasse aufzuerlegen.</P><P>(5) Die notwendigen Auslagen des Angeschuldigten werden der Staatskasse nicht auferlegt, wenn das Verfahren nach vorangegangener vorläufiger Einstellung (§ 153a) endgültig eingestellt wird.</P></Content>
```

## Modelled subsection

Modelled: § 467 Abs. 3 Satz 1 (the sentence beginning "Die notwendigen Auslagen des Angeschuldigten werden der Staatskasse nicht auferlegt, wenn der Angeschuldigte die Erhebung der öffentlichen Klage dadurch veranlaßt hat"). Out of scope: Abs. 1, Abs. 2, Abs. 3 Satz 2 (discretionary exception, Nr. 1 and Nr. 2), Abs. 4 and Abs. 5.

## Tatbestand → elements

| Element id | Kind | Statutory words (verbatim slice) | Meaning |
|---|---|---|---|
| `selbstanzeige` (E1) | BOOL | "in einer Selbstanzeige" | The accused made a self-report. |
| `tat_vorgetaeuscht` (E2) | BOOL | "vorgetäuscht hat, die ihm zur Last gelegte Tat begangen zu haben" | The accused pretended to have committed the charged offence. |
| `klage_veranlasst` (E3) | BOOL | "die Erhebung der öffentlichen Klage dadurch veranlaßt hat" | The accused caused the public charge to be brought. |

Only conditions are elements. The consequence "werden der Staatskasse nicht auferlegt" is not an input; `Holds` stands for that consequence applying.

## Verdict rule

- **`Silent`:** E3 (`klage_veranlasst`, the trigger) is false. § 467 Abs. 3 Satz 1 is not engaged.
- **`Holds`:** E1, E2 and E3 all hold.
- **`Negated`:** E3 holds but at least one of E1 or E2 fails.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness` (E2 flipped), `holds_witness`, `boundary_witness` (the Holds and Negated inputs differ only in E2), plus `holds_requires_all_elements` and `silent_requires_no_causation`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/angeschuldigter.json` (accused person) and `seats/staatskasse.json` (state treasury) each map the three core fields. `tests/mirror_cases.json` holds six cases: Holds, Negated (E1 flipped), Negated (E2 flipped), Silent (E3 flipped), Silent (all false) and Negated (only E3 true).

## Scope limits

The case that the Gericht may exclude the Auslagen under Abs. 3 Satz 2 is discretionary and not modelled. The text of Abs. 3 Satz 2 Nr. 1 and Nr. 2 is not an element here. A `Holds` verdict does not decide any discretionary exception.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

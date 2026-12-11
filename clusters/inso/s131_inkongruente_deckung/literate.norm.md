# InsO § 131 — Inkongruente Deckung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(inso, § 131, 184028, 185368, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<Content><P>(1) Anfechtbar ist eine Rechtshandlung, die einem Insolvenzgläubiger eine Sicherung oder Befriedigung gewährt oder ermöglicht hat, die er nicht oder nicht in der Art oder nicht zu der Zeit zu beanspruchen hatte, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn die Handlung im letzten Monat vor dem Antrag auf Eröffnung des Insolvenzverfahrens oder nach diesem Antrag vorgenommen worden ist,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn die Handlung innerhalb des zweiten oder dritten Monats vor dem Eröffnungsantrag vorgenommen worden ist und der Schuldner zur Zeit der Handlung zahlungsunfähig war oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">wenn die Handlung innerhalb des zweiten oder dritten Monats vor dem Eröffnungsantrag vorgenommen worden ist und dem Gläubiger zur Zeit der Handlung bekannt war, daß sie die Insolvenzgläubiger benachteiligte.</LA></DD> </DL> </P><P>(2) Für die Anwendung des Absatzes 1 Nr. 3 steht der Kenntnis der Benachteiligung der Insolvenzgläubiger die Kenntnis von Umständen gleich, die zwingend auf die Benachteiligung schließen lassen. Gegenüber einer Person, die dem Schuldner zur Zeit der Handlung nahestand (§ 138), wird vermutet, daß sie die Benachteiligung der Insolvenzgläubiger kannte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 131 Abs. 1** (Nr. 1, Nr. 2 and Nr. 3 as alternatives). Out of scope: § 131 Abs. 2 (Kenntnis-Zurechnung und Nahestehende-Vermutung) and Abs. 3 and later, which are not modelled here.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `inkongruente_gewaehrung` (E1) | BOOL | "eine Rechtshandlung, die einem Insolvenzgläubiger eine Sicherung oder Befriedigung gewährt oder ermöglicht hat, die er nicht oder nicht in der Art oder nicht zu der Zeit zu beanspruchen hatte" | trigger |
| `im_letzten_monat` (E2) | BOOL | Nr. 1: "wenn die Handlung im letzten Monat vor dem Antrag auf Eröffnung des Insolvenzverfahrens oder nach diesem Antrag vorgenommen worden ist" | alternative |
| `im_zweiten_oder_dritten_monat` (E3) | BOOL | Nr. 2 and Nr. 3: "innerhalb des zweiten oder dritten Monats vor dem Eröffnungsantrag vorgenommen worden ist" | window for alternative 2 |
| `zahlungsunfaehigkeit_oder_kenntnis` (E4) | BOOL | Nr. 2: "der Schuldner zur Zeit der Handlung zahlungsunfähig war"; Nr. 3: "dem Gläubiger zur Zeit der Handlung bekannt war, daß sie die Insolvenzgläubiger benachteiligte" | condition on the window |

Modelling notes:
- Months are modelled as BOOL periods ("im letzten Monat", "im zweiten oder dritten Monat"), not as integers.
- E4 joins the two alternatives Nr. 2 (Zahlungsunfähigkeit) and Nr. 3 (Kenntnis) into one input. The two alternatives are kept as separate sub-clauses in the seat questions. Splitting them into two inputs would make the isolated-flip test vectors for E4 and the window element collide, so a single combined input is used.
- The knowledge imputation of § 131 Abs. 2 (Umstände, die zwingend auf die Benachteiligung schließen lassen) and the presumption for nahestehende Personen are not modelled. E4 takes the knowledge fact as given.

### Three-valued verdict

- **`Silent`:** E1 fails. The act is not an incongruent coverage under Abs. 1, and the rule is not engaged.
- **`Holds`:** E1 holds and (E2 holds, or E3 and E4 both hold).
- **`Negated`:** E1 holds but neither E2 nor (E3 and E4) holds.

Expression in `manifest.json`: `trigger` = E1; `holds` = `all[E1, any[E2, all[E3, E4]]]`.

### Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation), `boundary_witness` (Holds through Nr. 2 versus Negated after E4 flips to false), `holds_requires_trigger_and_timing` and `silent_requires_no_trigger`.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json`: nine cases. Three Holds base vectors, two Silent base vectors, and an isolated flip per element: E2 (C4), E3 (C8), E4 (C5) and E1 (C9).

### Scope limits

- Only Abs. 1 is modelled. Abs. 2 is out of scope.
- The consequence of Abs. 1 (the act is contestable under the Anfechtungsrecht) is not an element. `Holds` is the verdict that the consequence applies.
- The seats map the same four elements to two opposing parties: `seats/insolvenzverwalter.json` (contesting party) and `seats/glaeubiger.json` (opposing party). Both cover every alternative of E2, E3 and E4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

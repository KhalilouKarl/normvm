# FamFG § 109 — Anerkennungshindernisse

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 109, 252185, 254995, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Anerkennung einer ausländischen Entscheidung ist ausgeschlossen, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn die Gerichte des anderen Staates nach deutschem Recht nicht zuständig sind;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn einem Beteiligten, der sich zur Hauptsache nicht geäußert hat und sich hierauf beruft, das verfahrenseinleitende Dokument nicht ordnungsgemäß oder nicht so rechtzeitig mitgeteilt worden ist, dass er seine Rechte wahrnehmen konnte;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn die Entscheidung mit einer hier erlassenen oder anzuerkennenden früheren ausländischen Entscheidung oder wenn das ihr zugrunde liegende Verfahren mit einem früher hier rechtshängig gewordenen Verfahren unvereinbar ist;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">wenn die Anerkennung der Entscheidung zu einem Ergebnis führt, das mit wesentlichen Grundsätzen des deutschen Rechts offensichtlich unvereinbar ist, insbesondere wenn die Anerkennung mit den Grundrechten unvereinbar ist.</LA></DD></DL></P><P>(2) Der Anerkennung einer ausländischen Entscheidung in einer Ehesache steht § 98 Abs. 1 Nr. 4 nicht entgegen, wenn ein Ehegatte seinen gewöhnlichen Aufenthalt in dem Staat hatte, dessen Gerichte entschieden haben. Wird eine ausländische Entscheidung in einer Ehesache von den Staaten anerkannt, denen die Ehegatten angehören, steht § 98 der Anerkennung der Entscheidung nicht entgegen.</P><P>(3) § 103 steht der Anerkennung einer ausländischen Entscheidung in einer Lebenspartnerschaftssache nicht entgegen, wenn der Register führende Staat die Entscheidung anerkennt.</P><P>(4) Die Anerkennung einer ausländischen Entscheidung, die <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Familienstreitsachen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Verpflichtung zur Fürsorge und Unterstützung in der partnerschaftlichen Lebensgemeinschaft,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Regelung der Rechtsverhältnisse an der gemeinsamen Wohnung und an den Haushaltsgegenständen der Lebenspartner,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Entscheidungen nach § 6 Satz 2 des Lebenspartnerschaftsgesetzes in Verbindung mit den §§ 1382 und 1383 des Bürgerlichen Gesetzbuchs oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Entscheidungen nach § 7 Satz 2 des Lebenspartnerschaftsgesetzes in Verbindung mit den §§ 1426, 1430 und 1452 des Bürgerlichen Gesetzbuchs</LA></DD></DL>betrifft, ist auch dann ausgeschlossen, wenn die Gegenseitigkeit nicht verbürgt ist.</P><P>(5) Eine Überprüfung der Gesetzmäßigkeit der ausländischen Entscheidung findet nicht statt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 109 Abs. 1 Nr. 2** (Anerkennungshindernis, wenn einem Beteiligten, der sich zur Hauptsache nicht geäußert hat und sich hierauf beruft, das verfahrenseinleitende Dokument nicht ordnungsgemäß oder nicht so rechtzeitig mitgeteilt worden ist, dass er seine Rechte wahrnehmen konnte).

Out of scope: Abs. 1 Nr. 1 (Zuständigkeit), Nr. 3 (Unvereinbarkeit) and Nr. 4 (Ordre public), Abs. 2 (Ehesachen), Abs. 3 (Lebenspartnerschaftssachen), Abs. 4 (Familienstreitsachen und Lebenspartnerschaftsangelegenheiten ohne Gegenseitigkeit) and Abs. 5 (keine Überprüfung der Gesetzmäßigkeit). The other Nummern are not modelled here, so `Silent` below does not mean that recognition is granted under them.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `merits_not_addressed` (trigger) | BOOL | `einem Beteiligten, der sich zur Hauptsache nicht geäußert hat` | `meritsNotAddressed` |
| `invokes_service_defect` | BOOL | `und sich hierauf beruft` | `invokesServiceDefect` |
| `initiating_document_defective` | BOOL | `das verfahrenseinleitende Dokument nicht ordnungsgemäß oder nicht so rechtzeitig mitgeteilt worden ist, dass er seine Rechte wahrnehmen konnte` | `initiatingDocumentDefective` |

No element is an integer: the slice states no period, amount or count for Nr. 2. The consequence (`ist ausgeschlossen`) is not an input element. `Holds` means that the conditions of Nr. 2 are met and the exclusion applies under Nr. 2. The disjunction `ordnungsgemäß oder nicht so rechtzeitig` is kept within one element, and the seat questions cover both alternatives.

## Verdict rule

- **`Holds`:** the trigger holds, `invokes_service_defect` holds and `initiating_document_defective` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the party does not invoke Nr. 2 or the document was properly and timely communicated.
- **`Silent`:** the trigger fails. The party addressed the merits, so Nr. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS109`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the document properly communicated (`Negated`) versus with the defect present (`Holds`). Only `initiating_document_defective` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions of Nr. 2.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Beteiligter, der sich auf den Anerkennungsversagungsgrund beruft) and `seats/party_b.json` (Gegenseite des Anerkennungsverfahrens). `tests/mirror_cases.json` holds eight cases, one per Boolean vector: `Holds`, `Negated` (one condition missing, with the trigger present) and `Silent` (trigger absent). The isolated flips from the `Holds` vector give `Silent` for the trigger and `Negated` for each of the two other elements.

## Scope and limits

The verdict only states whether the conditions of Nr. 2 are met in the input facts. It does not model how the facts are established, what counts as a proper or timely communication in a given case, or the procedure for the recognition decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

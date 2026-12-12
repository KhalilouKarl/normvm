# FamFG § 10 — Bevollmächtigte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 10, 125964, 128844, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Soweit eine Vertretung durch Rechtsanwälte nicht geboten ist, können die Beteiligten das Verfahren selbst betreiben.</P><P>(2) Die Beteiligten können sich durch einen Rechtsanwalt als Bevollmächtigten vertreten lassen. Darüber hinaus sind als Bevollmächtigte, soweit eine Vertretung durch Rechtsanwälte nicht geboten ist, vertretungsbefugt nur <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Beschäftigte des Beteiligten oder eines mit ihm verbundenen Unternehmens (§ 15 des Aktiengesetzes); Behörden und juristische Personen des öffentlichen Rechts einschließlich der von ihnen zur Erfüllung ihrer öffentlichen Aufgaben gebildeten Zusammenschlüsse können sich auch durch Beschäftigte anderer Behörden oder juristischer Personen des öffentlichen Rechts einschließlich der von ihnen zur Erfüllung ihrer öffentlichen Aufgaben gebildeten Zusammenschlüsse vertreten lassen;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">volljährige Familienangehörige (§ 15 der Abgabenordnung, § 11 des Lebenspartnerschaftsgesetzes), Personen mit Befähigung zum Richteramt und die Beteiligten, wenn die Vertretung nicht im Zusammenhang mit einer entgeltlichen Tätigkeit steht;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Notare.</LA></DD></DL></P><P>(3) Das Gericht weist Bevollmächtigte, die nicht nach Maßgabe des Absatzes 2 vertretungsbefugt sind, durch unanfechtbaren Beschluss zurück. Verfahrenshandlungen, die ein nicht vertretungsbefugter Bevollmächtigter bis zu seiner Zurückweisung vorgenommen hat, und Zustellungen oder Mitteilungen an diesen Bevollmächtigten sind wirksam. Das Gericht kann den in Absatz 2 Satz 2 Nr. 1 und 2 bezeichneten Bevollmächtigten durch unanfechtbaren Beschluss die weitere Vertretung untersagen, wenn sie nicht in der Lage sind, das Sach- und Streitverhältnis sachgerecht darzustellen.</P><P>(4) Vor dem Bundesgerichtshof müssen sich die Beteiligten, außer im Verfahren über die Ausschließung und Ablehnung von Gerichtspersonen und im Verfahren über die Verfahrenskostenhilfe, durch einen beim Bundesgerichtshof zugelassenen Rechtsanwalt vertreten lassen. Behörden und juristische Personen des öffentlichen Rechts einschließlich der von ihnen zur Erfüllung ihrer öffentlichen Aufgaben gebildeten Zusammenschlüsse können sich durch eigene Beschäftigte mit Befähigung zum Richteramt oder durch Beschäftigte mit Befähigung zum Richteramt anderer Behörden oder juristischer Personen des öffentlichen Rechts einschließlich der von ihnen zur Erfüllung ihrer öffentlichen Aufgaben gebildeten Zusammenschlüsse vertreten lassen. Für die Beiordnung eines Notanwaltes gelten die §§ 78b und 78c der Zivilprozessordnung entsprechend.</P><P>(5) Richter dürfen nicht als Bevollmächtigte vor dem Gericht auftreten, dem sie angehören.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 10 Abs. 2 Satz 2 Nr. 2** (Bevollmächtigte, die ohne Vertretungszwang durch Rechtsanwälte vertretungsbefugt sind). The rule is engaged by `Darüber hinaus sind als Bevollmächtigte, soweit eine Vertretung durch Rechtsanwälte nicht geboten ist, vertretungsbefugt nur` and Nr. 2 (`volljährige Familienangehörige (§ 15 der Abgabenordnung, § 11 des Lebenspartnerschaftsgesetzes), Personen mit Befähigung zum Richteramt und die Beteiligten, wenn die Vertretung nicht im Zusammenhang mit einer entgeltlichen Tätigkeit steht;`).

Out of scope: Abs. 1 (self-representation), Abs. 2 Satz 1 (representation by a lawyer), Abs. 2 Satz 2 Nr. 1 (employees of a party or of an affiliated company, and of public authorities) and Nr. 3 (Notare), Abs. 3 (rejection of representatives and the power to prohibit further representation), Abs. 4 (representation before the Bundesgerichtshof) and Abs. 5 (judges acting before their own court). The § 15 AO, § 11 LPartG and § 15 AktG references appear only as cross-references and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `representation_by_lawyer_not_required` (trigger) | BOOL | `soweit eine Vertretung durch Rechtsanwälte nicht geboten ist` (Abs. 2 Satz 2) | `representationByLawyerNotRequired` |
| `representative_is_listed_person` | BOOL | `volljährige Familienangehörige …, Personen mit Befähigung zum Richteramt und die Beteiligten` (Nr. 2, the three alternatives together) | `representativeIsListedPerson` |
| `representation_not_paid_activity` | BOOL | `wenn die Vertretung nicht im Zusammenhang mit einer entgeltlichen Tätigkeit steht` (Nr. 2) | `representationNotPaidActivity` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`vertretungsbefugt`) is not an input element. `Holds` means that the conditions of Abs. 2 Satz 2 Nr. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `representative_is_listed_person` holds and `representation_not_paid_activity` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the representative is not one of the listed persons, or the representation is connected with a paid activity.
- **`Silent`:** the trigger fails, so lawyer representation is required and Abs. 2 Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS10`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same representation with all conditions met, `Holds`, versus the same representation where the representative is not a listed person, `Negated`. Only `representative_is_listed_person` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both Nr. 2 conditions.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/beteiligter.json` (Beteiligter, the represented party) and `seats/gericht.json` (Gericht, which under Abs. 3 rejects representatives who are not authorised). Each seat question covers all three alternatives of `representative_is_listed_person`. `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (not listed and paid), `Silent` (trigger absent, all false), and isolated flips from the `Holds` vector (trigger flip gives `Silent`, the listed-person flip and the paid-activity flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 Nr. 2 are met in the input facts. It does not model how the facts are established, whether a representative is in fact an adult family member, a person qualified for judicial office or a party, whether an activity is paid, or the procedural consequences of a rejection under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

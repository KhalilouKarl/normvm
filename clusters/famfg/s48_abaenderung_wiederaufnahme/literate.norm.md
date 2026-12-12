# FamFG § 48 — Abänderung und Wiederaufnahme

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 48, 177191, 178035, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht des ersten Rechtszugs kann eine rechtskräftige Endentscheidung mit Dauerwirkung aufheben oder ändern, wenn sich die zugrunde liegende Sach- oder Rechtslage nachträglich wesentlich geändert hat. In Verfahren, die nur auf Antrag eingeleitet werden, erfolgt die Aufhebung oder Abänderung nur auf Antrag.</P><P>(2) Ein rechtskräftig beendetes Verfahren kann in entsprechender Anwendung der Vorschriften des Buches 4 der Zivilprozessordnung wiederaufgenommen werden.</P><P>(3) Gegen einen Beschluss, durch den die Genehmigung für ein Rechtsgeschäft erteilt oder verweigert wird, findet eine Wiedereinsetzung in den vorigen Stand, eine Rüge nach § 44, eine Abänderung oder eine Wiederaufnahme nicht statt, wenn die Genehmigung oder deren Verweigerung einem Dritten gegenüber wirksam geworden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48 Abs. 1** (Aufhebung oder Abänderung einer rechtskräftigen Endentscheidung mit Dauerwirkung durch das Gericht des ersten Rechtszugs). Sentence 1 carries the trigger and the change condition. Sentence 2 (`In Verfahren, die nur auf Antrag eingeleitet werden, erfolgt die Aufhebung oder Abänderung nur auf Antrag.`) carries the application requirement. The consequence (`aufheben oder ändern`) is not an input element.

Out of scope: Abs. 2 (Wiederaufnahme of a finally concluded proceeding, by reference to Buch 4 ZPO) and Abs. 3 (Genehmigungsbeschluss and exclusion of remedies vis-à-vis third parties). The subject of the norm (`Das Gericht des ersten Rechtszugs`) is not modelled as an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `final_permanent_decision` (trigger) | BOOL | `eine rechtskräftige Endentscheidung mit Dauerwirkung` | `finalPermanentDecision` |
| `substantial_change` | BOOL | `wenn sich die zugrunde liegende Sach- oder Rechtslage nachträglich wesentlich geändert hat` | `substantialChange` |
| `application_requirement_met` | BOOL | `In Verfahren, die nur auf Antrag eingeleitet werden, erfolgt die Aufhebung oder Abänderung nur auf Antrag` | `applicationRequirementMet` |

No element is an integer: the slice states no amount, period or count for this subsection.

The application sentence is modelled as one combined condition, because it is a disjunction (the proceeding is not application-only, or an application has been made). A disjunction cannot be isolated by flipping a single one of its two sub-facts from a Holds vector, so the two sub-facts are not separate elements.

## Verdict rule

- **`Holds`:** `final_permanent_decision`, `substantial_change` and `application_requirement_met` all hold.
- **`Negated`:** the trigger holds but `substantial_change` or `application_requirement_met` fails.
- **`Silent`:** the trigger fails. No final decision with lasting effect is at issue, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS48`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same decision with the application requirement met and a material change, `Holds`, versus the same decision without a material change, `Negated`. Only `substantial_change` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). The seat question for `application_requirement_met` covers both statutory alternatives (proceeding initiated ex officio, or an application made). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (trigger absent), and one isolated flip per element from the `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether a decision is in fact final or has lasting effect, the court's competence, or the procedural consequences of an amendment.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

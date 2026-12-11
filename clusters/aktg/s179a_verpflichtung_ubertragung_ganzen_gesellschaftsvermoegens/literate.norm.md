# AktG § 179a — Verpflichtung zur Übertragung des ganzen Gesellschaftsvermögens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 179a, 400414, 401667, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ein Vertrag, durch den sich eine Aktiengesellschaft zur Übertragung des ganzen Gesellschaftsvermögens verpflichtet, ohne daß die Übertragung unter die Vorschriften des Umwandlungsgesetzes fällt, bedarf auch dann eines Beschlusses der Hauptversammlung nach § 179, wenn damit nicht eine Änderung des Unternehmensgegenstandes verbunden ist. Die Satzung kann nur eine größere Kapitalmehrheit bestimmen.</P><P>(2) Der Vertrag ist von der Einberufung der Hauptversammlung an, die über die Zustimmung beschließen soll, in dem Geschäftsraum der Gesellschaft zur Einsicht der Aktionäre auszulegen. Auf Verlangen ist jedem Aktionär unverzüglich eine Abschrift zu erteilen. Die Verpflichtungen nach den Sätzen 1 und 2 entfallen, wenn der Vertrag für denselben Zeitraum über die Internetseite der Gesellschaft zugänglich ist. In der Hauptversammlung ist der Vertrag zugänglich zu machen. Der Vorstand hat ihn zu Beginn der Verhandlung zu erläutern. Der Niederschrift ist er als Anlage beizufügen.</P><P>(3) Wird aus Anlaß der Übertragung des Gesellschaftsvermögens die Gesellschaft aufgelöst, so ist der Anmeldung der Auflösung der Vertrag in Ausfertigung oder öffentlich beglaubigter Abschrift beizufügen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 179a Abs. 2 Satz 1 and Satz 3** (Auslegung des Vertrags in den Geschäftsräumen der Gesellschaft und Entfall dieser Pflicht bei Zugänglichkeit über die Internetseite). The contract conditions of **Abs. 1 Satz 1** enter as the trigger, because Abs. 2 refers to `Der Vertrag`, the contract described in Abs. 1.

Abs. 1 was not modelled as the operative rule: Abs. 1 Satz 1 carries only two conditions (the whole-assets contract and the UmwG exclusion), which give four Boolean vectors and cannot support six distinct test vectors. Abs. 1 Satz 1 is therefore used only as trigger.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `whole_assets_contract` (trigger part) | BOOL | `Ein Vertrag, durch den sich eine Aktiengesellschaft zur Übertragung des ganzen Gesellschaftsvermögens verpflichtet` (Abs. 1 Satz 1) | trigger |
| `outside_umwg` (trigger part) | BOOL | `ohne daß die Übertragung unter die Vorschriften des Umwandlungsgesetzes fällt` (Abs. 1 Satz 1) | trigger |
| `website_access_same_period` | BOOL | `Die Verpflichtungen nach den Sätzen 1 und 2 entfallen, wenn der Vertrag für denselben Zeitraum über die Internetseite der Gesellschaft zugänglich ist.` (Abs. 2 Satz 3) | exception, negated in `holds` |

The statutory duty in Abs. 2 Satz 1 (`in dem Geschäftsraum der Gesellschaft zur Einsicht der Aktionäre auszulegen`) is the consequence and is not an input element. `Holds` means that this duty applies to the contract; `Negated` means that the contract is in scope but the Satz 3 exception applies.

No element is an integer: the slice states no amount, period in days or count for this subsection. The period of Satz 3 (`für denselben Zeitraum`) is not a number and is kept inside the BOOL element.

## Verdict rule

- **Trigger:** `whole_assets_contract` and `outside_umwg` both hold (`trigger` = `all` of the two elements).
- **`Holds`:** the trigger holds and `website_access_same_period` does not hold (`holds` = `all` of the two trigger elements and `not` of the exception).
- **`Negated`:** the trigger holds and the Satz 3 exception applies (`website_access_same_period` holds).
- **`Silent`:** the trigger fails, i.e. no whole-assets contract, or the transfer falls under the Umwandlungsgesetz. § 179a Abs. 2 is then not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS179a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contract outside UmwG, `Holds`, versus the same contract with the Satz 3 website exception present, `Negated`. Only `website_access_same_period` differs.
- `holds_requires_all_elements`: `Holds` forces both trigger elements and the absence of the exception.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesellschaft.json` (Aktiengesellschaft, management board) and `seats/aktionaer.json` (Shareholder). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (website exception), three `Silent` cases (no contract, UmwG applies, all absent) and one `Silent` case with the exception present but no contract. The isolated flips from the `Holds` vector are: `whole_assets_contract` gives `Silent` (AKTG179A-C3), `outside_umwg` gives `Silent` (AKTG179A-C4), and `website_access_same_period` gives `Negated` (AKTG179A-C2).

## Scope and limits

- Out of scope: the Hauptversammlungsbeschluss requirement of Abs. 1 Satz 1 (`bedarf auch dann eines Beschlusses der Hauptversammlung nach § 179`) and the capital-majority sentence of Abs. 1 Satz 2.
- Out of scope in Abs. 2: the timing rule (`von der Einberufung der Hauptversammlung an`), the copy right on request (Satz 2), the availability at the general meeting and the explanation and annex duties (Satz 4 to 6).
- Out of scope: Abs. 3 (dissolution and filing of the contract).
- The verdict only states whether the conditions of Abs. 2 Satz 1 and Satz 3 are met in the input facts. It does not model how the facts are established or the register procedure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

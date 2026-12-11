# BauNVO § 14 — Nebenanlagen; Anlagen zur Nutzung solarer Strahlungsenergie und Kraft-Wärme-Kopplungsanlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 14, 44265, 46840, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Außer den in den §§ 2 bis 13 genannten Anlagen sind auch untergeordnete Nebenanlagen und Einrichtungen zulässig, die dem Nutzungszweck der in dem Baugebiet gelegenen Grundstücke oder des Baugebiets selbst dienen und die seiner Eigenart nicht widersprechen. Soweit nicht bereits in den Baugebieten nach dieser Verordnung Einrichtungen und Anlagen für die Tierhaltung, einschließlich der Kleintiererhaltungszucht, zulässig sind, gehören zu den untergeordneten Nebenanlagen und Einrichtungen im Sinne des Satzes 1 auch solche für die Kleintierhaltung. Zu den untergeordneten Nebenanlagen und Einrichtungen im Sinne des Satzes 1 gehören auch Anlagen zur Erzeugung von Strom oder Wärme aus erneuerbaren Energien. Im Bebauungsplan kann die Zulässigkeit der Nebenanlagen und Einrichtungen eingeschränkt oder ausgeschlossen werden.</P><P>(1a) In den Baugebieten nach den §§ 2 bis 11 sind Nebenanlagen, die der öffentlichen Versorgung mit Telekommunikationsdienstleistungen dienen, zulässig; Absatz 1 Satz 4 gilt entsprechend.</P><P>(2) Die der Versorgung der Baugebiete mit Elektrizität, Gas, Wärme und Wasser sowie zur Ableitung von Abwasser dienenden Nebenanlagen können in den Baugebieten als Ausnahme zugelassen werden, auch soweit für sie im Bebauungsplan keine besonderen Flächen festgesetzt sind. Dies gilt auch für fernmeldetechnische Nebenanlagen sowie für Anlagen für erneuerbare Energien, soweit nicht Absatz 1 Satz 1 oder Absatz 1a Anwendung findet.</P><P>(3) Soweit baulich untergeordnete Anlagen zur Nutzung solarer Strahlungsenergie in, an oder auf Dach- und Außenwandflächen oder Kraft-Wärme-Kopplungsanlagen innerhalb von Gebäuden nicht bereits nach den §§ 2 bis 13 zulässig sind, gelten sie auch dann als Anlagen im Sinne des Absatzes 1 Satz 1, wenn die erzeugte Energie vollständig oder überwiegend in das öffentliche Netz eingespeist wird. In Gewerbe-, Industrie- und sonstigen Sondergebieten gilt Satz 1 auch für sonstige baulich untergeordnete Anlagen zur Nutzung solarer Strahlungsenergie.</P><P>(4) In einem Gebiet nach § 11 Absatz 2 für Anlagen, die der Nutzung solarer Strahlungsenergie dienen, sind Anlagen zur Herstellung oder Speicherung von Wasserstoff zulässig, wenn die Voraussetzungen entsprechend § 249a Absatz 4 gegeben sind. In Gewerbe- und Industriegebieten gilt Satz 1 entsprechend, wenn dort eine Anlage, die der Nutzung solarer Strahlungsenergie dient und die keine Nebenanlage im Sinne dieser Vorschrift ist, tatsächlich vorhanden ist. Absatz 1 Satz 4 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 14 **Abs. 3 Satz 1** (deemed Anlagen under Abs. 1 Satz 1 for subordinate solar and CHP installations). Out of scope: Abs. 1, Abs. 1a, Abs. 2, Abs. 3 Satz 2 (Gewerbe-, Industrie- und Sondergebiete), and Abs. 4.

| Element id | Kind | Statutory words (verbatim slice) | Role |
|---|---|---|---|
| `solar_untergeordnet` | BOOL | "baulich untergeordnete Anlagen zur Nutzung solarer Strahlungsenergie" | trigger |
| `lage_dach_aussenwand_oder_kwk` | BOOL | "in, an oder auf Dach- und Außenwandflächen oder Kraft-Wärme-Kopplungsanlagen innerhalb von Gebäuden" | condition |
| `nicht_bereits_2_bis_13_zulaessig` | BOOL | "nicht bereits nach den §§ 2 bis 13 zulässig" | condition |
| `einspeisung_vollst_oder_ueberwiegend` | BOOL | "die erzeugte Energie vollständig oder überwiegend in das öffentliche Netz eingespeist wird" | condition |

The consequence "gelten sie auch dann als Anlagen im Sinne des Absatzes 1 Satz 1" is not an element. It is the verdict `Holds`.

## Verdict rule

- **`Silent`:** `solar_untergeordnet` is false. The norm is not engaged.
- **`Holds`:** `solar_untergeordnet` is true and the three conditions `lage_dach_aussenwand_oder_kwk`, `nicht_bereits_2_bis_13_zulaessig` and `einspeisung_vollst_oder_ueberwiegend` are all true.
- **`Negated`:** `solar_untergeordnet` is true and at least one of the three conditions is false.

Integer elements: none. The slice states no numeric threshold.

## Witnesses

`core.lean` (namespace `NormVM.Clusters.BaunvoS14`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same installation with and without grid feed-in (`factsHolds` versus `factsNoFeed`). The verdict changes from `Holds` to `Negated` and the other elements are equal.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: Holds, Silent, one isolated Negated per condition, and one case with two failing conditions (Negated).

## Opposing seats

`seats/bauaufsicht.json` (reviewing building authority) and `seats/bauherr.json` (builder and operator). Both map the same four core fields. Each question covers every statutory alternative of its element, including "in, an oder auf" roof and exterior-wall surfaces and combined heat and power installations inside buildings, and "vollständig oder überwiegend" for grid feed-in.

## Scope limits

- Only Abs. 3 Satz 1 is modelled. The subsection's "soweit ... nicht bereits nach den §§ 2 bis 13 zulässig" is modelled as one condition, and its consequence as `Holds`.
- The Gewerbe-, Industrie- und Sondergebiete extension in Abs. 3 Satz 2 is not modelled.
- Whether a given installation is "baulich untergeordnet" or lies in a particular area type is not decided by this cluster. Those are Boolean inputs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

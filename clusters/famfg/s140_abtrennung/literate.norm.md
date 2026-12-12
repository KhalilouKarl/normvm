# FamFG § 140 — Abtrennung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 140, 289075, 291291, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Wird in einer Unterhaltsfolgesache oder Güterrechtsfolgesache außer den Ehegatten eine weitere Person Beteiligter des Verfahrens, ist die Folgesache abzutrennen.</P><P>(2) Das Gericht kann eine Folgesache vom Verbund abtrennen. Dies ist nur zulässig, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>in einer Versorgungsausgleichsfolgesache oder Güterrechtsfolgesache vor der Auflösung der Ehe eine Entscheidung nicht möglich ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA>in einer Versorgungsausgleichsfolgesache das Verfahren ausgesetzt ist, weil ein Rechtsstreit über den Bestand oder die Höhe eines Anrechts vor einem anderen Gericht anhängig ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA>in einer Kindschaftsfolgesache das Gericht dies aus Gründen des Kindeswohls für sachgerecht hält oder das Verfahren ausgesetzt ist,</LA></DD><DT>4.</DT><DD Font="normal"><LA>seit der Rechtshängigkeit des Scheidungsantrags ein Zeitraum von drei Monaten verstrichen ist, beide Ehegatten die erforderlichen Mitwirkungshandlungen in der Versorgungsausgleichsfolgesache vorgenommen haben und beide übereinstimmend deren Abtrennung beantragen oder</LA></DD><DT>5.</DT><DD Font="normal"><LA>sich der Scheidungsausspruch so außergewöhnlich verzögern würde, dass ein weiterer Aufschub unter Berücksichtigung der Bedeutung der Folgesache eine unzumutbare Härte darstellen würde, und ein Ehegatte die Abtrennung beantragt.</LA></DD></DL></P><P>(3) Im Fall des Absatzes 2 Nr. 3 kann das Gericht auf Antrag eines Ehegatten auch eine Unterhaltsfolgesache abtrennen, wenn dies wegen des Zusammenhangs mit der Kindschaftsfolgesache geboten erscheint.</P><P>(4) In den Fällen des Absatzes 2 Nr. 4 und 5 bleibt der vor Ablauf des ersten Jahres seit Eintritt des Getrenntlebens liegende Zeitraum außer Betracht. Dies gilt nicht, sofern die Voraussetzungen des § 1565 Abs. 2 des Bürgerlichen Gesetzbuchs vorliegen.</P><P>(5) Der Antrag auf Abtrennung kann zur Niederschrift der Geschäftstelle oder in der mündlichen Verhandlung zur Niederschrift des Gerichts gestellt werden.</P><P>(6) Die Entscheidung erfolgt durch gesonderten Beschluss; sie ist nicht selbständig anfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 140 Abs. 2 Nr. 4** (Abtrennung einer Folgesache vom Verbund). Abs. 2 Satz 2 lists the alternatives under which separation is permitted (`Dies ist nur zulässig, wenn`). This cluster models only Nr. 4, the alternative with three months, cooperation and a joint request. Nr. 4 is followed by `oder` and Nr. 5; Nr. 5 is out of scope.

The discretionary consequence (`Das Gericht kann eine Folgesache vom Verbund abtrennen`) is not an input element. `Holds` means that the Nr. 4 conditions are met for the Folgesache in the input facts. It does not mean that separation is ordered or that the other alternatives are absent.

Out of scope: Abs. 1 (mandatory separation for a further party in Unterhalts- or Güterrechtsfolgesachen), Abs. 2 Nr. 1, 2, 3 and 5, Abs. 3 (Unterhaltsfolgesache with Kindschaftsfolgesache), Abs. 4 (the period before the first year of Getrenntleben is not counted for Nr. 4 and 5, and the exception by reference to § 1565 Abs. 2 BGB), Abs. 5 (form of the application) and Abs. 6 (the decision by separate order).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `va_folgesache` (trigger) | BOOL | `in der Versorgungsausgleichsfolgesache` (Nr. 4) | `vaFolgesache` |
| `three_months_elapsed` | BOOL | `seit der Rechtshängigkeit des Scheidungsantrags ein Zeitraum von drei Monaten verstrichen ist` | `threeMonthsElapsed` |
| `both_spouses_cooperated` | BOOL | `beide Ehegatten die erforderlichen Mitwirkungshandlungen in der Versorgungsausgleichsfolgesache vorgenommen haben` | `bothSpousesCooperated` |
| `both_request_separation` | BOOL | `beide übereinstimmend deren Abtrennung beantragen` | `bothRequestSeparation` |

No element is an integer. The period is stated in months (`drei Monaten`), so it is modelled as the BOOL element `three_months_elapsed`, not as a DAYS value. No threshold is taken from outside the slice.

## Verdict rule

- **`Holds`:** the trigger holds and `three_months_elapsed`, `both_spouses_cooperated` and `both_request_separation` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one Nr. 4 condition fails. Example: `Negated` with the three-month period not elapsed (`factsNoThreeMonths`).
- **`Silent`:** the trigger fails. The Folgesache is not a Versorgungsausgleichsfolgesache, so Nr. 4 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS140`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Versorgungsausgleichsfolgesache with all Nr. 4 conditions met, `Holds`, versus the same case with the three-month period not elapsed, `Negated`. Only `three_months_elapsed` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and every Nr. 4 condition.
- `silent_requires_no_va_folgesache`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner), both spouses. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (not a Versorgungsausgleichsfolgesache, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the three Nr. 4 flips give `Negated`).

## Scope and limits

The verdict only states whether the Nr. 4 conditions are met in the input facts. It does not model how the facts are established, the calculation of the three-month period under Abs. 4, the other alternatives of Abs. 2, or the procedural consequences of a separation.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

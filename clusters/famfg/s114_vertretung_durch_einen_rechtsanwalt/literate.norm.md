# FamFG § 114 — Vertretung durch einen Rechtsanwalt; Vollmacht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 114, 261537, 263852, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Vor dem Familiengericht und dem Oberlandesgericht müssen sich die Ehegatten in Ehesachen und Folgesachen und die Beteiligten in selbständigen Familienstreitsachen durch einen Rechtsanwalt vertreten lassen.</P><P>(2) Vor dem Bundesgerichtshof müssen sich die Beteiligten durch einen bei dem Bundesgerichtshof zugelassenen Rechtsanwalt vertreten lassen.</P><P>(3) Behörden und juristische Personen des öffentlichen Rechts einschließlich der von ihnen zur Erfüllung ihrer öffentlichen Aufgaben gebildeten Zusammenschlüsse können sich durch eigene Beschäftigte oder Beschäftigte anderer Behörden oder juristischer Personen des öffentlichen Rechts einschließlich der von ihnen zur Erfüllung ihrer öffentlichen Aufgaben gebildeten Zusammenschlüsse vertreten lassen. Vor dem Bundesgerichtshof müssen die zur Vertretung berechtigten Personen die Befähigung zum Richteramt haben.</P><P>(4) Der Vertretung durch einen Rechtsanwalt bedarf es nicht <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Verfahren der einstweiligen Anordnung,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in Unterhaltssachen für Beteiligte, die durch das Jugendamt als Beistand, Vormund oder Ergänzungspfleger vertreten sind,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">für die Zustimmung zur Scheidung und zur Rücknahme des Scheidungsantrags und für den Widerruf der Zustimmung zur Scheidung,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">für einen Antrag auf Abtrennung einer Folgesache von der Scheidung,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">im Verfahren über die Verfahrenskostenhilfe,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">in den Fällen des § 78 Abs. 3 der Zivilprozessordnung sowie</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">für den Antrag auf Durchführung des Versorgungsausgleichs nach § 3 Abs. 3 des Versorgungsausgleichsgesetzes und die Erklärungen zum Wahlrecht nach § 15 Abs. 1 und 3 sowie nach § 19 Absatz 2 Nummer 5 des Versorgungsausgleichsgesetzes.</LA></DD></DL></P><P>(5) Der Bevollmächtigte in Ehesachen bedarf einer besonderen auf das Verfahren gerichteten Vollmacht. Die Vollmacht für die Scheidungssache erstreckt sich auch auf die Folgesachen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 114 Abs. 1** (Vertretungspflicht vor dem Familiengericht und dem Oberlandesgericht). Abs. 1 is the only subsection with a Boolean rule over the court and the case type. The other subsections are out of scope: Abs. 2 (Bundesgerichtshof, admission of the lawyer), Abs. 3 (representation of authorities and legal persons under public law), Abs. 4 (exceptions to the lawyer requirement, nos. 1 to 7), Abs. 5 (special power of attorney in Ehesachen). Abs. 4 is not modelled as an exception element, so the verdict describes only the requirement of Abs. 1.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `vor_familiengericht_oder_olg` (trigger) | BOOL | `Vor dem Familiengericht und dem Oberlandesgericht` | `vorFamiliengerichtOderOlg` |
| `ehesache_oder_folgesache` | BOOL | `die Ehegatten in Ehesachen und Folgesachen` | `ehesacheOderFolgesache` |
| `selbstaendige_familienstreitsache` | BOOL | `die Beteiligten in selbständigen Familienstreitsachen` | `selbstaendigeFamilienstreitsache` |

The two case-type elements are alternatives: the slice names Ehesachen and Folgesachen (for Ehegatten) and selbständige Familienstreitsachen (for Beteiligte) as separate categories, and `holds` requires at least one of them. No element is an integer: the slice states no amount, period or count. The consequence (`müssen sich ... durch einen Rechtsanwalt vertreten lassen`) is not an input element. `Holds` means that the requirement of Abs. 1 applies.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `ehesache_oder_folgesache` and `selbstaendige_familienstreitsache` holds (`holds` = `all` of the trigger and `any` of the two case-type elements).
- **`Negated`:** the trigger holds but neither case type applies, for example a proceeding before the Familiengericht that is neither an Ehesache, a Folgesache nor a selbständige Familienstreitsache. Abs. 1 is then not engaged.
- **`Silent`:** the trigger fails. The proceeding is not before the Familiengericht or the Oberlandesgericht, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS114`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: an Ehesache before the Familiengericht (`Holds`) versus the same proceeding without the Ehesache or Folgesache character (`Negated`). Only `ehesache_oder_folgesache` differs.
- `holds_requires_trigger_and_case_type`: `Holds` forces the trigger and at least one case-type element.
- `silent_requires_no_court`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` and `seats/antragsgegner.json`. `tests/mirror_cases.json` holds seven cases: `Holds` for each case-type alternative and for both, `Negated` (court applies, no case type), `Silent` (all false), and the isolated flips: the trigger flip from each `Holds` vector gives `Silent`, and the case-type flip gives `Negated`. The case-type flip from `selbstaendige_familienstreitsache` and from `ehesache_oder_folgesache` both reach the vector (true, false, false), so one `Negated` vector serves both isolated flips and no duplicate vector is written.

## Scope and limits

The verdict only states whether the requirement of Abs. 1 applies to the input facts. It does not model the exceptions of Abs. 4, the representation of authorities under Abs. 3, the procedural consequences of a missing representative, or how the facts are established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

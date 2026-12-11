# EStG § 32a — Einkommensteuertarif

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 32a, 671677, 675101, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Die tarifliche Einkommensteuer bemisst sich nach dem auf volle Euro abgerundeten zu versteuernden Einkommen. <SUP class="Rec">2</SUP>Sie beträgt ab dem Veranlagungszeitraum 2026 vorbehaltlich der §§ 32b, 32d, 34, 34a, 34b und 34c jeweils in Euro für zu versteuernde Einkommen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bis 12 348 Euro (Grundfreibetrag):</LA><LA Size="normal">0;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">von 12 349 Euro bis 17 799 Euro:</LA><LA Size="normal">(914,51 • y + 1 400) • y;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">von 17 800 Euro bis 69 878 Euro:</LA><LA Size="normal">(173,10 • z + 2 397) • z + 1 034,87;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">von 69 879 Euro bis 277 825 Euro:</LA><LA Size="normal">0,42 • x – 11 135,63;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">von 277 826 Euro an:</LA><LA Size="normal">0,45 • x – 19 470,38.</LA></DD></DL><SUP class="Rec">3</SUP>Die Größe „y“ ist ein Zehntausendstel des den Grundfreibetrag übersteigenden Teils des auf einen vollen Euro-Betrag abgerundeten zu versteuernden Einkommens. <SUP class="Rec">4</SUP>Die Größe „z“ ist ein Zehntausendstel des 17 799 Euro übersteigenden Teils des auf einen vollen Euro-Betrag abgerundeten zu versteuernden Einkommens. <SUP class="Rec">5</SUP>Die Größe „x“ ist das auf einen vollen Euro-Betrag abgerundete zu versteuernde Einkommen. <SUP class="Rec">6</SUP>Der sich ergebende Steuerbetrag ist auf den nächsten vollen Euro-Betrag abzurunden.</P><P>(2) bis (4) (weggefallen)</P><P>(5) Bei Ehegatten, die nach den §§ 26, 26b zusammen zur Einkommensteuer veranlagt werden, beträgt die tarifliche Einkommensteuer vorbehaltlich der §§ 32b, 32d, 34, 34a, 34b und 34c das Zweifache des Steuerbetrags, der sich für die Hälfte ihres gemeinsam zu versteuernden Einkommens nach Absatz 1 ergibt (Splitting-Verfahren).</P><P>(6) <SUP class="Rec">1</SUP>Das Verfahren nach Absatz 5 ist auch anzuwenden zur Berechnung der tariflichen Einkommensteuer für das zu versteuernde Einkommen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei einem verwitweten Steuerpflichtigen für den Veranlagungszeitraum, der dem Kalenderjahr folgt, in dem der Ehegatte verstorben ist, wenn der Steuerpflichtige und sein verstorbener Ehegatte im Zeitpunkt seines Todes die Voraussetzungen des § 26 Absatz 1 Satz 1 erfüllt haben,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei einem Steuerpflichtigen, dessen Ehe in dem Kalenderjahr, in dem er sein Einkommen bezogen hat, aufgelöst worden ist, wenn in diesem Kalenderjahr <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">der Steuerpflichtige und sein bisheriger Ehegatte die Voraussetzungen des § 26 Absatz 1 Satz 1 erfüllt haben,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">der bisherige Ehegatte wieder geheiratet hat und</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">der bisherige Ehegatte und dessen neuer Ehegatte ebenfalls die Voraussetzungen des § 26 Absatz 1 Satz 1 erfüllen.</LA></DD></DL></LA></DD></DL><SUP class="Rec">2</SUP>Voraussetzung für die Anwendung des Satzes 1 ist, dass der Steuerpflichtige nicht nach den §§ 26, 26a einzeln zur Einkommensteuer veranlagt wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 32a Abs. 6 Satz 1 Nr. 1** (Anwendung des Splitting-Verfahrens nach Abs. 5 auf das zu versteuernde Einkommen eines verwitweten Steuerpflichtigen). Satz 1 Nr. 1 carries the trigger and the § 26 Abs. 1 Satz 1 condition; Satz 2 (`Voraussetzung für die Anwendung des Satzes 1 ist, dass der Steuerpflichtige nicht nach den §§ 26, 26a einzeln zur Einkommensteuer veranlagt wird.`) is a further condition of the same rule.

Out of scope: Abs. 1 (the tariff formula with five brackets and the auxiliary sizes x, y, z, which is a computation and not a set of conditions), Abs. 2 to 4 (weggefallen), Abs. 5 (the splitting rule itself, which is the consequence here), Abs. 6 Satz 1 Nr. 2 (divorce case, a separate alternative), and the cross-references to §§ 32b, 32d, 34, 34a, 34b, 34c, 26, 26a and 26b. The calendar year (`für den Veranlagungszeitraum, der dem Kalenderjahr folgt, in dem der Ehegatte verstorben ist`) only states when the consequence applies, so it is not an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `widowed_taxpayer` (trigger) | BOOL | `bei einem verwitweten Steuerpflichtigen` (Abs. 6 Satz 1 Nr. 1) | `widowedTaxpayer` |
| `spouses_eligible_at_death` | BOOL | `wenn der Steuerpflichtige und sein verstorbener Ehegatte im Zeitpunkt seines Todes die Voraussetzungen des § 26 Absatz 1 Satz 1 erfüllt haben` | `spousesEligibleAtDeath` |
| `not_individually_assessed` | BOOL | `dass der Steuerpflichtige nicht nach den §§ 26, 26a einzeln zur Einkommensteuer veranlagt wird` (Satz 2) | `notIndividuallyAssessed` |

No element is an integer: Abs. 6 Satz 1 Nr. 1 states no amount, count or period as a condition. The consequence (`Das Verfahren nach Absatz 5 ist auch anzuwenden`) is not an input element. `Holds` means that the conditions are met and the splitting procedure applies.

## Verdict rule

- **`Holds`:** `widowed_taxpayer`, `spouses_eligible_at_death` and `not_individually_assessed` all hold (`holds` = `all` of the three).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the taxpayer is not widowed, so Abs. 6 Satz 1 Nr. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS32a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same widowed taxpayer with all conditions met, `Holds`, versus the same taxpayer assessed individually, `Negated`. Only `not_individually_assessed` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_not_widowed`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (not widowed, all false), `Negated` (both conditions failing), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 6 Satz 1 Nr. 1 and Satz 2 are met in the input facts. It does not compute the tariff amount, does not model the splitting computation of Abs. 5, and does not model the divorce or widow alternatives other than Nr. 1. It does not model how the facts are established.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

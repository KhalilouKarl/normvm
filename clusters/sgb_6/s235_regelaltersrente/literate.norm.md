# SGB 6 § 235 — Regelaltersrente

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_6, § 235, 756191, 759268, 0f5b4ad78e910cd3d626ff3c2b493088511f487f4d2df1acb05448283603174f) -->
```xml-slice
<Content><P>(1) Versicherte, die vor dem 1. Januar 1964 geboren sind, haben Anspruch auf Regelaltersrente, wenn sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Regelaltersgrenze erreicht und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die allgemeine Wartezeit erfüllt</LA></DD></DL>haben. Die Regelaltersgrenze wird frühestens mit Vollendung des 65. Lebensjahres erreicht.</P><P>(2) Versicherte, die vor dem 1. Januar 1947 geboren sind, erreichen die Regelaltersgrenze mit Vollendung des 65. Lebensjahres. Für Versicherte, die nach dem 31. Dezember 1946 geboren sind, wird die Regelaltersgrenze wie folgt angehoben: <BR/><BR/><table frame="all"><tgroup align="center" cols="4" colsep="1" rowsep="1"><colspec align="left" colname="col1" colnum="1" colwidth="100"/><colspec colname="col2" colnum="2" colwidth="100"/><colspec colname="col3" colnum="3" colwidth="60"/><colspec colname="col4" colnum="4" colwidth="60"/><tbody><row><entry align="center" morerows="1">Versicherte<BR/>Geburtsjahr</entry><entry morerows="1">Anhebung<BR/>um Monate</entry><entry nameend="col4" namest="col3" rowsep="0">auf Alter</entry></row><row><entry>Jahr</entry><entry>Monat</entry></row><row><entry>1947</entry><entry>1</entry><entry>65</entry><entry>1</entry></row><row><entry>1948</entry><entry>2</entry><entry>65</entry><entry>2</entry></row><row><entry>1949</entry><entry>3</entry><entry>65</entry><entry>3</entry></row><row><entry>1950</entry><entry>4</entry><entry>65</entry><entry>4</entry></row><row><entry>1951</entry><entry>5</entry><entry>65</entry><entry>5</entry></row><row><entry>1952</entry><entry>6</entry><entry>65</entry><entry>6</entry></row><row><entry>1953</entry><entry>7</entry><entry>65</entry><entry>7</entry></row><row><entry>1954</entry><entry>8</entry><entry>65</entry><entry>8</entry></row><row><entry>1955</entry><entry>9</entry><entry>65</entry><entry>9</entry></row><row><entry>1956</entry><entry>10</entry><entry>65</entry><entry>10</entry></row><row><entry>1957</entry><entry>11</entry><entry>65</entry><entry>11</entry></row><row><entry>1958</entry><entry>12</entry><entry>66</entry><entry>0</entry></row><row><entry>1959</entry><entry>14</entry><entry>66</entry><entry>2</entry></row><row><entry>1960</entry><entry>16</entry><entry>66</entry><entry>4</entry></row><row><entry>1961</entry><entry>18</entry><entry>66</entry><entry>6</entry></row><row><entry>1962</entry><entry>20</entry><entry>66</entry><entry>8</entry></row><row><entry>1963</entry><entry>22</entry><entry>66</entry><entry>10.</entry></row></tbody></tgroup></table><BR/>Für Versicherte, die <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">vor dem 1. Januar 1955 geboren sind und vor dem 1. Januar 2007 Altersteilzeitarbeit im Sinne der §§ 2 und 3 Abs. 1 Nr. 1 des Altersteilzeitgesetzes vereinbart haben oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Anpassungsgeld für entlassene Arbeitnehmer des Bergbaus bezogen haben,</LA></DD></DL>wird die Regelaltersgrenze nicht angehoben.</P></Content>
```

## Modelled subsection

This cluster models **§ 235 Abs. 1 Satz 1**: insured persons born before 1 January 1964 are entitled to the standard old-age pension if they have reached the standard retirement age and completed the general qualifying period. The age table of Abs. 2 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("haben Anspruch auf Regelaltersrente") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `geboren_vor_1964` (trigger) | BOOL | "Versicherte, die vor dem 1. Januar 1964 geboren sind" | Born before 1 January 1964. If false the verdict is `Silent`. |
| `regelaltersgrenze_erreicht` | BOOL | "die Regelaltersgrenze erreicht" | The standard retirement age has been reached (determined outside this cluster). |
| `wartezeit_erfuellt` | BOOL | "die allgemeine Wartezeit erfüllt" | The general qualifying period is completed. |

## Verdict rule

- **`Silent`:** the trigger `geboren_vor_1964` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`regelaltersgrenze_erreicht` and `wartezeit_erfuellt`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/versicherter.json` (Insured person) and `seats/rentenversicherung.json` (Pension insurer) map the same 3 core fields.

## Scope limits

- Only Abs. 1 Satz 1 is modelled; Abs. 1 Satz 2 and the age table of Abs. 2 are out of scope.
- Whether the retirement age is reached is taken as given.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

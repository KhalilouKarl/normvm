# AktG § 93 — Sorgfaltspflicht und Verantwortlichkeit der Vorstandsmitglieder

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 93, 187183, 191501, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Vorstandsmitglieder haben bei ihrer Geschäftsführung die Sorgfalt eines ordentlichen und gewissenhaften Geschäftsleiters anzuwenden. Eine Pflichtverletzung liegt nicht vor, wenn das Vorstandsmitglied bei einer unternehmerischen Entscheidung vernünftigerweise annehmen durfte, auf der Grundlage angemessener Information zum Wohle der Gesellschaft zu handeln. Über vertrauliche Angaben und Geheimnisse der Gesellschaft, namentlich Betriebs- oder Geschäftsgeheimnisse, die den Vorstandsmitgliedern durch ihre Tätigkeit im Vorstand bekanntgeworden sind, haben sie Stillschweigen zu bewahren.</P><P>(2) Vorstandsmitglieder, die ihre Pflichten verletzen, sind der Gesellschaft zum Ersatz des daraus entstehenden Schadens als Gesamtschuldner verpflichtet. Ist streitig, ob sie die Sorgfalt eines ordentlichen und gewissenhaften Geschäftsleiters angewandt haben, so trifft sie die Beweislast. Schließt die Gesellschaft eine Versicherung zur Absicherung eines Vorstandsmitglieds gegen Risiken aus dessen beruflicher Tätigkeit für die Gesellschaft ab, ist ein Selbstbehalt von mindestens 10 Prozent des Schadens bis mindestens zur Höhe des Eineinhalbfachen der festen jährlichen Vergütung des Vorstandsmitglieds vorzusehen.</P><P>(3) Die Vorstandsmitglieder sind namentlich zum Ersatz verpflichtet, wenn entgegen diesem Gesetz <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Einlagen an die Aktionäre zurückgewährt werden,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">den Aktionären Zinsen oder Gewinnanteile gezahlt werden,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">eigene Aktien der Gesellschaft oder einer anderen Gesellschaft gezeichnet, erworben, als Pfand genommen oder eingezogen werden,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Aktien vor der vollen Leistung des Ausgabebetrags ausgegeben werden,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Gesellschaftsvermögen verteilt wird,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">(weggefallen)</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">Vergütungen an Aufsichtsratsmitglieder gewährt werden,</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">Kredit gewährt wird,</LA></DD><DT>9.</DT><DD Font="normal"><LA Size="normal">bei der bedingten Kapitalerhöhung außerhalb des festgesetzten Zwecks oder vor der vollen Leistung des Gegenwerts Bezugsaktien ausgegeben werden.</LA></DD></DL></P><P>(4) Der Gesellschaft gegenüber tritt die Ersatzpflicht nicht ein, wenn die Handlung auf einem gesetzmäßigen Beschluß der Hauptversammlung beruht. Dadurch, daß der Aufsichtsrat die Handlung gebilligt hat, wird die Ersatzpflicht nicht ausgeschlossen. Die Gesellschaft kann erst drei Jahre nach der Entstehung des Anspruchs und nur dann auf Ersatzansprüche verzichten oder sich über sie vergleichen, wenn die Hauptversammlung zustimmt und nicht eine Minderheit, deren Anteile zusammen den zehnten Teil des Grundkapitals erreichen, zur Niederschrift Widerspruch erhebt. Die zeitliche Beschränkung gilt nicht, wenn der Ersatzpflichtige zahlungsunfähig ist und sich zur Abwendung des Insolvenzverfahrens mit seinen Gläubigern vergleicht oder wenn die Ersatzpflicht in einem Insolvenzplan geregelt wird.</P><P>(5) Der Ersatzanspruch der Gesellschaft kann auch von den Gläubigern der Gesellschaft geltend gemacht werden, soweit sie von dieser keine Befriedigung erlangen können. Dies gilt jedoch in anderen Fällen als denen des Absatzes 3 nur dann, wenn die Vorstandsmitglieder die Sorgfalt eines ordentlichen und gewissenhaften Geschäftsleiters gröblich verletzt haben; Absatz 2 Satz 2 gilt sinngemäß. Den Gläubigern gegenüber wird die Ersatzpflicht weder durch einen Verzicht oder Vergleich der Gesellschaft noch dadurch aufgehoben, daß die Handlung auf einem Beschluß der Hauptversammlung beruht. Ist über das Vermögen der Gesellschaft das Insolvenzverfahren eröffnet, so übt während dessen Dauer der Insolvenzverwalter oder der Sachwalter das Recht der Gläubiger gegen die Vorstandsmitglieder aus.</P><P>(6) Die Ansprüche aus diesen Vorschriften verjähren bei Gesellschaften, die zum Zeitpunkt der Pflichtverletzung börsennotiert sind, in zehn Jahren, bei anderen Gesellschaften in fünf Jahren.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 93 Abs. 1 Satz 2** (the safe harbour for a business decision: `Eine Pflichtverletzung liegt nicht vor, wenn das Vorstandsmitglied bei einer unternehmerischen Entscheidung vernünftigerweise annehmen durfte, auf der Grundlage angemessener Information zum Wohle der Gesellschaft zu handeln.`). Abs. 1 Satz 1 (the duty of care), Abs. 1 Satz 3 (confidentiality), Abs. 2 (liability, burden of proof, D&O deductible), Abs. 3 (payment prohibitions), Abs. 4 (waiver and shareholder resolution), Abs. 5 (creditor claims) and Abs. 6 (limitation) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `unternehmerische_entscheidung` (trigger) | BOOL | `bei einer unternehmerischen Entscheidung` | `unternehmerischeEntscheidung` |
| `vernuenftig_angenommen` | BOOL | `vernünftigerweise annehmen durfte` | `vernuenftigAngenommen` |
| `angemessene_information` | BOOL | `auf der Grundlage angemessener Information` | `angemesseneInformation` |
| `zum_wohl_der_gesellschaft` | BOOL | `zum Wohle der Gesellschaft zu handeln` | `wohlDerGesellschaft` |

No element is an integer: the slice states no amount, period or count for this sentence. The consequence (`Eine Pflichtverletzung liegt nicht vor`) is not an input element. `Holds` means that the conditions of Satz 2 are met and the safe harbour applies. `Negated` means that the trigger holds but at least one condition of Satz 2 is not met. This verdict does not establish that a Pflichtverletzung exists; it only reports whether the Satz 2 conditions are met.

## Verdict rule

- **`Holds`:** the trigger holds and all three Satz 2 conditions hold (`holds` = `all` of the four positive elements).
- **`Negated`:** the trigger holds but at least one Satz 2 condition fails.
- **`Silent`:** the trigger fails. No unternehmerische Entscheidung is at issue, so Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS93`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same business decision with all conditions met, `Holds`, versus the same decision where only `vernuenftig_angenommen` is absent, `Negated`.
- `holds_requires_all_elements`: `Holds` forces the trigger and every Satz 2 condition.
- `silent_requires_no_decision`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/gesellschaft.json` (Gesellschaft, claimant) and `seats/vorstandsmitglied.json` (Vorstandsmitglied, defendant). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (two failures), `Silent` (no business decision), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, each other flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 93 Abs. 1 Satz 2 are met in the input facts. It does not model how the facts are established, whether a Pflichtverletzung otherwise exists under Abs. 1 Satz 1, or the liability consequences under Abs. 2 to Abs. 6.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

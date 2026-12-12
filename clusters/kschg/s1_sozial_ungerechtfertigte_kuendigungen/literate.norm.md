# KSchG § 1 — Sozial ungerechtfertigte Kündigungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(kschg, § 1, 1752, 6473, e4d9da79504ba8cda7ac849b01fd4e55232223ed2c5e40d982e670cfca3abdb5) -->
```xml-slice
<Content><P>(1) Die Kündigung des Arbeitsverhältnisses gegenüber einem Arbeitnehmer, dessen Arbeitsverhältnis in demselben Betrieb oder Unternehmen ohne Unterbrechung länger als sechs Monate bestanden hat, ist rechtsunwirksam, wenn sie sozial ungerechtfertigt ist.</P><P>(2) Sozial ungerechtfertigt ist die Kündigung, wenn sie nicht durch Gründe, die in der Person oder in dem Verhalten des Arbeitnehmers liegen, oder durch dringende betriebliche Erfordernisse, die einer Weiterbeschäftigung des Arbeitnehmers in diesem Betrieb entgegenstehen, bedingt ist. Die Kündigung ist auch sozial ungerechtfertigt, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in Betrieben des privaten Rechts<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">die Kündigung gegen eine Richtlinie nach § 95 des Betriebsverfassungsgesetzes verstößt,</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">der Arbeitnehmer an einem anderen Arbeitsplatz in demselben Betrieb oder in einem anderen Betrieb des Unternehmens weiterbeschäftigt werden kann</LA></DD> </DL></LA><LA Size="normal">und der Betriebsrat oder eine andere nach dem Betriebsverfassungsgesetz insoweit zuständige Vertretung der Arbeitnehmer aus einem dieser Gründe der Kündigung innerhalb der Frist des § 102 Abs. 2 Satz 1 des Betriebsverfassungsgesetzes schriftlich widersprochen hat,</LA></DD>  <DT>2.</DT><DD Font="normal"><LA Size="normal">in Betrieben und Verwaltungen des öffentlichen Rechts<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">die Kündigung gegen eine Richtlinie über die personelle Auswahl bei Kündigungen verstößt,</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">der Arbeitnehmer an einem anderen Arbeitsplatz in derselben Dienststelle oder in einer anderen Dienststelle desselben Verwaltungszweigs an demselben Dienstort einschließlich seines Einzugsgebiets weiterbeschäftigt werden kann</LA></DD> </DL></LA><LA Size="normal">und die zuständige Personalvertretung aus einem dieser Gründe fristgerecht gegen die Kündigung Einwendungen erhoben hat, es sei denn, daß die Stufenvertretung in der Verhandlung mit der übergeordneten Dienststelle die Einwendungen nicht aufrechterhalten hat.</LA></DD>  </DL>Satz 2 gilt entsprechend, wenn die Weiterbeschäftigung des Arbeitnehmers nach zumutbaren Umschulungs- oder Fortbildungsmaßnahmen oder eine Weiterbeschäftigung des Arbeitnehmers unter geänderten Arbeitsbedingungen möglich ist und der Arbeitnehmer sein Einverständnis hiermit erklärt hat. Der Arbeitgeber hat die Tatsachen zu beweisen, die die Kündigung bedingen.</P><P>(3) Ist einem Arbeitnehmer aus dringenden betrieblichen Erfordernissen im Sinne des Absatzes 2 gekündigt worden, so ist die Kündigung trotzdem sozial ungerechtfertigt, wenn der Arbeitgeber bei der Auswahl des Arbeitnehmers die Dauer der Betriebszugehörigkeit, das Lebensalter, die Unterhaltspflichten und die Schwerbehinderung des Arbeitnehmers nicht oder nicht ausreichend berücksichtigt hat; auf Verlangen des Arbeitnehmers hat der Arbeitgeber dem Arbeitnehmer die Gründe anzugeben, die zu der getroffenen sozialen Auswahl geführt haben. In die soziale Auswahl nach Satz 1 sind Arbeitnehmer nicht einzubeziehen, deren Weiterbeschäftigung, insbesondere wegen ihrer Kenntnisse, Fähigkeiten und Leistungen oder zur Sicherung einer ausgewogenen Personalstruktur des Betriebes, im berechtigten betrieblichen Interesse liegt. Der Arbeitnehmer hat die Tatsachen zu beweisen, die die Kündigung als sozial ungerechtfertigt im Sinne des Satzes 1 erscheinen lassen.</P><P>(4) Ist in einem Tarifvertrag, in einer Betriebsvereinbarung nach § 95 des Betriebsverfassungsgesetzes oder in einer entsprechenden Richtlinie nach den Personalvertretungsgesetzen festgelegt, wie die sozialen Gesichtspunkte nach Absatz 3 Satz 1 im Verhältnis zueinander zu bewerten sind, so kann die Bewertung nur auf grobe Fehlerhaftigkeit überprüft werden.</P><P>(5) Sind bei einer Kündigung auf Grund einer Betriebsänderung nach § 111 des Betriebsverfassungsgesetzes die Arbeitnehmer, denen gekündigt werden soll, in einem Interessenausgleich zwischen Arbeitgeber und Betriebsrat namentlich bezeichnet, so wird vermutet, dass die Kündigung durch dringende betriebliche Erfordernisse im Sinne des Absatzes 2 bedingt ist. Die soziale Auswahl der Arbeitnehmer kann nur auf grobe Fehlerhaftigkeit überprüft werden. Die Sätze 1 und 2 gelten nicht, soweit sich die Sachlage nach Zustandekommen des Interessenausgleichs wesentlich geändert hat. Der Interessenausgleich nach Satz 1 ersetzt die Stellungnahme des Betriebsrates nach § 17 Abs. 3 Satz 2.</P></Content>
```

## Modelled subsection

This cluster models **§ 1 Abs. 1**: the dismissal of an employee whose employment has lasted more than six months without interruption is ineffective if it is socially unjustified. Abs. 2 to 5 (what counts as socially unjustified) are left out and the justification is a single yes/no input.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("ist rechtsunwirksam") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `kuendigung_arbeitnehmer` (trigger) | BOOL | "Die Kündigung des Arbeitsverhältnisses gegenüber einem Arbeitnehmer" | A dismissal of an employment relationship is given to an employee. |
| `wartezeit_erfuellt` (trigger) | BOOL | "in demselben Betrieb oder Unternehmen ohne Unterbrechung länger als sechs Monate bestanden hat" | The employment lasted more than six months without interruption. If false the verdict is `Silent`. BOOL workaround: 'länger als sechs Monate' is counted in months. |
| `sozial_ungerechtfertigt` | BOOL | "wenn sie sozial ungerechtfertigt ist" | The dismissal is socially unjustified. |

## Verdict rule

- **`Silent`:** the trigger (`kuendigung_arbeitnehmer` and `wartezeit_erfuellt`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `sozial_ungerechtfertigt` is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/arbeitnehmer.json` (Employee) and `seats/arbeitgeber.json` (Employer) map the same 3 core fields.

## Scope limits

- Only Abs. 1 is modelled; Abs. 2 to 5 are out of scope.
- Tenure is a yes/no input because the text counts months, not days.
- The small-business threshold of § 23 KSchG and the fiction of validity under §§ 4, 7 KSchG lie outside the slice and are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

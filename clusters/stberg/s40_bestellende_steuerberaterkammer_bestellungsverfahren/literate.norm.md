# StBerG § 40 — Bestellende Steuerberaterkammer, Bestellungsverfahren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 40, 162316, 165437, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Nach bestandener Prüfung oder nach der Befreiung von der Prüfung ist der Bewerber auf Antrag durch die zuständige Steuerberaterkammer als Steuerberater zu bestellen. Die örtliche Zuständigkeit der bestellenden Steuerberaterkammer richtet sich nach der beabsichtigten beruflichen Niederlassung des Bewerbers. Bei beabsichtigter beruflicher Niederlassung im Ausland ist für die Bestellung die Steuerberaterkammer zuständig, die den Bewerber von der Prüfung befreit hat oder die Steuerberaterkammer, in deren Kammerbezirk der Bewerber geprüft worden ist.</P><P>(2) Vor der Bestellung hat die Steuerberaterkammer zu prüfen, ob der Bewerber persönlich geeignet ist. Die Bestellung ist zu versagen, wenn der Bewerber <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nicht in geordneten wirtschaftlichen Verhältnissen lebt;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">infolge strafgerichtlicher Verurteilung die Fähigkeit zur Bekleidung öffentlicher Ämter nicht besitzt;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">aus gesundheitlichen Gründen nicht nur vorübergehend unfähig ist, den Beruf des Steuerberaters ordnungsgemäß auszuüben;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">sich so verhalten hat, dass die Besorgnis begründet ist, er werde den Berufspflichten als Steuerberater nicht genügen.</LA></DD></DL></P><P>(3) Die Bestellung ist auch zu versagen, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn eine Entscheidung nach § 39a Abs. 1 ergangen ist;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">solange der Bewerber eine Tätigkeit ausübt, die mit dem Beruf unvereinbar ist (§ 57 Abs. 4);</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">solange nicht die vorläufige Deckungszusage auf den Antrag zum Abschluss einer Berufshaftpflichtversicherung oder der Nachweis der Mitversicherung bei einem Arbeitgeber vorliegt.</LA></DD></DL></P><P>(4) Wenn es zur Entscheidung über den Versagungsgrund des Absatzes 2 Satz 2 Nummer 3 erforderlich ist, gibt die zuständige Steuerberaterkammer dem Bewerber schriftlich auf, innerhalb einer von ihr zu bestimmenden angemessenen Frist das Gutachten eines von ihr bestimmten Arztes über seinen Gesundheitszustand vorzulegen. Das Gutachten muss auf einer Untersuchung des Bewerbers und, wenn dies ein Arzt für notwendig hält, auch auf einer klinischen Beobachtung des Bewerbers beruhen. Die Kosten des Gutachtens hat der Bewerber zu tragen. Kommt der Bewerber ohne zureichenden Grund der Anordnung der Steuerberaterkammer innerhalb der gesetzten Frist nicht nach, gilt der Antrag auf Bestellung als zurückgenommen.</P><P>(5) Vor der Versagung der Bestellung ist der Bewerber zu hören. Wird die Bestellung versagt, so ist ein schriftlicher Bescheid zu erteilen.</P><P>(6) Für die Bearbeitung des Antrags auf Bestellung hat der Bewerber eine Gebühr von fünfzig Euro an die zuständige Steuerberaterkammer zu zahlen, soweit nicht durch eine Gebührenordnung nach § 79 Abs. 2 etwas anderes bestimmt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 40 Abs. 2 Satz 2** (Versagungsgründe bei fehlender persönlicher Eignung). The rule is `Die Bestellung ist zu versagen, wenn der Bewerber` with the four numbered alternatives 1 to 4. The alternatives are disjunctive: one suffices. The trigger is the application for appointment after the exam or the exemption from it (Abs. 1 Satz 1, `Nach bestandener Prüfung oder nach der Befreiung von der Prüfung ist der Bewerber auf Antrag ... zu bestellen`).

Out of scope: Abs. 1 (competence and appointment duty, modelled only as the trigger), Abs. 2 Satz 1 (the duty to examine suitability), Abs. 3 (further refusal grounds), Abs. 4 (medical report and deemed withdrawal), Abs. 5 (hearing and written notice), Abs. 6 (fee of fifty euro). The fee amount is not an element. The consequence (`ist ... zu versagen`) is not an input element. `Holds` means that the refusal applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `application_after_exam` (trigger) | BOOL | `Nach bestandener Prüfung oder nach der Befreiung von der Prüfung ist der Bewerber auf Antrag` (Abs. 1 Satz 1) | `applicationAfterExam` |
| `not_orderly_finances` | BOOL | `nicht in geordneten wirtschaftlichen Verhältnissen lebt;` (Nr. 1) | `notOrderlyFinances` |
| `lacks_public_office_capacity` | BOOL | `infolge strafgerichtlicher Verurteilung die Fähigkeit zur Bekleidung öffentlicher Ämter nicht besitzt;` (Nr. 2) | `lacksPublicOfficeCapacity` |
| `health_incapacity_not_temporary` | BOOL | `aus gesundheitlichen Gründen nicht nur vorübergehend unfähig ist, den Beruf des Steuerberaters ordnungsgemäß auszuüben;` (Nr. 3) | `healthIncapacityNotTemporary` |
| `justified_concern_duties` | BOOL | `sich so verhalten hat, dass die Besorgnis begründet ist, er werde den Berufspflichten als Steuerberater nicht genügen.` (Nr. 4) | `justifiedConcernDuties` |

No element is an integer: the subsection states no amount, period or count. The personal-suitability test of Abs. 2 Satz 1 is the reason the four alternatives are checked; it is not a separate element.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `not_orderly_finances`, `lacks_public_office_capacity`, `health_incapacity_not_temporary`, `justified_concern_duties` holds (`holds` = `all` of the trigger and an `any` over the four alternatives).
- **`Negated`:** the trigger holds but none of the four alternatives holds.
- **`Silent`:** the trigger fails. No application after the exam is pending, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS40`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same applicant with Nr. 1 present, `Holds`, versus the same applicant with Nr. 1 absent, `Negated`. Only `not_orderly_finances` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one of the four alternatives.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/bewerber.json` (Bewerber) and `seats/steuerberaterkammer.json` (Bestellende Steuerberaterkammer). Each of the four alternatives has its own question in both seats. `tests/mirror_cases.json` holds eleven cases: `Holds` (base vector with Nr. 1), `Negated` (isolated flip of Nr. 1), `Silent` (isolated flip of the trigger and the all-false vector), one isolated flip for each of Nr. 2, 3 and 4 from the base vector (all `Holds`), an all-grounds case, and one case per alternative on its own.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 are met in the input facts. It does not model how the facts are established, how the Steuerberaterkammer weighs them, the medical report under Abs. 4, the hearing under Abs. 5, or the consequences of a refusal under Abs. 5 and Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

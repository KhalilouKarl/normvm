# HGB § 89b — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(hgb, § 89b, 125588, 128653, 244e928a89182f45c378dfa3daa4f808617f92262ca72b3aa37f60d36f6a7ed1) -->
```xml-slice
<Content><P>(1) Der <I>Handelvertreter</I> kann von dem Unternehmer nach Beendigung des Vertragsverhältnisses einen angemessenen Ausgleich verlangen, wenn und soweit <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Unternehmer aus der Geschäftsverbindung mit neuen Kunden, die der Handelsvertreter geworben hat, auch nach Beendigung des Vertragsverhältnisses erhebliche Vorteile hat und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Zahlung eines Ausgleichs unter Berücksichtigung aller Umstände, insbesondere der dem Handelsvertreter aus Geschäften mit diesen Kunden entgehenden Provisionen, der Billigkeit entspricht.</LA></DD></DL>Der Werbung eines neuen Kunden steht es gleich, wenn der Handelsvertreter die Geschäftsverbindung mit einem Kunden so wesentlich erweitert hat, daß dies wirtschaftlich der Werbung eines neuen Kunden entspricht.</P><P>(2) Der Ausgleich beträgt höchstens eine nach dem Durchschnitt der letzten fünf Jahre der Tätigkeit des Handelsvertreters berechnete Jahresprovision oder sonstige Jahresvergütung; bei kürzerer Dauer des Vertragsverhältnisses ist der Durchschnitt während der Dauer der Tätigkeit maßgebend.</P><P>(3) Der Anspruch besteht nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Handelsvertreter das Vertragsverhältnis gekündigt hat, es sei denn, daß ein Verhalten des Unternehmers hierzu begründeten Anlaß gegeben hat oder dem Handelsvertreter eine Fortsetzung seiner Tätigkeit wegen seines Alters oder wegen Krankheit nicht zugemutet werden kann, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Unternehmer das Vertragsverhältnis gekündigt hat und für die Kündigung ein wichtiger Grund wegen schuldhaften Verhaltens des Handelsvertreters vorlag oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">auf Grund einer Vereinbarung zwischen dem Unternehmer und dem Handelsvertreter ein Dritter anstelle des Handelsvertreters in das Vertragsverhältnis eintritt; die Vereinbarung kann nicht vor Beendigung des Vertragsverhältnisses getroffen werden.</LA></DD></DL></P><P>(4) Der Anspruch kann im voraus nicht ausgeschlossen werden. Er ist innerhalb eines Jahres nach Beendigung des Vertragsverhältnisses geltend zu machen.</P><P>(5) Die Absätze 1, 3 und 4 gelten für Versicherungsvertreter mit der Maßgabe, daß an die Stelle der Geschäftsverbindung mit neuen Kunden, die der Handelsvertreter geworben hat, die Vermittlung neuer Versicherungsverträge durch den Versicherungsvertreter tritt und der Vermittlung eines Versicherungsvertrages es gleichsteht, wenn der Versicherungsvertreter einen bestehenden Versicherungsvertrag so wesentlich erweitert hat, daß dies wirtschaftlich der Vermittlung eines neuen Versicherungsvertrages entspricht. Der Ausgleich des Versicherungsvertreters beträgt abweichend von Absatz 2 höchstens drei Jahresprovisionen oder Jahresvergütungen. Die Vorschriften der Sätze 1 und 2 gelten sinngemäß für Bausparkassenvertreter.</P></Content>
```

## Tatbestand → elements

This cluster models **§ 89b Abs. 1** (Satz 1 with Nr. 1 and Nr. 2, and the Gleichstellung in Satz 2). The other paragraphs (Abs. 2, 3, 4, 5) are out of scope and are not modelled.

| Element id | Statutory words (verbatim from the slice) | Kind |
|---|---|---|
| `contract_ended` (trigger) | „nach Beendigung des Vertragsverhältnisses" (Abs. 1, Satz 1) | BOOL |
| `customer_won_by_agent` | „Geschäftsverbindung mit neuen Kunden, die der Handelsvertreter geworben hat" (Abs. 1, Satz 1, Nr. 1); „Der Werbung eines neuen Kunden steht es gleich, wenn der Handelsvertreter die Geschäftsverbindung mit einem Kunden so wesentlich erweitert hat, daß dies wirtschaftlich der Werbung eines neuen Kunden entspricht." (Abs. 1, Satz 2) | BOOL |
| `principal_benefit` | „der Unternehmer aus der Geschäftsverbindung mit neuen Kunden … auch nach Beendigung des Vertragsverhältnisses erhebliche Vorteile hat" (Abs. 1, Satz 1, Nr. 1) | BOOL |
| `payment_equitable` | „die Zahlung eines Ausgleichs unter Berücksichtigung aller Umstände … der Billigkeit entspricht" (Abs. 1, Satz 1, Nr. 2) | BOOL |

No integer element is used: Abs. 1 states no number, day count, amount or rate.

## Verdict rule

- `trigger` = `contract_ended`. When it is false the verdict is **Silent** (the claim is only engaged after termination).
- `holds` = `all(contract_ended, customer_won_by_agent, principal_benefit, payment_equitable)`. Nr. 1 and Nr. 2 are joined by „und" in the slice, so all conditions are cumulative.
- When the trigger is true and `holds` is false the verdict is **Negated**.
- `Holds` means that the consequence of Abs. 1 applies. The consequence itself (the right to demand a compensation) is not an input element.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation); `boundary_witness` (two inputs that differ only in `principal_benefit`, with verdicts Negated and Holds); `holds_requires_all_elements` (structural lemma).

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven vectors: one Holds, one isolated flip per element (three Negated for the condition elements, one Silent for the trigger), a Silent with all elements false, and a Negated with only the trigger true.

## Scope limits

- Abs. 2 (Höchstbetrag) is not modelled.
- Abs. 3 (Ausschluss des Anspruchs) is not modelled.
- Abs. 4 (Ausschluss im Voraus, Geltendmachungsfrist) is not modelled.
- Abs. 5 (Versicherungsvertreter, Bausparkassenvertreter) is not modelled.
- The Ausschluss exceptions in Abs. 3 are not part of the verdict; a Holds result does not state that no Abs. 3 ground applies.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

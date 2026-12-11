# StGB § 57 — Aussetzung des Strafrestes bei zeitiger Freiheitsstrafe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 57, 169565, 172808, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Das Gericht setzt die Vollstreckung des Restes einer zeitigen Freiheitsstrafe zur Bewährung aus, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zwei Drittel der verhängten Strafe, mindestens jedoch zwei Monate, verbüßt sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">dies unter Berücksichtigung des Sicherheitsinteresses der Allgemeinheit verantwortet werden kann, und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die verurteilte Person einwilligt.</LA></DD></DL>Bei der Entscheidung sind insbesondere die Persönlichkeit der verurteilten Person, ihr Vorleben, die Umstände ihrer Tat, das Gewicht des bei einem Rückfall bedrohten Rechtsguts, das Verhalten der verurteilten Person im Vollzug, ihre Lebensverhältnisse und die Wirkungen zu berücksichtigen, die von der Aussetzung für sie zu erwarten sind.</P><P>(2) Schon nach Verbüßung der Hälfte einer zeitigen Freiheitsstrafe, mindestens jedoch von sechs Monaten, kann das Gericht die Vollstreckung des Restes zur Bewährung aussetzen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die verurteilte Person erstmals eine Freiheitsstrafe verbüßt und diese zwei Jahre nicht übersteigt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Gesamtwürdigung von Tat, Persönlichkeit der verurteilten Person und ihrer Entwicklung während des Strafvollzugs ergibt, daß besondere Umstände vorliegen,</LA></DD></DL>und die übrigen Voraussetzungen des Absatzes 1 erfüllt sind.</P><P>(3) Die §§ 56a bis 56e gelten entsprechend; die Bewährungszeit darf, auch wenn sie nachträglich verkürzt wird, die Dauer des Strafrestes nicht unterschreiten. Hat die verurteilte Person mindestens ein Jahr ihrer Strafe verbüßt, bevor deren Rest zur Bewährung ausgesetzt wird, unterstellt sie das Gericht in der Regel für die Dauer oder einen Teil der Bewährungszeit der Aufsicht und Leitung einer Bewährungshelferin oder eines Bewährungshelfers.</P><P>(4) Soweit eine Freiheitsstrafe durch Anrechnung erledigt ist, gilt sie als verbüßte Strafe im Sinne der Absätze 1 bis 3.</P><P>(5) Die §§ 56f und 56g gelten entsprechend. Das Gericht widerruft die Strafaussetzung auch dann, wenn die verurteilte Person in der Zeit zwischen der Verurteilung und der Entscheidung über die Strafaussetzung eine Straftat begangen hat, die von dem Gericht bei der Entscheidung über die Strafaussetzung aus tatsächlichen Gründen nicht berücksichtigt werden konnte und die im Fall ihrer Berücksichtigung zur Versagung der Strafaussetzung geführt hätte; als Verurteilung gilt das Urteil, in dem die zugrunde liegenden tatsächlichen Feststellungen letztmals geprüft werden konnten.</P><P>(6) Das Gericht kann davon absehen, die Vollstreckung des Restes einer zeitigen Freiheitsstrafe zur Bewährung auszusetzen, wenn die verurteilte Person unzureichende oder falsche Angaben über den Verbleib von Gegenständen macht, die der Einziehung von Taterträgen unterliegen.</P><P>(7) Das Gericht kann Fristen von höchstens sechs Monaten festsetzen, vor deren Ablauf ein Antrag der verurteilten Person, den Strafrest zur Bewährung auszusetzen, unzulässig ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 57 Abs. 1 (Satz 1 Nr. 1 bis 3). The other subsections (Abs. 2 to 7) are out of scope of this cluster and are not modelled.

| Element id | Statutory words (Abs. 1) | Kind |
|---|---|---|
| `zeitige_freiheitsstrafe` (trigger) | "die Vollstreckung des Restes einer zeitigen Freiheitsstrafe" | BOOL |
| `zwei_drittel_verbuesst` | "zwei Drittel der verhängten Strafe ... verbüßt sind" (Nr. 1) | BOOL |
| `mindestens_zwei_monate_verbuesst` | "mindestens jedoch zwei Monate ... verbüßt sind" (Nr. 1) | BOOL |
| `sicherheitsinteresse_vertretbar` | "dies unter Berücksichtigung des Sicherheitsinteresses der Allgemeinheit verantwortet werden kann" (Nr. 2) | BOOL |
| `einwilligung` | "die verurteilte Person einwilligt" (Nr. 3) | BOOL |

Periods stated in months are modelled as BOOL elements, not as integers. The fraction "zwei Drittel" is modelled as a BOOL element for the same reason.

### Verdict rule

- `trigger` = `zeitige_freiheitsstrafe`. If false the verdict is **Silent** (§ 57 Abs. 1 is not engaged).
- `holds` = all five elements. If all hold the verdict is **Holds**.
- Otherwise the verdict is **Negated**.

### Witnesses

- Silent: no time-limited remainder (all elements false).
- Negated: all elements hold except `einwilligung`.
- Holds: all five elements hold.
- Boundary: `einwilligung` alone separates Negated from Holds.

### Scope limits

- The consideration clause of Abs. 1 ("Bei der Entscheidung sind insbesondere ...") is not an element.
- Abs. 2 (half of the sentence, Ausnahmen), Abs. 3 (Bewährungszeit, Bewährungshelfer), Abs. 4 (Anrechnung), Abs. 5 (Widerruf), Abs. 6 (Absehen bei Angaben über Taterträge) and Abs. 7 (Antragsfristen) are out of scope.
- The consequence of Abs. 1 (Aussetzung zur Bewährung) is not an input element. `Holds` means the consequence applies.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

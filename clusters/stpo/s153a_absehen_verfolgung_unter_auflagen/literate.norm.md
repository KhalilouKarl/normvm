# StPO § 153a — Absehen von der Verfolgung unter Auflagen und Weisungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 153a, 508763, 512630, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Mit Zustimmung des für die Eröffnung des Hauptverfahrens zuständigen Gerichts und des Beschuldigten kann die Staatsanwaltschaft bei einem Vergehen vorläufig von der Erhebung der öffentlichen Klage absehen und zugleich dem Beschuldigten Auflagen und Weisungen erteilen, wenn diese geeignet sind, das öffentliche Interesse an der Strafverfolgung zu beseitigen, und die Schwere der Schuld nicht entgegensteht. Als Auflagen oder Weisungen kommen insbesondere in Betracht, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zur Wiedergutmachung des durch die Tat verursachten Schadens eine bestimmte Leistung zu erbringen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">einen Geldbetrag zugunsten einer gemeinnützigen Einrichtung oder der Staatskasse zu zahlen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">sonst gemeinnützige Leistungen zu erbringen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Unterhaltspflichten in einer bestimmten Höhe nachzukommen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">sich ernsthaft zu bemühen, einen Ausgleich mit dem Verletzten zu erreichen (Täter-Opfer-Ausgleich) und dabei seine Tat ganz oder zum überwiegenden Teil wieder gut zu machen oder deren Wiedergutmachung zu erstreben,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">an einem sozialen Trainingskurs teilzunehmen,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">an einem Aufbauseminar nach § 2b Abs. 2 Satz 2 oder an einem Fahreignungsseminar nach § 4a des Straßenverkehrsgesetzes teilzunehmen oder</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">sich psychiatrisch, psycho- oder sozialtherapeutisch betreuen und behandeln zu lassen (Therapieweisung).</LA></DD></DL>Zur Erfüllung der Auflagen und Weisungen setzt die Staatsanwaltschaft dem Beschuldigten eine Frist, die in den Fällen des Satzes 2 Nummer 1 bis 3, 5 und 7 höchstens sechs Monate, in den Fällen des Satzes 2 Nummer 4, 6 und 8 höchstens ein Jahr beträgt. Die Staatsanwaltschaft kann Auflagen und Weisungen nachträglich aufheben und die Frist einmal für die Dauer von drei Monaten verlängern; mit Zustimmung des Beschuldigten kann sie auch Auflagen und Weisungen nachträglich auferlegen und ändern. Erfüllt der Beschuldigte die Auflagen und Weisungen, so kann die Tat nicht mehr als Vergehen verfolgt werden. Erfüllt der Beschuldigte die Auflagen und Weisungen nicht, so werden Leistungen, die er zu ihrer Erfüllung erbracht hat, nicht erstattet. § 153 Abs. 1 Satz 2 gilt in den Fällen des Satzes 2 Nummer 1 bis 6 entsprechend. § 246a Absatz 2 gilt entsprechend.</P><P>(2) Ist die Klage bereits erhoben, so kann das Gericht mit Zustimmung der Staatsanwaltschaft und des Angeschuldigten das Verfahren vorläufig einstellen und zugleich dem Angeschuldigten die in Absatz 1 Satz 1 und 2 bezeichneten Auflagen und Weisungen erteilen. Absatz 1 Satz 3 bis 6 und 8 gilt entsprechend. Die Entscheidung nach Satz 1 ergeht durch Beschluß. Der Beschluß ist nicht anfechtbar. Satz 4 gilt auch für eine Feststellung, daß gemäß Satz 1 erteilte Auflagen und Weisungen erfüllt worden sind.</P><P>(3) Während des Laufes der für die Erfüllung der Auflagen und Weisungen gesetzten Frist ruht die Verjährung.</P><P>(4) § 155b findet im Fall des Absatzes 1 Satz 2 Nummer 6, auch in Verbindung mit Absatz 2, entsprechende Anwendung mit der Maßgabe, dass personenbezogene Daten aus dem Strafverfahren, die nicht den Beschuldigten betreffen, an die mit der Durchführung des sozialen Trainingskurses befasste Stelle nur übermittelt werden dürfen, soweit die betroffenen Personen in die Übermittlung eingewilligt haben. Satz 1 gilt entsprechend, wenn nach sonstigen strafrechtlichen Vorschriften die Weisung erteilt wird, an einem sozialen Trainingskurs teilzunehmen.</P></Content>
```

## Tatbestand → elements

## Tatbestand → elements

Modelled subsection: **§ 153a Abs. 1 Satz 1** (Absehen der Staatsanwaltschaft von der Erhebung der öffentlichen Klage bei einem Vergehen, mit Zustimmung, unter Auflagen und Weisungen). The other sentences and subsections are out of scope: Abs. 1 Satz 2 to 8 (Auflagen-Katalog, Frist, nachträgliche Änderung, Erstattung), Abs. 2 (bereits erhobene Klage, Beschluss), Abs. 3 (Ruhen der Verjährung) and Abs. 4 (§ 155b).

| Element id | Kind | Words of the slice (Abs. 1 Satz 1) | Role |
|---|---|---|---|
| `is_vergehen` | BOOL | „bei einem Vergehen“ | trigger |
| `court_consent` | BOOL | „Mit Zustimmung des für die Eröffnung des Hauptverfahrens zuständigen Gerichts“ | condition (E2) |
| `accused_consent` | BOOL | „und des Beschuldigten“ | condition (E3) |
| `suitable_public_interest` | BOOL | „wenn diese geeignet sind, das öffentliche Interesse an der Strafverfolgung zu beseitigen“ | condition (E4) |
| `guilt_not_opposed` | BOOL | „und die Schwere der Schuld nicht entgegensteht“ | condition (E5) |

The Auflagen and Weisungen themselves (the catalogue in Satz 2) are not inputs. Whether they are granted is the consequence that `holds` expresses, not an element. Every element is a Boolean fact, so no integer threshold is needed in this sentence. The periods in Satz 3 (sechs Monate, ein Jahr, drei Monate) belong to out-of-scope sentences.

## Verdict rule

- `trigger`: `is_vergehen`. When false, the verdict is **Silent**.
- `holds`: all five elements (`all`). When `is_vergehen` is true and all four conditions hold, the verdict is **Holds**.
- Otherwise, with `is_vergehen` true and at least one condition false, the verdict is **Negated**.

`export.lean` evaluates the same rule in the element order of `manifest.json`.

## Witnesses and tests

- `core.lean`: `silent_witness` (no Vergehen), `negated_witness` (court consent missing), `holds_witness` (all conditions), `boundary_witness` (only `court_consent` flipped, Negated versus Holds).
- Structural theorems: `holds_requires_all_elements`, `silent_requires_not_vergehen`.
- `export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.
- `tests/mirror_cases.json`: eight cases. C1 Holds; C2 to C5 flip one condition each (Negated); C6 flips the trigger (Silent); C7 all elements false (Silent); C8 two consents missing (Negated).

## Opposing seats

- `seats/staatsanwaltschaft.json` (Staatsanwaltschaft) and `seats/beschuldigte_person.json` (beschuldigte Person) both project onto the same five core fields, `cli_tool` `eval_tatbestand_v1`.

## Scope and limits

- Only § 153a Abs. 1 Satz 1 is modelled. Abs. 1 Satz 2 to 8, Abs. 2, Abs. 3 and Abs. 4 are out of scope.
- Whether an offence counts as a Vergehen is a Boolean input. This cluster does not decide that classification.
- The gravity of the guilt (Schwere der Schuld) and the suitability of the conditions are Boolean inputs. This cluster does not decide them.
- The verdict describes the Tatbestand of Satz 1 only. It does not describe the procedural decision, the content or fulfilment of the Auflagen, or any later revocation.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

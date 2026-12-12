# Leuchtturm – Addon für WoW: Forever (v0.9.8)

Zwei Teile:
- **Klassen-Leiste** (seit v0.3): erinnert an fehlende/auslaufende Buffs und Ressourcen, Klick wirkt den Zauber.
- **Hinweissystem** (neu in v0.4): merkt sich alle eure Charaktere (Berufe, Rezepte, Ausrüstung) und sagt euch
  beim Looten und im Tooltip, welcher Charakter von wem etwas brauchen kann – über alle Spieler hinweg.

## Installation
1. Den Ordner `Leuchtturm` nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren
   (gibt es `_forever_` nicht, dann `_retail_`). Bei alten Versionen vorher den alten
   Ordner `Leuchtturm` löschen – der Ordner `Leuchtturm_Sync` daneben bleibt stehen.
2. Im Spiel prüfen: `/dump select(4, GetBuildInfo())` – steht da nicht `16001`,
   die Zahl in `Leuchtturm.toc` (`## Interface:`) anpassen.
3. Im Charakter-Auswahlbildschirm unter „AddOns" aktivieren.

Jeder von euch braucht den Ordner auf seinem eigenen PC. Die `Config.lua` kann
bei allen gleich sein und alle eure Charaktere enthalten.

## Config
`Config.lua` mit einem Texteditor öffnen (z. B. Notepad++), Charakternamen eintragen und
bei jedem Charakter `spieler` setzen (Daniel, Julia, später Björn …), im Spiel `/reload`.
Fehlt ein Charakter in der Config, ordnet Leuchtturm ihn automatisch dem Spieler zu, dem die
anderen Charaktere dieses WoW-Kontos gehören. Nur wenn auf einem Konto noch gar kein Charakter
bekannt ist, einmal `/ltm ich Daniel` (bzw. Julia) eingeben. Ohne Config-Eintrag gilt Rolle „DD".
Klasse wird automatisch erkannt, Rolle und Spec kommen aus der Config. Was die Leiste je
Klasse anzeigt, steht ebenfalls dort. Unter `module` lässt sich jedes Modul abschalten.

## Befehle
| Befehl           | Wirkung                                                           |
|------------------|-------------------------------------------------------------------|
| `/ltm`           | erkannter Charakter, Klasse, Rolle, Spec, aktive Module, Befehle  |
| `/ltm leiste`    | alle Einträge der Leiste und Status (zeigt auch falsche Namen)    |
| `/ltm test`      | Warnungen der Leiste durchspielen (Buffs und Demoralisierender Ruf laufen in 5 s aus, Procs leuchten 10 s, Entfesselungskünstler/Überlebenswille/Wille der Verlassenen 8 s) |
| `/ltm fessel`    | Protokoll an/aus: jede Erkennung von Wurzeln/Verlangsamung/Betäubung/Furcht erscheint im Chat |
| `/ltm verschieben` | Leiste entsperren: ziehen = verschieben, Mausrad = Größe; nochmal eingeben = fertig |
| `/ltm groesse 80` | Größe der Leiste in Prozent (50–250)                            |
| `/ltm reset`     | Leiste zurück in die Bildschirmmitte, Größe 100 %                 |
| `/ltm daten`     | alle Spieler und Charaktere mit Berufen, Rezeptzahl und Datenstand |
| `/ltm neu`       | neu laden (= `/reload`), um frische Daten der anderen einzulesen  |
| `/ltm hinweis [Link]` | Hinweise zu einem Gegenstand (Link per Shift-Klick einfügen) |
| `/ltm vergessen Name` | Charakter löschen und ignorieren (ohne Name: Liste) |
| `/ltm erinnern Name`  | vergessenen Charakter wieder erfassen                 |
| `/ltm ich Name`  | Spieler für dieses WoW-Konto setzen (meist nicht nötig, siehe unten) |
| `/ltm diagnose`  | technische Infos zur Fehlersuche (bei offenem Berufsfenster)      |

## Leiste
- Ein Button pro Eintrag. Linksklick wirkt den Zauber auf dich selbst,
  beim Jäger-Begleiter wirkt Rechtsklick „Tier wiederbeleben".
- Verschieben und Größe: `/ltm verschieben` eingeben, dann erscheint ein blauer Griff über der Leiste.
  Mit der linken Maustaste ziehen, mit dem Mausrad die Größe ändern (5-%-Schritte), zum Abschluss
  wieder `/ltm verschieben`. Alternativ `/ltm groesse 80` bzw. Shift + Rechtsklick ziehen.
  Geht nur außerhalb des Kampfes (bei Kampfbeginn sperrt sich die Leiste automatisch) und wird je
  Charakter gespeichert.
- Blass/grau: in Ordnung. Gelb: läuft bald aus / wird knapp / Begleiter unglücklich.
  Rot: fehlt bzw. leer. Seelensplitter und Munition zeigen immer ihre Anzahl.
- Zauber, die der Charakter noch nicht kennt, erscheinen nicht.
- **Begleiter** (Hexenmeister-Dämon, Jäger-Tier): Der Button wirkt nur, wenn du klickst. Beim Hexenmeister
  beschwört Linksklick den Dämon, den du zuletzt selbst beschworen hast (je Charakter gemerkt). Bevor du
  einen beschworen hast, nimmt er den ersten bekannten aus der Liste in `Config.lua` (Leerwandler, Wichtel, …).
- **Paladin: Siegel** (seit v0.8). Eigener Button für das Siegel (Rechtschaffenheit, Befehl,
  Kreuzfahrer, Weisheit, Licht, Gerechtigkeit und seit v0.9.3 das in Forever neue Siegel des Furors – jedes zählt). Richturteil verbraucht das
  Siegel in Forever nicht; wie lange es hält, lernt das Addon selbst. Gewarnt wird nur **im Kampf**: Fehlt das Siegel, leuchtet der Button sofort rot,
  Ton und „Siegel fehlt!" kommen aber erst, wenn 5 s lang keins aktiv ist. Linksklick wirkt das Siegel, das du
  zuletzt selbst gewirkt hast (je Charakter gemerkt), vorher Siegel der Rechtschaffenheit.
  Auch der Aura-Button merkt sich jetzt die zuletzt gewirkte Aura (inkl. Widerstandsauren).
  Wer lieber sofort einen Ton will: in `Config.lua` beim Siegel `lautNach = 0` setzen.
- **Paladin: Läutern** (seit v0.9; vor Stufe 42 Reinigung des Glaubens). Hast du einen Debuff, den
  du entfernen kannst (Magie, Gift, Krankheit), leuchtet der Button **grün**, dazu ein eigener Ton und
  „Gift auf dir: Läutern – klicken!" (im Kampf ggf. nur „Debuff auf dir"). Linksklick wirkt auf dich.
  Hat nur jemand aus der Gruppe so einen Debuff, leuchtet er **gelb** mit der Anzahl, ohne Ton:
  Mitglied anklicken, dann **Rechtsklick** auf den Button – der wirkt aufs Ziel. Erkannt wird über den
  Debuff-Typ (Magie/Gift/Krankheit). Im Kampf sperrt Forever den Typ; dann zählt der Spielfilter
  „nur entfernbare Debuffs", aber nur, wenn er vorher außerhalb des Kampfes gezeigt hat, dass er
  wirklich filtert. Liefert er Unpassendes, wird er abgeschaltet (seit v0.9.5 – vorher schlug Läutern
  deshalb ständig an). `/ltm leiste` zeigt den Stand, `/ltm reinigen` listet deine Debuffs mit Typ.
  Nur auf dich achten: beim Eintrag `gruppe = false` setzen.
- **Krieger: Demoralisierender Ruf** (seit v0.9.6; Druide: Demoralisierendes Gebrüll). Timer für den
  Debuff auf deinem **feindlichen Ziel**, nur im Kampf. Fehlt er auf dem Ziel, leuchtet der Button **rot**;
  Ton und „Demoralisierender Ruf fehlt auf dem Ziel!" kommen erst nach 3 s (damit nicht jeder kurze
  Zielwechsel piept). In den letzten 5 s **gelb** mit Restsekunden, dazu sofort „… läuft aus!". Linksklick
  wirkt den Ruf. Ohne feindliches Ziel, bei totem oder noch nicht gezogenem Gegner ist der Button blass.
  Ruf und Gebrüll zählen gegenseitig (auch der eines anderen Spielers). Kann Leuchtturm die Debuffs des
  Ziels lesen, ist die Anzeige je Gegner genau und die Dauer wird gelernt. Sperrt Forever sie im Kampf,
  rechnet Leuchtturm ab deinem letzten eigenen Ruf (30 s) – dann für jedes Ziel gleich, weil der Ruf
  flächig wirkt; bei Kampfende wird dieser Timer verworfen. `/ltm leiste` zeigt, welcher Weg gilt.
  Weniger Ton: `lautNach` erhöhen; gar nicht: Eintrag aus `alle` löschen.
- **Wetz- und Gewichtssteine** (seit v0.9.2, Krieger, Schurke, Paladin). Je ein Button für Haupt-
  und Nebenhand, passend zur Waffe: Schwert, Axt, Dolch, Stangenwaffe → **Wetzstein**; Streitkolben,
  Stab → **Gewichtsstein**; Faustwaffe → beides. Der Button erscheint nur, wenn ein passender Stein in
  den Taschen ist (Nebenhand nur mit Waffe dort, nicht beim Schild). Linksklick benutzt den besten
  vorhandenen Stein (Verdichteter → Robuster → Schwerer → Grober → Rauer) auf die Waffe. Rot = kein
  Stein auf der Waffe, gelb = läuft in der letzten Minute aus. Auch Gift oder Öl auf der Waffe zählt
  als „drauf". Der Tooltip nennt Stein und Anzahl, `/ltm leiste` auch, warum ein Button fehlt.
  Elementar-Wetzstein usw. bewusst nicht in der Liste (eigene Liste mit `steine = { scharf = {…},
  stumpf = {…} }` möglich, Gegenstands-IDs, bester zuerst).
- **Hexenmeister: Schattentrance** (seit v0.6). Procct „Einbruch der Nacht", leuchtet der
  Schattenblitz-Button **violett** und pulsiert, die Restsekunden laufen herunter, dazu ein
  Weckerton und in der Bildschirmmitte „Schattentrance! Schattenblitz ist sofort". Linksklick
  wirkt Schattenblitz auf dein **Ziel**. Ohne Proc ist der Button blass. Erkannt wird der Proc auf
  drei Wegen, jeder reicht: Buff „Schattentrance" (außerhalb der Kampfsperre), das Leuchten-Signal
  des Spiels und die Zauberzeit von Schattenblitz (fällt bei Proc auf 0). `/ltm leiste` zeigt,
  welche Wege im Spiel funktionieren und wie oft es seit dem Login geprocct hat.
- **Gnom: Entfesselungskünstler** (seit v0.7, für jede Klasse). Bist du festgewurzelt oder
  verlangsamt und ist die Volksfähigkeit bereit, leuchtet ihr Button **türkis**, dazu die Glocke des Bereitschaftschecks (anderer Ton als bei Procs) und
  „Wurzeln: Entfesselungskünstler – klicken!" (bzw. „Verlangsamung: …"). Linksklick wirkt sie.
  Sonst ist der Button blass und zeigt die restliche Abklingzeit. Andere Völker sehen den Button nicht.
  Erkannt wird auf vier Wegen, jeder reicht: Kontrollverlust-Meldung des Spiels (Art Wurzeln oder
  Verlangsamung), Laufgeschwindigkeit unter normal, bekannte Debuff-Namen (Frostnova, Wucherwurzeln,
  Netz, Kniesehne …, nur außerhalb der Kampfsperre) und „Bewegungstaste gedrückt, aber du bewegst dich
  nicht" (nicht bei Betäubung/Furcht, soweit das Spiel das verrät). `/ltm leiste` zeigt, welche Wege
  funktionieren und wie oft jeder gegriffen hat; `/ltm fessel` schreibt jede Erkennung in den Chat.
- **Mensch: Überlebenswille** (seit v0.9.1, für jede Klasse). Bist du **betäubt** und ist die
  Volksfähigkeit bereit, leuchtet ihr Button türkis, dazu dieselbe Glocke und „Betäubung: Überlebenswille –
  klicken!". In Forever hebt Überlebenswille nur Betäubungen auf (3 min Abklingzeit), deshalb meldet
  der Button weder Wurzeln noch Verlangsamung, Furcht oder Verwandlung. Erkannt wird über die
  Kontrollverlust-Meldung des Spiels (Art Betäubung), bekannte Debuff-Namen (Hammer der Gerechtigkeit,
  Nierenhieb, Fieser Trick …, nur außerhalb der Kampfsperre) und, falls das Spiel die Art sperrt,
  „keine Kontrolle über die Figur und Stillstand“. Andere Völker sehen den Button nicht.
- **Untote: Wille der Verlassenen** (seit v0.9.7, für jede Klasse). Bist du **verängstigt, bezaubert
  oder im Schlaf** und ist die Volksfähigkeit bereit, leuchtet ihr Button türkis, dazu dieselbe Glocke
  und z. B. „Furcht: Wille der Verlassenen – klicken!". In Forever hebt sie genau diese drei Effekte auf
  (Abklingzeit ca. 2 min, das Addon liest bzw. lernt sie). Betäubung, Wurzeln und Verlangsamung meldet
  der Button nicht. Erkannt wird über die Kontrollverlust-Meldung des Spiels (Furcht, Bezauberung,
  Schlaf), bekannte Debuff-Namen (Furcht, Psychischer Schrei, Schreckensgeheul, Verführung,
  Gedankenkontrolle, Winterschlaf …, nur außerhalb der Kampfsperre) und, falls das Spiel die Art
  sperrt, „keine Kontrolle über die Figur, aber sie läuft“ (typisch für Furcht; nicht auf dem
  Flugpfad). Schlaf bei gesperrter Art erkennt nur die Debuff-Liste. Andere Völker sehen den Button nicht.

## Hinweissystem
**Was gespeichert wird** (bei Login, Logout, jedem Ausrüstungswechsel, Stufen- und Skill-Änderung):
Name, Klasse, Rolle/Spec, Stufe, Berufe mit Skill, getragene Ausrüstung je Slot und ein Zeitstempel.
**Taschen** werden bei jeder Änderung mitgezählt, die **Bank** bei jedem Besuch (also einmal zur Bank gehen).
**Rezepte** liefert das Spiel nur bei offenem Berufsfenster: also jeden Beruf **einmal öffnen**,
danach aktualisiert sich die Liste bei jedem Öffnen; Leuchtturm meldet dann z. B. „Schmiedekunst: 42 Rezepte
gespeichert.". `/ltm daten` zeigt „Rezepte offen", solange ein Beruf noch nicht geöffnet wurde.
Kochen und Erste Hilfe werden als Nebenberufe erfasst (siehe unten), Angeln wird ignoriert (hat keine Rezepte).

**Beim Looten** (Beutefenster oder „Ihr erhaltet …") erscheint im Chat:
- *Rezept fehlt bei:* alle Charaktere mit dem Beruf, die das Rezept noch nicht kennen
  (zu niedriger Skill steht grau dahinter).
- *Zum Leveln gebraucht von:* wer das Material noch braucht (mindestens ein Rezept damit ist nicht grau).
  Bei **Kochen und Erster Hilfe** strenger: nur, wenn ein Rezept damit noch **orange oder gelb** ist
  (einstellbar in der Config unter `beute.nebenberufFarben`). Rezepte dieser Berufe erscheinen wie alle anderen.
- *Vorrat bei anderen: 18 Stück* und darunter je Charakter, wie viel er im Inventar bzw. in der Bank hat
  (größter Vorrat zuerst, höchstens 3 Charaktere, der Rest zusammengefasst; Bankcharaktere mit `nurLager` zählen mit).
- *Upgrade … für … – herstellbar von …:* was ein Handwerker daraus herstellen kann, das für einen
  Charakter ein Upgrade wäre (z. B. Kupferkettenweste für den neuen Paladin).

**Im Tooltip** jedes Gegenstands (bei Rezepten: des Ergebnis-Gegenstands) steht
*Könnte brauchen: Julias Priesterin (Name), trägt aktuell Robe der Eule (Rüstung 29 statt 30)*, wenn
Slot, Rüstungstyp, Klasse und Mindeststufe passen und der Gegenstand mindestens 95 % des getragenen
erreicht – bei Rüstung der Rüstungswert, bei Schmuck, Ringen, Hals, Umhang und Waffen die Mindeststufe.
Waffen: Ein Zweihänder belegt beide Hände (dann keine Hinweise für Nebenhand, Schild oder Zweitwaffe),
eine Einhandwaffe kommt nur bei Beidhändern (Krieger/Jäger ab 20, Schurke ab 10) in die Nebenhand.
Gebundene Gegenstände (seelengebunden, beim Aufheben gebunden, Quest) bekommen keine Zeilen.
Das deutlichste Upgrade steht oben, höchstens 4 Zeilen; für die ersten zwei öffnet sich der getragene
Gegenstand als Vergleichs-Tooltip daneben – immer neben dem ganzen Block aus Tooltip und Blizzards
eigenem Vergleich (Shift), auf der Seite mit genug Platz, nie darüber (seit v0.9.8). Der gerade gespielte
Charakter fehlt dort – für ihn vergleicht das Spiel selbst (Shift). Bei Materialien und Rezepten steht im Tooltip außerdem der **Vorrat** der anderen
Charaktere, z. B.
```
Vorrat bei anderen: 18 Stück
   Gomez: 12 (8 im Inventar, 4 in der Bank)
   Guile: 6 im Inventar
```

**Horde und Allianz** (seit v0.9.8): Hinweise, Vorrat und Materialbestand zählen nur Charaktere
deiner Fraktion – mit der anderen Fraktion kann man nicht handeln oder Post tauschen. Jeder Charakter
merkt sich seine Fraktion beim Login; bis dahin zählt er wie bisher mit. `/ltm daten` zeigt alle
Charaktere mit `[Allianz]`/`[Horde]`, die ausgeblendeten mit „ausgeblendet", noch unbekannte mit
„Fraktion offen – einmal einloggen". Welche Rezepte es gibt, gilt weiter über alle Fraktionen.

**Rezepte im Tooltip** zeigen zusätzlich ihre Materialien und wer wie viel davon hat (alle Charaktere
deiner Fraktion inklusive dir und den Bankcharakteren, Taschen + Bank), grün wenn genug da ist, sonst rot:
```
Materialien je Herstellung (Bestand/benötigt):
   Kupferbarren 14/8: Bankie 10, Guile 4
   Grobes Garn 0/2: niemand
```
Die Zutaten kommen aus den gespeicherten Rezepten. Kennt noch niemand das Rezept, liest Leuchtturm sie aus
dem Tooltip („Benötigt: …"); steht dort keine Zutatenliste, entfällt der Block. Abschaltbar mit
`materialien = false` unter `tooltip` in der Config.

**Charaktere ausnehmen** (in `Config.lua` beim Charakter):
- `nurLager = true` – z. B. der Bankcharakter: Taschen und Bank zählen als Vorrat, er selbst bekommt
  aber keine Hinweise und taucht nicht bei „Könnte brauchen" auf.
- `ausschliessen = true` – wird gar nicht erfasst, schon gespeicherte Daten werden gelöscht.
- Ohne Config: `/ltm vergessen Name` löscht einen Charakter und ignoriert ihn künftig
  (z. B. einen gelöschten Charakter), `/ltm erinnern Name` macht das rückgängig.

## Datenabgleich mit Syncthing
Ein Addon darf keine Dateien lesen und keine Verbindungen aufbauen. Deshalb gibt es ein Hilfsskript.

**Einmalig einrichten (jeder auf seinem PC):**
1. Python 3 installieren (python.org, beim Setup „Add to PATH" anhaken).
2. In Syncthing einen gemeinsamen Ordner anlegen:
   `World of Warcraft\_forever_\Interface\AddOns\Leuchtturm_Sync` – mit allen Mitspielern teilen.
3. Den Ordner `Werkzeug` (aus dem Repo) irgendwohin kopieren, `leuchtturm_sync.ini` öffnen,
   `wow_ordner` und `spieler` eintragen (Julia trägt `spieler = Julia` ein).

**Beim Spielen:** `Abgleich_starten.bat` doppelklicken und das Fenster offen lassen.
Das Skript kopiert nach jedem Logout/Charakterwechsel/Reload deine Variablen-Datei als
`Leuchtturm_Sync\<Spieler>.lua` (jeder schreibt nur seine eigene) und baut daraus
`Leuchtturm\Index.lua`. Neue Spieler tauchen dadurch automatisch auf.

Das Spiel liest die Daten der anderen nur beim Login oder Reload. Beim Login meldet Leuchtturm,
wie alt die Daten der anderen sind; `/ltm daten` zeigt alles, `/ltm neu` lädt frische Daten ein.

**Grenzen:**
- Im Kampf darf ein Addon in Forever keine Buffs lesen. Dann rechnet die Leiste
  ab deinem eigenen Cast hoch. Buffs, die du im Kampf von anderen bekommst
  (oder verlierst, z. B. durch Bannen), sieht sie erst nach dem Kampf.
- Procs im Kampf: Den Buff selbst darf das Addon im Kampf nicht lesen. Dann zählen das
  Leuchten-Signal des Spiels und die Zauberzeit (siehe oben); ob beides in Forever ankommt,
  zeigt `/ltm leiste`.
- Zaubernamen müssen exakt wie im deutschen Client geschrieben sein.
  `/ltm leiste` zeigt „nicht im Zauberbuch", wenn ein Name nicht passt.
- Rezept-Gegenstände werden über den Namen erkannt („Muster: Kupferweste" → Rezept „Kupferweste").

## Neues Modul anlegen
Neue Datei in `Module\`, in `Leuchtturm.toc` eintragen, Aufbau wie `Leiste.lua`:
`ns:RegistriereModul{ name, klassen, specs, standard, init }`. Gemeinsame Hilfen für
Charaktere, Gegenstände und Berufe stehen in `Wissen.lua` (`ns.W`).

## Tests
`tests/alle_tests.sh` spielt alles in einer nachgebauten WoW-Umgebung durch
(Lua 5.1 + Python 3): zwei PCs, Syncthing per Kopie nachgestellt.

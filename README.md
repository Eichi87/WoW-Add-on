# Leuchtturm – WoW: Forever Addon

Eigenes Addon für Daniel und Julia (WoW: Forever, Interface 16001). Eine Klassen-Leiste
erinnert an fehlende oder auslaufende Buffs und Ressourcen; ein Klick wirkt den Zauber.
Keine Automatisierung. Dazu ein charakterübergreifendes Hinweissystem: wer braucht dieses
Rezept, dieses Material, diesen Gegenstand – über alle Spieler, abgeglichen per Syncthing.

Aktueller Stand: **v0.9.8** (Tooltips: Vergleichs-Tooltips anderer Charaktere überlagern sich nicht mehr, Horde und Allianz werden getrennt; v0.9.7: Untote: Wille der Verlassenen leuchtet bei Furcht, Bezauberung oder Schlaf, Klick wirkt ihn; v0.9.6: Krieger: Timer für Demoralisierenden Ruf auf dem Ziel, Klick wirkt ihn; v0.9.5: Läutern: kein Dauer-Alarm mehr; v0.9.4: Richturteil gilt nicht mehr als Siegel-Verbrauch; v0.9.3: Siegel des Furors zählt beim Siegel-Button; v0.9.2: Krieger/Schurke/Paladin: Wetz- und Gewichtssteine, passend zur Waffe, Klick benutzt den besten Stein aus den Taschen; v0.9.1: Mensch: Überlebenswille leuchtet, wenn du betäubt bist; v0.9.0: Paladin: Läutern leuchtet bei entfernbaren Debuffs auf dir oder in der Gruppe; v0.8: Siegel-Button, warnt im Kampf, Klick wirkt das zuletzt benutzte Siegel; v0.7: Gnom: Entfesselungskünstler leuchtet mit eigenem Ton, wenn du festgewurzelt oder verlangsamt bist; v0.6: Schattentrance-Proc und Dämon-Button für den Hexenmeister; noch nicht im Spiel getestet).

## Inhalt
- [`Leuchtturm/`](Leuchtturm/) – der Addon-Ordner, so wie er nach `Interface\AddOns\` kopiert wird
- [`Leuchtturm/LIESMICH.md`](Leuchtturm/LIESMICH.md) – Installation, Config, Befehle, Bedienung
- [`Werkzeug/`](Werkzeug/) – Hilfsskript für den Datenabgleich per Syncthing (Python 3)
- [`tests/`](tests/) – nachgebaute WoW-Umgebung und Gesamttest (`sh tests/alle_tests.sh`)
- [`docs/Erster_Ingame_Test.md`](docs/Erster_Ingame_Test.md), [`docs/Zweiter_Ingame_Test.md`](docs/Zweiter_Ingame_Test.md), [`docs/Test_v0.5.md`](docs/Test_v0.5.md), [`docs/Test_v0.5.1.md`](docs/Test_v0.5.1.md), [`docs/Test_v0.6.md`](docs/Test_v0.6.md), [`docs/Test_v0.7.md`](docs/Test_v0.7.md), [`docs/Test_v0.8.md`](docs/Test_v0.8.md), [`docs/Test_v0.9.md`](docs/Test_v0.9.md), [`docs/Test_v0.9.1.md`](docs/Test_v0.9.1.md), [`docs/Test_v0.9.2.md`](docs/Test_v0.9.2.md) – Anleitungen für die Tests im Spiel
- [`docs/Leuchtturm_Uebergabe.md`](docs/Leuchtturm_Uebergabe.md) – Rahmenbedingungen, Aufbau, Entscheidungen, offene Punkte

## Installation (kurz)
Ordner `Leuchtturm` nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren,
`Config.lua` anpassen, im Spiel `/reload`. Details stehen in der [LIESMICH](Leuchtturm/LIESMICH.md).

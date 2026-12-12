# Leuchtturm v0.9.7 – Testanleitung (Wille der Verlassenen bei Untoten)

Dauer: etwa 5 Minuten mit einem untoten Charakter, dazu nebenbei beim normalen Spielen.
In Forever hebt Wille der Verlassenen **Furcht, Bezauberung und Schlaf** auf (keine Betäubung).

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben).
5. In deiner `Config.lua` den Block `alle = {` suchen. Direkt **nach** dem Eintrag „Überlebenswille“
   (endet mit `"Betäubung", "Betäubt" } },`) diesen Eintrag einfügen:

```lua
        -- Untoter: leuchtet türkis, wenn du verängstigt, bezaubert oder im
        -- Schlaf bist und Wille der Verlassenen bereit ist (2 min Abklingzeit).
        { art = "befreien", titel = "Wille der Verlassenen",
          zauber = { "Wille der Verlassenen", "Will of the Forsaken" },
          voelker = { "Scourge", "Undead" }, gegen = { "FEAR", "CHARM", "SLEEP" }, abklingzeit = 120,
          debuffs = { "Furcht", "Psychischer Schrei", "Schreckensgeheul", "Einschüchternder Ruf",
                      "Verführung", "Gedankenkontrolle", "Winterschlaf", "Stich des Flügeldrachen",
                      "Schlaf", "Untote vertreiben", "Panik" } },
```

6. Speichern, mit einem Untoten einloggen.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer blasser Button mit dem Symbol von Wille der Verlassenen (nur bei Untoten) |
| `/ltm leiste` | Zeile „Wille der Verlassenen: frei, bereit …“ mit den Wegen Kontrollverlust, Debuffs, Steuerung (steht dort „nicht im Zauberbuch“: genauen Namen aus dem Zauberbuch melden) |
| `/ltm test` | Button leuchtet 8 s türkis, Glocke und Text in der Bildschirmmitte |
| `/ltm fessel` (Protokoll an), dann normal spielen | wirst du **verängstigt** (oder bezaubert/eingeschläfert), leuchtet der Button türkis, Glocke, „Furcht: Wille der Verlassenen – klicken!“ |
| dabei auf den Button klicken | Furcht weg, Button blass mit Abklingzeit (ca. 2 min) |
| Betäubung, Wurzeln, Verlangsamung, Flugpfad | **kein** Leuchten |

Tipp: Furcht gibt es z. B. bei Mobs, die „Psychischer Schrei“ oder „Furcht“ wirken, oder im Duell gegen
einen Priester (Psychischer Schrei), Hexenmeister (Furcht) oder Krieger (Einschüchternder Ruf).

## Was ich zurück brauche
- ob der Button erscheint (wenn nicht: wie heißt die Fähigkeit im Zauberbuch genau?)
- bei Furcht: die Chat-Zeile „Furcht erkannt über …“ (Screenshot reicht)
- die Abklingzeit, die der Button nach dem Klick zeigt
- Fehlalarme (wann hat er geleuchtet, obwohl nichts war?) und jede rote Lua-Fehlermeldung

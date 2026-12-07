# Leuchtturm v0.9.0 – Testanleitung (Überlebenswille beim Menschen)

Dauer: etwa 5 Minuten mit einem menschlichen Charakter, dazu nebenbei beim normalen Spielen.

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` vorher an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` daneben stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben),
   damit deine Charaktere erhalten bleiben.
5. In deiner `Config.lua` den Block `alle = {` suchen. Direkt **nach** dem Eintrag „Entfesselungskünstler“
   (endet mit `"Gedankenschinden" } },`) und **vor** der schließenden Zeile `},` diesen Eintrag einfügen.
   Speichern, mit einem Menschen einloggen.

```lua
        -- Mensch: leuchtet türkis, wenn du betäubt bist und Überlebenswille
        -- bereit ist (hebt in Forever nur Betäubungen auf, 3 min Abklingzeit).
        { art = "befreien", titel = "Überlebenswille",
          zauber = { "Überlebenswille", "Will to Survive", "Jeder für sich", "Every Man for Himself" },
          voelker = { "Human" }, gegen = { "STUN" }, abklingzeit = 180,
          debuffs = { "Hammer der Gerechtigkeit", "Nierenhieb", "Fieser Trick", "Erschütternder Schlag",
                      "Hieb", "Anspringen", "Kriegsdonner", "Betäubung", "Betäubt" } },
```

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer blasser Button mit dem Symbol von Überlebenswille (nur bei Menschen) |
| `/ltm leiste` | Zeile „Überlebenswille: frei, bereit …“ mit den Wegen Kontrollverlust, Debuffs, Steuerung |
| `/ltm test` | Button leuchtet 8 s türkis, Glocke und Text in der Bildschirmmitte |
| `/ltm fessel` (Protokoll an), dann normal spielen | wirst du **betäubt**, leuchtet der Button türkis, Glocke, „Betäubung: Überlebenswille – klicken!“ |
| bei Betäubung auf den Button klicken | Betäubung weg, Button blass mit Abklingzeit (ca. 3 min) |
| Wurzeln, Verlangsamung oder Furcht | **kein** Leuchten (Überlebenswille hilft dagegen nicht) |

Tipp: Betäubungen gibt es z. B. bei Mobs mit Schildhieb/Kopfstoß oder im Duell gegen Julia (Paladin: Hammer der Gerechtigkeit, Schurke: Fieser Trick/Nierenhieb).

## Was ich zurück brauche
- ob der Button überhaupt erscheint (wenn nicht: wie heißt die Fähigkeit im Zauberbuch genau?)
- bei Betäubung: die Chat-Zeile „Betäubung erkannt über …“ (Screenshot reicht)
- Fehlalarme: leuchtet er bei etwas, das keine Betäubung war (Furcht, Kopfnuss, Verwandlung, Reittier …)?
- jede rote Lua-Fehlermeldung

# Leuchtturm v0.9.1 – Testanleitung (Wetz- und Gewichtssteine)

Dauer: etwa 10 Minuten mit Guile (oder einem anderen Krieger, Schurken oder Paladin).
Vorher ein paar Steine in die Taschen legen: Rauer/Grober Wetzstein für Schwert, Axt, Dolch,
Rauer/Grober Gewichtsstein für Streitkolben oder Stab (Schmiedekunst oder Händler).

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben).
5. In deiner `Config.lua` den Block `alle = {` suchen (dort steht schon Entfesselungskünstler) und
   **vor** der schließenden Zeile `},` dieses Stück einfügen:

```lua
        { art = "stein", titel = "Stein (Haupthand)", hand = "haupt",
          nurKlassen = { "WARRIOR", "ROGUE", "PALADIN" },
          dauer = 1800, warnenAb = 60, wann = "immer" },
        { art = "stein", titel = "Stein (Nebenhand)", hand = "neben",
          nurKlassen = { "WARRIOR", "ROGUE" },
          dauer = 1800, warnenAb = 60, wann = "immer" },
```

6. Speichern, mit Guile einloggen.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen (Steine in der Tasche, nichts auf der Waffe) | neuer Button mit dem Stein-Symbol, rot, einmal Ton und „Stein (Haupthand) fehlt!“ |
| Maus auf den Button | Tooltip nennt den Stein und wie viele du hast, z. B. „Grober Wetzstein: 3 in den Taschen“ |
| Linksklick | der Stein wird auf die Haupthand-Waffe angewendet (kurze Zauberzeit), danach wird der Button blass |
| `/ltm leiste` | „Stein (Haupthand): aktiv, noch 30m – Klick: …“ und bei der Nebenhand der Grund, warum sie fehlt |
| Waffe tauschen (Schwert ↔ Streitkolben) | Button wechselt zwischen Wetz- und Gewichtsstein; ohne passenden Stein verschwindet er |
| zwei Waffen (falls Guile beidhändig kann) | zweiter Button für die Nebenhand, Klick wirkt auf die Nebenhand |
| `/ltm test` | Button wird 5 s gelb, dann rot |

## Was ich zurück brauche
- ob der Klick den Stein wirklich auf die Waffe legt (oder nur den Stein „in die Hand“ nimmt bzw. eine Fehlermeldung kommt – dann den Text)
- falls eine Frage „Verzauberung ersetzen?“ kommt: ob das stört
- bei einer Faustwaffe: welcher Stein passt (das Spiel sagt es beim Benutzen)
- jede rote Lua-Fehlermeldung

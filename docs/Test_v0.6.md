# Leuchtturm v0.6.1 – Testanleitung (Schattentrance beim Hexenmeister)

Dauer: etwa 10 Minuten mit Gomez.

## Installieren
1. WoW beenden (oder ausloggen).
2. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` daneben stehen lassen).
3. Aus der ZIP den Ordner `Leuchtturm` dorthin kopieren. Wer seine `Config.lua` angepasst hat:
   den neuen Hexenmeister-Eintrag (`art = "proc"`, Schattentrance) in die eigene Config übernehmen.
4. Mit Gomez einloggen.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer Button mit Schattenblitz-Symbol, blass |
| Wichtel (oder deinen Wunschdämon) einmal normal beschwören, dann Dämon wegschicken und auf den Dämon-Button klicken | der Button beschwört jetzt den zuletzt benutzten Dämon, nicht mehr den Leerwandler |
| `/ltm test` eingeben | Schattenblitz-Button leuchtet 10 s violett, zählt herunter, Weckerton, Text „Schattentrance! Schattenblitz ist sofort" in der Bildschirmmitte |
| Mob angreifen und Verderbnis wirken, kämpfen, bis Schattentrance procct (geht nicht jedes Mal) | Button leuchtet violett, Ton, Text |
| während des Leuchtens auf den Button klicken | Schattenblitz fliegt sofort auf dein Ziel, Leuchten geht aus |
| während eines Procs (oder direkt danach) `/ltm leiste` eingeben | Zeile „Schattentrance: PROC aktiv (erkannt über …)" bzw. „bereit, N Procs seit Login", dahinter, welche Wege funktionieren |

## Was ich zurück brauche
- einen Screenshot der Chatausgabe von `/ltm leiste` nach einem Kampf mit mindestens einem Proc
- ob Leuchten, Ton und Text deutlich genug sind (oder zu viel)
- ob der Button auch mal leuchtet, obwohl kein Proc da ist
- jede rote Lua-Fehlermeldung

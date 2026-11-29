# Leuchtturm v0.5.1 – Testanleitung (Tooltip-Hinweise)

Dauer: etwa 10 Minuten. Diese Version korrigiert die „Könnte brauchen"-Zeilen im Tooltip.

## Installieren
Den alten Ordner `Leuchtturm` in `Interface\AddOns` löschen und den neuen aus der ZIP hineinkopieren.
Danach jeden Charakter, der eine Waffe trägt, **einmal einloggen** – erst dann ist gespeichert,
ob er einen Zweihänder trägt (bei alten Daten fragt Leuchtturm das Spiel, das klappt meist auch so).

## Testen
| Schritt | Erwartung |
|---|---|
| Maus über den Schurkendolch | **kein** „Könnte brauchen: … Hexenmeister (Gomez)" mehr |
| Maus über einen seelengebundenen Gegenstand in der Tasche | keine „Könnte brauchen"-Zeilen |
| Maus über eine ungebundene Rüstung, die für mehrere Charaktere passt | bestes Upgrade oben, mit „(Rüstung x statt y)", höchstens 4 Zeilen, rechts daneben bis zu zwei Tooltips der getragenen Teile |
| Maus über eine Waffe mit höherer Mindeststufe für einen anderen Charakter | Zeile mit „(Stufe x statt y)" und Vergleichs-Tooltip |

## Was ich zurück brauche
- Screenshots von Tooltips, bei denen ein Hinweis falsch ist oder fehlt (bitte mit dem Namen des Charakters,
  der laut Hinweis etwas braucht, und was er wirklich trägt)
- jede rote Lua-Fehlermeldung

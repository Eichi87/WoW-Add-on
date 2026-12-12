--[[ ===================================================================
  Leuchtturm – Config
  =====================================================================
  Nach jeder Änderung im Spiel /reload eingeben.

  1) CHARAKTERE
     Schlüssel: "Charaktername" oder "Charaktername-Realm"
     (Realm wie im Spiel, ohne Leerzeichen; "Name-Realm" hat Vorrang).

     spieler: wem der Charakter gehört ("Daniel", "Julia", später z. B.
              "Björn" – beliebig viele). Darunter legt die Datenbasis ihn ab,
              und so heißt die Spielerdatei im Syncthing-Ordner.
              Fehlt ein Charakter hier, einmal /ltm ich <Name> eingeben.
     klasse : wird automatisch erkannt, hier nur zur Kontrolle.
              WARRIOR, PALADIN, HUNTER, ROGUE, PRIEST, SHAMAN, MAGE,
              WARLOCK, DRUID
     rolle  : "Tank", "Heiler" oder "DD" – Buffs können darauf reagieren
              (ohne Angabe gilt "DD")
     spec   : frei wählbarer Text (z. B. "Schutz", "Heilig", "Furor")
     module : optional – Einstellungen nur für diesen Charakter
     nurLager      = true : z. B. Bankcharakter – seine Taschen/Bank zählen als
                            Vorrat, er selbst bekommt aber keine Hinweise
     ausschliessen = true : Charakter wird gar nicht erfasst, gespeicherte
                            Daten werden gelöscht (alternativ /ltm vergessen Name)

  2) LEISTE JE KLASSE (weiter unten)
     art        : "buff" (Standard), "waffe" (Waffenverzauberung),
                  "stein" (Wetz-/Gewichtsstein auf der Waffe),
                  "pet" (Begleiter), "zaehler" (Gegenstand in Taschen),
                  "munition" (angelegte Munition),
                  "proc" (kurzer Proc, z. B. Schattentrance – leuchtet violett),
                  "befreien" (Volksfähigkeit gegen Kontrollverlust, z. B.
                  Entfesselungskünstler, Überlebenswille, Wille der
                  Verlassenen – leuchtet türkis),
                  "debuff" (eigener Debuff auf dem feindlichen Ziel, z. B.
                  Demoralisierender Ruf – rot, wenn er auf dem Ziel fehlt),
                  "reinigen" (Debuff entfernen, z. B. Läutern – leuchtet grün,
                  wenn du einen hast, gelb mit Anzahl, wenn jemand aus der Gruppe)
     titel      : Anzeigename
     zauber     : Zaubername wie im Zauberbuch (deutscher Client!) oder
                  eine Liste – dann zählt jeder davon, gewirkt wird der
                  erste, den der Charakter kennt (also Wichtigstes zuerst)
     zaehltAuch : Buffs, die ebenfalls zählen, aber nicht gewirkt werden
                  (z. B. die Gruppenversion von jemand anderem)
     dauer      : Sekunden; nur Startwert, das Addon lernt die echte
                  Dauer selbst. 0 = dauerhaft (Auren, Aspekte)
     warnenAb   : ab so vielen Restsekunden warnen
     wann       : "kampf" = nur im Kampf warnen, "immer" = auch außerhalb
     rollen     : optional, z. B. { "Tank" } – nur bei dieser Rolle
     specs      : optional, z. B. { "Schutz" } – nur bei dieser Spec
     abStufe    : optional – erst ab dieser Charakterstufe anzeigen
     rechts     : optional – Zauber auf Rechtsklick (z. B. Tier wiederbeleben)
     merken     : optional, true = Linksklick wirkt den Zauber aus der Liste, den
                  du zuletzt selbst gewirkt hast (z. B. Siegel, Aura)
     verbrauchtDurch : optional – Zauber, der den Buff wegnimmt (z. B. ein
                  Zauber, der einen eigenen Buff aufbraucht); danach gilt er sofort als fehlend
     lautNach   : optional – Ton und Bildschirmtext erst, wenn der Buff so viele
                  Sekunden fehlt bzw. ausläuft (der Button leuchtet trotzdem sofort;
                  bei "debuff" nur für "fehlt")
     item       : nur "zaehler": Gegenstands-ID (Seelensplitter = 6265)
     minimum    : nur "zaehler"/"munition": darunter wird gewarnt
     hand       : nur "waffe"/"stein": "haupt" (Standard) oder "neben"
     aura       : nur "proc": Name(n) des Proc-Buffs (z. B. "Schattentrance")
     auraID     : nur "proc": Zauber-ID des Proc-Buffs (Schattentrance = 17941)
     meldung    : nur "proc": eigener Bildschirmtext (sonst "Titel! Zauber ist sofort")
     ton        : nur "proc": eigene Sound-ID (sonst Wecker-Ton)
     zauberzeit : nur "proc": false = Erkennung über Zauberzeit 0 abschalten
     nurKlassen : optional, z. B. { "WARRIOR", "ROGUE" } – nur für diese Klassen
                  (praktisch in der Liste für alle Klassen)
     steine     : nur "stein", optional – eigene Steinlisten (Gegenstands-IDs,
                  bester zuerst): { scharf = { … }, stumpf = { … } }.
                  Ohne Angabe: Verdichteter bis Rauer Wetz- bzw. Gewichtsstein.
     voelker    : optional, z. B. { "Gnome" } – nur bei diesem Volk (englischer
                  Volksname des Spiels: Human, Dwarf, NightElf, Gnome, Orc,
                  Scourge (= Untote), ...)
     abklingzeit: nur "befreien": Startwert in Sekunden (lernt das Addon selbst)
     gegen      : nur "befreien": Arten des Kontrollverlusts, gegen die die
                  Fähigkeit hilft: "ROOT" (Wurzeln), "SNARE" (Verlangsamung),
                  "STUN" (Betäubung), "FEAR" (Furcht), "CHARM" (Bezauberung),
                  "SLEEP" (Schlaf). Ohne Angabe: { "ROOT", "SNARE" }
     typen      : nur "reinigen": je Zauber die Debuff-Typen, die er entfernt
                  ("Magic", "Poison", "Disease", "Curse")
     gruppe     : nur "reinigen": false = nur auf dich achten, nicht auf die Gruppe
     debuffs    : nur "befreien": Debuff-Namen, die als Fessel zählen
                  (zusätzlicher Erkennungsweg, solange Auren lesbar sind)

  3) LEISTE FÜR ALLE KLASSEN (module.leiste.alle)
     Einträge wie oben, die jede Klasse bekommt – z. B. Volksfähigkeiten.
     Angezeigt wird nur, was der Charakter im Zauberbuch hat.

  Zauber, die ein Charakter (noch) nicht kennt, werden einfach nicht
  angezeigt. /ltm leiste zeigt, was gefunden wurde – so fallen auch
  Tippfehler in Zaubernamen auf.
=================================================================== ]]

Leuchtturm_Config = {

  charaktere = {
    -- Namen ersetzen bzw. Zeilen ergänzen:
    ["Guile"]          = { spieler = "Daniel", klasse = "WARRIOR", rolle = "DD" },
    ["Paladinname"]    = { spieler = "Daniel", klasse = "PALADIN", rolle = "Tank",   spec = "Schutz" },
    ["Druidenname"]    = { spieler = "Julia",  klasse = "DRUID",   rolle = "Tank",   spec = "Wilder Kampf" },
    ["Priestername"]   = { spieler = "Julia",  klasse = "PRIEST",  rolle = "Heiler", spec = "Heilig" },
    ["Jaegername"]     = { spieler = "Daniel", klasse = "HUNTER",  rolle = "DD" },
    ["Magiername"]     = { spieler = "Julia",  klasse = "MAGE",    rolle = "DD" },
    ["Gomez"]          = { spieler = "Daniel", klasse = "WARLOCK", rolle = "DD" },
    ["Schamanenname"]  = { spieler = "Julia",  klasse = "SHAMAN",  rolle = "DD" },
    -- Bankcharakter: ["Bankname"] = { spieler = "Daniel", nurLager = true },
    -- weitere Spieler einfach dazuschreiben, z. B.:
    -- ["Bjoernsname"] = { spieler = "Björn", klasse = "ROGUE", rolle = "DD" },
  },

  module = {

    -- Hinweissystem (v0.4). aktiv = false schaltet ein Modul ab.
    daten    = { aktiv = true },                         -- Datenbasis (Pflicht für die anderen)
    beute    = { aktiv = true, sperreSekunden = 60,      -- Hinweise beim Looten
                 nebenberufFarben = { "orange", "gelb" } }, -- Kochen/Erste Hilfe: Material nur bei diesen Farben
    tooltip  = { aktiv = true, vergleiche = 2,           -- "Könnte brauchen" + Vergleichs-Tooltips
                 maxZeilen = 4,                          -- höchstens so viele "Könnte brauchen"-Zeilen
                 altWarnungStunden = 24,                 -- ab diesem Alter steht der Datenstand dabei
                 vorrat = true,                          -- "Vorrat bei anderen: 18 Stück" bei Materialien
                 vorratZeilen = 3,                       -- so viele Charaktere darunter, Rest zusammengefasst
                 materialien = true },                   -- Rezepte: Materialien und wer sie hat
    abgleich = { aktiv = true, meldungBeimLogin = true },-- Daten der anderen über Index.lua

    leiste = {
      aktiv          = true,
      groesse        = 56,     -- Kantenlänge der Buttons in Pixeln
      abstand        = 8,      -- Abstand zwischen den Buttons
      ton            = true,   -- Warnton
      bildschirmText = true,   -- große Raid-Warnung in der Bildschirmmitte
      alphaAktiv     = 0.35,   -- Deckkraft, solange ein Buff sicher läuft (0 = unsichtbar)
      alphaRuhe      = 0.6,    -- Deckkraft, wenn er fehlt, aber gerade nicht gewarnt wird

      -- für alle Klassen (Volksfähigkeiten); nur sichtbar, wenn bekannt
      alle = {
        -- Gnom: leuchtet türkis, wenn du festgewurzelt oder verlangsamt bist
        -- und die Fähigkeit bereit ist. Klick wirkt sie. /ltm fessel = Protokoll.
        { art = "befreien", titel = "Entfesselungskünstler",
          zauber = { "Entfesselungskünstler", "Escape Artist" }, voelker = { "Gnome" },
          abklingzeit = 105,
          debuffs = { "Frostnova", "Wucherwurzeln", "Netz", "Kniesehne", "Zurechtstutzen",
                      "Frostblitz", "Kältekegel", "Frostschock", "Erdbindung", "Benommen",
                      "Erschütternder Schuss", "Verkrüppelndes Gift", "Gedankenschinden" } },
        -- Mensch: leuchtet türkis, wenn du betäubt bist und Überlebenswille
        -- bereit ist (hebt in Forever nur Betäubungen auf, 3 min Abklingzeit).
        { art = "befreien", titel = "Überlebenswille",
          zauber = { "Überlebenswille", "Will to Survive", "Jeder für sich", "Every Man for Himself" },
          voelker = { "Human" }, gegen = { "STUN" }, abklingzeit = 180,
          debuffs = { "Hammer der Gerechtigkeit", "Nierenhieb", "Fieser Trick", "Erschütternder Schlag",
                      "Hieb", "Anspringen", "Kriegsdonner", "Betäubung", "Betäubt" } },
        -- Untoter: leuchtet türkis, wenn du verängstigt, bezaubert oder im
        -- Schlaf bist und Wille der Verlassenen bereit ist (2 min Abklingzeit).
        { art = "befreien", titel = "Wille der Verlassenen",
          zauber = { "Wille der Verlassenen", "Will of the Forsaken" },
          voelker = { "Scourge", "Undead" }, gegen = { "FEAR", "CHARM", "SLEEP" }, abklingzeit = 120,
          debuffs = { "Furcht", "Psychischer Schrei", "Schreckensgeheul", "Einschüchternder Ruf",
                      "Verführung", "Gedankenkontrolle", "Winterschlaf", "Stich des Flügeldrachen",
                      "Schlaf", "Untote vertreiben", "Panik" } },
        -- Wetz-/Gewichtsstein: passend zur Waffe (Klinge = Wetzstein, stumpf =
        -- Gewichtsstein). Button nur, wenn ein passender Stein in den Taschen ist;
        -- Klick benutzt den besten davon auf die Waffe. Nebenhand nur mit Waffe dort.
        { art = "stein", titel = "Stein (Haupthand)", hand = "haupt",
          nurKlassen = { "WARRIOR", "ROGUE", "PALADIN" },
          dauer = 1800, warnenAb = 60, wann = "immer" },
        { art = "stein", titel = "Stein (Nebenhand)", hand = "neben",
          nurKlassen = { "WARRIOR", "ROGUE" },
          dauer = 1800, warnenAb = 60, wann = "immer" },
        -- Demoralisierender Ruf (Krieger) / Demoralisierendes Gebrüll (Druide):
        -- im Kampf rot, wenn der Debuff auf deinem feindlichen Ziel fehlt, gelb
        -- in den letzten 5 s. Ton erst nach 3 s ohne Debuff. Klick wirkt ihn.
        -- Der Ruf/das Gebrüll des anderen zählt mit.
        { art = "debuff", titel = "Demoralisierender Ruf",
          zauber = { "Demoralisierender Ruf", "Demoralisierendes Gebrüll" },
          nurKlassen = { "WARRIOR", "DRUID" },
          dauer = 30, warnenAb = 5, wann = "kampf", lautNach = 3 },
      },

      klassen = {

        WARRIOR = {
          { titel = "Schlachtruf", zauber = "Schlachtruf", dauer = 120, warnenAb = 15, wann = "kampf" },
        },

        PALADIN = {
          { titel = "Zorn der Gerechtigkeit", zauber = "Zorn der Gerechtigkeit",
            dauer = 1800, warnenAb = 60, wann = "immer", rollen = { "Tank" } },
          -- Siegel: Richturteil verbraucht es in Forever nicht (Daniel, 08.12.).
          -- Dauer lernt das Addon selbst. Warnt nur im Kampf; der Button leuchtet
          -- sofort rot, Ton und Bildschirmtext kommen erst, wenn 5 s lang kein
          -- Siegel aktiv ist.
          -- Linksklick wirkt das Siegel, das du zuletzt selbst gewirkt hast.
          { titel = "Siegel",
            zauber = { "Siegel der Rechtschaffenheit", "Siegel des Befehls", "Siegel des Kreuzfahrers",
                       "Siegel der Weisheit", "Siegel des Lichts", "Siegel der Gerechtigkeit",
                       "Siegel des Furors" },
            dauer = 30, warnenAb = 5, wann = "kampf", lautNach = 5, merken = true },
          -- Läutern (ab Stufe 42; vorher Reinigung des Glaubens): leuchtet grün mit
          -- Ton, wenn du einen Debuff hast, den du entfernen kannst – Linksklick
          -- wirkt auf dich. Gelb mit Zahl: so viele aus der Gruppe haben einen –
          -- Mitglied anklicken, dann Rechtsklick auf den Button (wirkt aufs Ziel).
          { art = "reinigen", titel = "Läutern",
            zauber = { "Läutern", "Reinigung des Glaubens" },
            typen = { ["Läutern"] = { "Magic", "Poison", "Disease" },
                      ["Reinigung des Glaubens"] = { "Poison", "Disease" } } },
          { titel = "Segen (Tank)",
            zauber = { "Segen der Könige", "Segen des Refugiums", "Segen der Macht" },
            zaehltAuch = { "Großer Segen der Könige", "Großer Segen des Refugiums", "Großer Segen der Macht" },
            dauer = 300, warnenAb = 30, wann = "immer", rollen = { "Tank" } },
          { titel = "Segen",
            zauber = { "Segen der Könige", "Segen der Macht", "Segen der Weisheit" },
            zaehltAuch = { "Großer Segen der Könige", "Großer Segen der Macht", "Großer Segen der Weisheit" },
            dauer = 300, warnenAb = 30, wann = "immer", rollen = { "DD", "Heiler" } },
          { titel = "Aura",
            zauber = { "Aura der Hingabe", "Vergeltungsaura", "Konzentrationsaura", "Aura der Heiligkeit",
                       "Aura des Schattenwiderstands", "Aura des Frostwiderstands", "Aura des Feuerwiderstands" },
            dauer = 0, wann = "immer", merken = true },
        },

        DRUID = {
          { titel = "Mal der Wildnis", zauber = "Mal der Wildnis", zaehltAuch = { "Gabe der Wildnis" },
            dauer = 1800, warnenAb = 60, wann = "immer" },
          { titel = "Dornen", zauber = "Dornen", dauer = 600, warnenAb = 30, wann = "immer" },
          { titel = "Omen der Klarsicht", zauber = "Omen der Klarsicht", dauer = 600, warnenAb = 30, wann = "immer" },
        },

        PRIEST = {
          { titel = "Seelenstärke", zauber = "Machtwort: Seelenstärke", zaehltAuch = { "Gebet der Seelenstärke" },
            dauer = 1800, warnenAb = 60, wann = "immer" },
          { titel = "Inneres Feuer", zauber = "Inneres Feuer", dauer = 600, warnenAb = 30, wann = "immer" },
          { titel = "Göttlicher Willen", zauber = "Göttlicher Willen", zaehltAuch = { "Gebet des Willens" },
            dauer = 1800, warnenAb = 60, wann = "immer" },
        },

        HUNTER = {
          { titel = "Aspekt", zauber = { "Aspekt des Falken", "Aspekt des Affen" },
            zaehltAuch = { "Aspekt des Geparden", "Aspekt des Rudels", "Aspekt der Wildnis", "Aspekt der Bestie" },
            dauer = 0, wann = "immer" },
          { titel = "Aura des Volltreffers", zauber = "Aura des Volltreffers", dauer = 1800, warnenAb = 60, wann = "immer" },
          { art = "pet", titel = "Begleiter", zauber = "Tier rufen", rechts = "Tier wiederbeleben" },
          { art = "munition", titel = "Munition", minimum = 200 },
        },

        MAGE = {
          { titel = "Arkane Intelligenz", zauber = "Arkane Intelligenz", zaehltAuch = { "Arkane Brillanz" },
            dauer = 1800, warnenAb = 60, wann = "immer" },
          { titel = "Rüstung", zauber = { "Eisrüstung", "Frostrüstung", "Magische Rüstung" },
            dauer = 1800, warnenAb = 60, wann = "immer" },
        },

        WARLOCK = {
          { titel = "Rüstung", zauber = { "Dämonenrüstung", "Dämonenhaut" },
            dauer = 1800, warnenAb = 60, wann = "immer" },
          -- Linksklick beschwört den Dämon, den du zuletzt selbst beschworen hast;
          -- solange es den noch nicht gibt, den ersten bekannten dieser Liste
          { art = "pet", titel = "Dämon",
            zauber = { "Leerwandler beschwören", "Wichtel beschwören", "Sukkubus beschwören", "Teufelsjäger beschwören" } },
          { art = "zaehler", titel = "Seelensplitter", item = 6265, minimum = 3, abStufe = 10 },
          -- Talent „Einbruch der Nacht“: Schattentrance macht den nächsten
          -- Schattenblitz sofort. Klick wirkt Schattenblitz aufs Ziel.
          { art = "proc", titel = "Schattentrance", zauber = "Schattenblitz",
            aura = { "Schattentrance", "Shadow Trance" }, auraID = 17941, dauer = 10 },
        },

        SHAMAN = {
          { titel = "Blitzschlagschild", zauber = "Blitzschlagschild", dauer = 600, warnenAb = 30, wann = "immer" },
          -- Verstärker: Windzorn zuerst; Elementar: Flammenzunge nach vorne ziehen
          { art = "waffe", titel = "Waffe",
            zauber = { "Waffe des Windzorns", "Waffe der Flammenzunge", "Waffe des Felsbeißers" },
            zaehltAuch = { "Waffe des Frostbrands" }, dauer = 300, warnenAb = 30 },
        },

      },
    },

  },
}

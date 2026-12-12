--[[ Leuchtturm – Modul: Klassen-Leiste (alle Klassen)

  Was überwacht wird, steht in Config.lua unter module.leiste.klassen.
  Jeder Eintrag wird ein Button in einer gemeinsamen Leiste:
   - blass/grau: alles in Ordnung
   - gelb pulsierend: läuft bald aus / wird knapp / Begleiter unglücklich
   - rot pulsierend: fehlt / leer
  Linksklick wirkt den Zauber (auf dich selbst), Rechtsklick ggf. einen
  zweiten (z. B. Tier wiederbeleben). Verschieben und skalieren:
  /ltm verschieben (Griff erscheint, ziehen + Mausrad), /ltm groesse 80,
  oder Shift + Rechtsklick ziehen. Nicht im Kampf; je Charakter gespeichert.

  Arten (Feld "art" in der Config):
   buff     – Buff auf dir (Standard). Mit merken = true wirkt der Klick den
              zuletzt selbst gewirkten Zauber (Paladin: Siegel, Aura);
              verbrauchtDurch = Zauber, der den Buff wegnimmt (derzeit ungenutzt;
              Richturteil verbraucht das Siegel in Forever nicht).
   waffe    – Waffenverzauberung (Schamane)
   stein    – Wetz-/Gewichtsstein auf der Waffe (Haupt- oder Nebenhand).
              Passend zur Waffenart: Klinge (Schwert, Axt, Dolch, Stangenwaffe)
              = Wetzstein, stumpf (Streitkolben, Stab) = Gewichtsstein,
              Faustwaffe = beides. Klick benutzt den besten Stein aus den
              Taschen auf die Waffe. Ohne passenden Stein kein Button.
   pet      – Begleiter vorhanden / glücklich (Jäger, Hexenmeister)
   zaehler  – Anzahl eines Gegenstands in den Taschen (Seelensplitter)
   munition – angelegte Munition (Jäger)
   proc     – kurzzeitiger Proc (Hexenmeister: Schattentrance). Blass, solange
              nichts los ist; bei Proc leuchtet der Button violett, dazu Ton
              und Bildschirmtext. Linksklick wirkt den Zauber aufs Ziel.
   debuff   – eigener Debuff auf dem feindlichen Ziel (Krieger: Demoralisierender
              Ruf, Druide: Demoralisierendes Gebrüll). Blass ohne feindliches
              Ziel; fehlt der Debuff auf dem Ziel, leuchtet der Button rot, läuft
              er bald aus, gelb mit Restsekunden. Linksklick wirkt den Zauber.
              Erkennung über die Debuffs des Ziels (wenn lesbar) – fremde zählen
              mit (zaehltAuch). Sperrt Forever sie im Kampf, rechnet Leuchtturm ab
              deinem letzten eigenen Cast (gilt dann für jedes Ziel, da flächig).
   reinigen – Debuff entfernen (Paladin: Läutern / Reinigung des Glaubens).
              Blass, solange nichts zu entfernen ist. Hast du selbst einen
              Debuff, den du entfernen kannst, leuchtet der Button grün, dazu
              Ton und Bildschirmtext; Linksklick wirkt auf dich. Hat nur jemand
              aus der Gruppe einen, leuchtet er gelb mit der Anzahl (ohne Ton);
              Rechtsklick wirkt auf dein Ziel – das Mitglied also anklicken.
   befreien – Volksfähigkeit gegen Kontrollverlust: Gnom Entfesselungskünstler
              (Wurzeln/Verlangsamung), Mensch Überlebenswille (Betäubung),
              Untoter Wille der Verlassenen (Furcht/Bezauberung/Schlaf);
              welche Arten zählen, sagt das Config-Feld gegen.
              Blass, solange du frei bist (mit Abklingzeit); bist du
              gefesselt/betäubt/verängstigt und ist die Fähigkeit bereit,
              leuchtet der Button türkis, dazu Ton und Bildschirmtext.
              Erkennung über bis zu sechs Wege (siehe PruefeFessel), /ltm fessel
              schreibt jede Erkennung in den Chat.

  Im Kampf sperrt Forever das Auslesen von Buffs (ggf. auch
  Waffenverzauberungen). Dann rechnet Leuchtturm ab deinem eigenen Cast
  hoch und gleicht nach dem Kampf mit dem echten Stand ab.
]]

local ADDON, ns = ...

local TAKT             = 0.1   -- Anzeige
local TAKT_LANGSAM     = 1.0   -- Gegenstände, Begleiter, Waffe
local DAUERHAFT        = math.huge
local STUMM_NACH_LADEN = 3     -- Sekunden Ruhe nach Ladebildschirm

local MELDUNGEN = {
  buff     = { bald = "%s läuft aus!",       fehlt = "%s fehlt!" },
  waffe    = { bald = "%s läuft aus!",       fehlt = "%s fehlt!" },
  stein    = { bald = "%s läuft aus!",       fehlt = "%s fehlt!" },
  pet      = { bald = "%s ist unglücklich!", fehlt = "%s fehlt!" },
  zaehler  = { bald = "%s wird knapp!",      fehlt = "%s: keine mehr!" },
  munition = { bald = "%s wird knapp!",      fehlt = "%s: keine mehr!" },
  proc     = { bald = "%s!",                 fehlt = "%s!" },
  befreien = { bald = "%s!",                 fehlt = "%s!" },
  reinigen = { bald = "%s!",                 fehlt = "%s!" },
  debuff   = { bald = "%s läuft aus!",       fehlt = "%s fehlt auf dem Ziel!" },
}
local REINIGEN_FARBE = { 0.3, 1, 0.3 }    -- grün
local TYP_DE = { Magic = "Magie", Poison = "Gift", Disease = "Krankheit", Curse = "Fluch" }
local PROC_FARBE   = { 0.75, 0.35, 1 }   -- violett
local FESSEL_FARBE = { 0.2, 0.9, 1 }     -- türkis
local GRUNDTEMPO   = 7                   -- normale Laufgeschwindigkeit (Meter/s)
local TASTE_WARTEN = 0.4                 -- so lange Bewegungstaste ohne Bewegung = festgewurzelt
local GCD          = 1.5                 -- kürzere Abklingzeiten sind nur die globale

-- Kontrollverlust-Arten, gegen die ein "befreien"-Eintrag ohne Feld gegen hilft
local GEGEN_STANDARD = { "ROOT", "SNARE" }
local KONTROLLE_WARTEN = 0.3             -- so lange ohne Kontrolle und Stillstand = betäubt (Weg 5)
local KONTROLLE_DE = { STUN = "Betäubung", STUN_MECHANIC = "Betäubung", FEAR = "Furcht",
  FEAR_MECHANIC = "Furcht", CHARM = "Bezauberung", CONFUSE = "Verwirrung", POSSESS = "Besessenheit",
  SILENCE = "Stille", PACIFY = "Befriedung", PACIFYSILENCE = "Befriedung", DISARM = "Entwaffnung",
  SCHOOL_INTERRUPT = "Unterbrechung", ROOT = "Wurzeln", SNARE = "Verlangsamung", SLEEP = "Schlaf" }
-- Name für einen Treffer über die Debuff-Liste (Weg 3), je nach Feld gegen
local function DebuffArt(gegen)
  if gegen.ROOT or gegen.SNARE then return "Gefesselt" end
  if gegen.STUN then return "Betäubung" end
  if gegen.FEAR then return "Furcht" end
  return "Kontrollverlust"
end

-- Bewegungstasten (Weg 4): Name der Spielfunktion → Taste
local BEWEGUNG = {
  MoveForwardStart = { "vor", true },   MoveForwardStop = { "vor", false },
  MoveBackwardStart = { "rueck", true }, MoveBackwardStop = { "rueck", false },
  StrafeLeftStart = { "links", true },  StrafeLeftStop = { "links", false },
  StrafeRightStart = { "rechts", true }, StrafeRightStop = { "rechts", false },
}

-- Wetz- und Gewichtssteine (Classic), bester zuerst. Namen liefert das Spiel.
local STEINE = {
  scharf = { 12404, 7964, 2871, 2863, 2862 },  -- Verdichteter, Robuster, Schwerer, Grober, Rauer Wetzstein
  stumpf = { 12643, 7965, 3241, 3240, 3239 },  -- Verdichteter, Robuster, Schwerer, Grober, Rauer Gewichtsstein
}
-- Waffen-Unterklasse (Item-Klasse 2) → welche Steine passen
local WAFFENART = {
  [0] = "scharf", [1] = "scharf", [6] = "scharf", [7] = "scharf", [8] = "scharf", [15] = "scharf",
  [4] = "stumpf", [5] = "stumpf", [10] = "stumpf",
  [13] = "beide",   -- Faustwaffen: im Client ungeprüft, daher beide Sorten
}
local WAFFENART_TEXT = { scharf = "Klinge – Wetzstein", stumpf = "stumpf – Gewichtsstein",
                         beide = "Faustwaffe – Wetz- oder Gewichtsstein" }
local HAND_PLATZ = { haupt = 16, neben = 17 }

local function AlsListe(x)
  if type(x) == "table" then return x end
  if x ~= nil then return { x } end
  return {}
end

local function Enthaelt(liste, wert)
  for _, v in ipairs(liste or {}) do
    if v == wert then return true end
  end
  return false
end

local function Zeitformat(rest)
  if rest >= 60 then return ("%dm"):format(math.ceil(rest / 60)) end
  return ("%d"):format(math.ceil(rest))
end

-- Ruft f geschützt auf; liefert nil, falls Fehler oder ein Secret dabei ist
local function Pruefe(ok, ...)
  if not ok then return nil end
  for i = 1, select("#", ...) do
    if ns.IstGeheim((select(i, ...))) then return nil end
  end
  return ...
end
local function Sicher(f, ...)
  return Pruefe(pcall(f, ...))
end

local function Gegenstandsanzahl(id)
  if C_Item and C_Item.GetItemCount then return Sicher(C_Item.GetItemCount, id) end
  if GetItemCount then return Sicher(GetItemCount, id) end
end

-- Item-Klasse und -Unterklasse (ohne Server-Anfrage, wenn möglich)
local function ItemKlasse(id)
  local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  if f then
    local ok, _, _, _, _, _, klasse, unterklasse = pcall(f, id)
    if ok and klasse then return klasse, unterklasse end
  end
  f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if f then
    local ok, name, _, _, _, _, _, _, _, _, _, _, klasse, unterklasse = pcall(f, id)
    if ok and name then return klasse, unterklasse end
  end
end

local function ItemName(id)
  if C_Item and C_Item.GetItemNameByID then
    local ok, n = pcall(C_Item.GetItemNameByID, id)
    if ok and n then return n end
  end
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  local n = f and Sicher(f, id)
  return n or ("Gegenstand " .. id)
end

local function GegenstandsIcon(id)
  if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
  if GetItemIcon then return GetItemIcon(id) end
end

-- Zauberzeit eines bekannten Zaubers in ms (nil = unbekannt/gesperrt)
local function Zauberzeit(name)
  if not name then return nil end
  if C_Spell and C_Spell.GetSpellInfo then
    local ok, info = pcall(C_Spell.GetSpellInfo, name)
    if ok and type(info) == "table" and type(info.castTime) == "number"
        and not ns.IstGeheim(info.castTime) then
      return info.castTime
    end
    return nil
  end
  if GetSpellInfo then
    local z = select(4, Sicher(GetSpellInfo, name))
    if type(z) == "number" then return z end
  end
end

local function Menge(liste)
  local t = {}
  for _, v in ipairs(liste or {}) do t[v] = true end
  return t
end

local function MunitionsPlatz()
  if not GetInventorySlotInfo then return nil end
  local ok, platz = pcall(GetInventorySlotInfo, "AMMOSLOT")
  if ok and type(platz) == "number" then return platz end
end

ns:RegistriereModul({
  name    = "leiste",
  titel   = "Klassen-Leiste",
  klassen = nil, -- alle; was angezeigt wird, kommt aus der Config

  standard = {
    aktiv            = true,
    groesse          = 56,
    abstand          = 8,
    ton              = true,
    bildschirmText   = true,
    alphaAktiv       = 0.35,
    alphaRuhe        = 0.6,
    warnenAbSekunden = 30,
    wann             = "immer",
  },

  init = function(ctx, einst, db)
    -- Charakter-eigene Liste (module.leiste.liste) hat Vorrang vor der Klassenliste;
    -- dazu kommen die Einträge für alle Klassen (module.leiste.alle, z. B. Volksfähigkeiten)
    local quelle = {}
    for _, e in ipairs(einst.liste or (einst.klassen and einst.klassen[ctx.klasse]) or {}) do quelle[#quelle + 1] = e end
    for _, e in ipairs(einst.alle or {}) do quelle[#quelle + 1] = e end
    if #quelle == 0 then return end

    db.dauer = db.dauer or {}
    db.letzter = db.letzter or {}   -- pet: zuletzt beschworener Begleiter je Eintrag

    -- gegen = { "STUN" } usw.; STUN zählt auch STUN_MECHANIC, FEAR auch FEAR_MECHANIC
    local function GegenMenge(liste)
      local m = {}
      for _, a in ipairs(AlsListe(liste or GEGEN_STANDARD)) do
        a = tostring(a):upper()
        m[a] = true
        if a == "STUN" or a == "FEAR" then m[a .. "_MECHANIC"] = true end
      end
      return m
    end

    -- -----------------------------------------------------------------
    -- Einträge aufbereiten
    -- -----------------------------------------------------------------
    local eintraege = {}
    local rolle = ctx.rolle or "DD"   -- ohne Angabe in der Config: DD
    for _, e in ipairs(quelle) do
      local klassePasst = (e.nurKlassen == nil) or Enthaelt(AlsListe(e.nurKlassen), ctx.klasse)
      local rollePasst = klassePasst and ((e.rollen == nil) or Enthaelt(e.rollen, rolle))
      local specPasst  = (e.specs  == nil) or Enthaelt(e.specs,  ctx.spec)
      if rollePasst and specPasst and not Enthaelt(einst.aus, e.titel) then
        local art    = e.art or "buff"
        local zauber = AlsListe(e.zauber)
        local zaehlt = {}
        for _, n in ipairs(zauber) do zaehlt[n] = true end
        for _, n in ipairs(AlsListe(e.zaehltAuch)) do zaehlt[n] = true end
        eintraege[#eintraege + 1] = {
          art        = art,
          titel      = e.titel or zauber[1] or art,
          zauber     = zauber,
          rechts     = AlsListe(e.rechts),
          zaehlt     = zaehlt,
          startDauer = e.dauer or (art == "waffe" and 300 or art == "proc" and 10 or art == "debuff" and 30 or 1800),
          -- nur "stein": eigene Steinlisten möglich (steine = { scharf = {…}, stumpf = {…} })
          steine     = (type(e.steine) == "table" and e.steine) or STEINE,
          steinID    = nil,   -- gewählter Stein (Gegenstands-ID)
          steinAnzahl = 0,
          grund      = nil,   -- warum kein Button (für /ltm leiste)
          voelker    = e.voelker and Menge(AlsListe(e.voelker)) or nil,
          warnenAb   = e.warnenAb or einst.warnenAbSekunden,
          wann       = e.wann or einst.wann,
          abStufe    = e.abStufe or 0,
          item       = e.item,
          minimum    = e.minimum or 1,
          hand       = e.hand or "haupt",
          meldung    = MELDUNGEN[art] or MELDUNGEN.buff,
          merken     = e.merken == true,            -- Linksklick = zuletzt selbst gewirkter Zauber
          verbraucht = Menge(AlsListe(e.verbrauchtDurch)), -- dieser Zauber nimmt den Buff weg
          lautNach   = e.lautNach or 0,             -- Ton/Text erst nach so vielen Sekunden
          zustandSeit = 0,
          gewarnt    = true,
          ablauf     = nil,   -- buff/waffe: GetTime() des Auslaufens; DAUERHAFT; nil = fehlt
          dauer      = nil,
          wert       = nil,   -- zaehler/munition: Anzahl
          petStatus  = nil,   -- pet: "da" | "weg" | "ungluecklich"
          zustand    = nil,
          sichtbar   = false,
          bekannt    = nil,   -- Zauber auf Linksklick
          -- nur "proc":
          auraNamen  = Menge(AlsListe(e.aura)),
          auraIDs    = Menge(AlsListe(e.auraID)),
          pruefeZeit = e.zauberzeit ~= false,
          procText   = e.meldung,
          procTon    = e.ton,
          procAktiv  = false,
          auraStand  = nil,   -- true/false = Aura gelesen, nil = gesperrt/unbekannt
          overlayBis = nil,   -- Leuchten-Ereignis des Spiels gesehen (mit Zeitlimit)
          testBis    = nil,
          anzahl     = 0,     -- Procs seit Login
          quelle     = nil,   -- woran der letzte Proc erkannt wurde
          -- nur "befreien":
          debuffs    = Menge(AlsListe(e.debuffs)),
          abklingzeit = e.abklingzeit or 105,
          gegen      = GegenMenge(e.gegen),
          fesselArt  = nil,   -- "Wurzeln" | "Verlangsamung" | "Betäubung" | "Furcht" | … | nil = frei
          wege       = {},    -- Stand je Erkennungsweg für /ltm leiste
          treffer    = {},    -- Erkennungen je Weg seit Login
          cdBis      = nil,   -- Abklingzeit läuft bis (GetTime())
          gewirkt    = nil,   -- eigener Cast (für die Schätzung, wenn das Spiel sperrt)
          -- nur "reinigen":
          typen      = e.typen or {},   -- Zauber → entfernbare Debuff-Typen
          gruppeAn   = e.gruppe ~= false,
          selbst     = false, -- du hast einen entfernbaren Debuff
          selbstTyp  = nil,
          gruppeN    = 0,     -- so viele andere in der Gruppe haben einen
          reinigWege = {},
          -- nur "debuff":
          ziel       = false, -- feindliches Ziel im Kampf vorhanden
          castAblauf = nil,   -- eigener Timer ab letztem Cast (wenn Ziel-Debuffs gesperrt)
          testAblauf = nil,
          debuffWeg  = nil,   -- "Aura" | "eigener Timer" | "Test"
        }
        if art == "reinigen" and #eintraege[#eintraege].rechts == 0 then
          eintraege[#eintraege].rechts = zauber   -- Rechtsklick: derselbe Zauber aufs Ziel
        end
      end
    end
    if #eintraege == 0 then return end

    local imKampf    = InCombatLockdown()
    local testBis    = nil
    local stummBis   = GetTime() + STUMM_NACH_LADEN
    local letzterTon = 0

    local function DauerFuer(name, e)
      local d = db.dauer[name]
      if d == nil then d = e.startDauer end
      return d
    end

    -- -----------------------------------------------------------------
    -- Lesen: Buffs, Waffe, Begleiter, Gegenstände
    -- -----------------------------------------------------------------
    local function LeseAuren()
      if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then
        return nil
      end
      local ok, ergebnis = pcall(function()
        local t = {}
        for i = 1, 40 do
          local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
          if not aura then break end
          if ns.IstGeheim(aura.name) then return nil end
          local q = aura.sourceUnit
          local eintrag = {
            ende  = aura.expirationTime or 0,
            dauer = aura.duration or 0,
            mir   = (not ns.IstGeheim(q)) and q == "player",
          }
          t[aura.name] = eintrag
          local id = aura.spellId
          if type(id) == "number" and not ns.IstGeheim(id) then t[id] = eintrag end
        end
        return t
      end)
      if ok then return ergebnis end
    end

    local function AktualisiereBuffs()
      local auren = LeseAuren()
      for _, e in ipairs(eintraege) do
        if e.art == "proc" then
          if not auren then
            e.auraStand, e.auraEnde = nil, nil   -- gesperrt: andere Wege zählen
          else
            local a
            for name in pairs(e.auraNamen) do a = a or auren[name] end
            for id in pairs(e.auraIDs) do a = a or auren[id] end
            e.auraStand = a ~= nil
            e.auraEnde  = a and a.ende > 0 and a.ende or nil
          end
        end
      end
      if not auren then return end           -- gesperrt: Schätzungen behalten
      for _, e in ipairs(eintraege) do
        if e.art == "buff" then
          local gefunden
          for name in pairs(e.zaehlt) do
            local a = auren[name]
            if a then
              gefunden = a
              if a.mir and Enthaelt(e.zauber, name) then db.dauer[name] = a.dauer end
              break
            end
          end
          if not gefunden then
            e.ablauf, e.dauer = nil, nil
          elseif gefunden.ende > 0 then
            e.ablauf, e.dauer = gefunden.ende, gefunden.dauer
          else
            e.ablauf, e.dauer = DAUERHAFT, 0
          end
        end
      end
    end

    local function LeseWaffe(e)
      if not GetWeaponEnchantInfo then return end
      local hatH, restH, _, _, hatN, restN = Sicher(GetWeaponEnchantInfo)
      if hatH == nil then return end         -- gesperrt
      local hat, rest
      if e.hand == "neben" then hat, rest = hatN, restN else hat, rest = hatH, restH end
      if hat and rest and rest > 0 then
        local sek = rest / 1000
        e.ablauf = GetTime() + sek
        e.dauer  = math.max(e.dauer or 0, e.startDauer, sek)
      else
        e.ablauf, e.dauer = nil, nil
      end
    end

    local function LesePet(e)
      local da = Sicher(UnitExists, "pet")
      if da == nil then return end           -- gesperrt: alten Stand behalten
      local tot = da and Sicher(UnitIsDead, "pet")
      if not da or tot then e.petStatus = "weg" return end
      local glueck = GetPetHappiness and Sicher(GetPetHappiness)
      e.petStatus = (glueck == 1) and "ungluecklich" or "da"
    end

    local munitionsPlatz = MunitionsPlatz()
    local function LeseMunition(e)
      if not munitionsPlatz then return end
      local id = Sicher(GetInventoryItemID, "player", munitionsPlatz)
      if not id then e.wert = 0 return end
      e.wert = Sicher(GetInventoryItemCount, "player", munitionsPlatz) or e.wert
    end

    local function Langsam()
      for _, e in ipairs(eintraege) do
        if e.sichtbar then
          if e.art == "waffe" or e.art == "stein" then LeseWaffe(e)
          elseif e.art == "pet" then LesePet(e)
          elseif e.art == "zaehler" and e.item then e.wert = Gegenstandsanzahl(e.item) or e.wert
          elseif e.art == "munition" then LeseMunition(e)
          end
        end
      end
    end

    -- -----------------------------------------------------------------
    -- Leiste und Buttons
    -- -----------------------------------------------------------------
    local g = einst.groesse

    local anker = CreateFrame("Frame", "LeuchtturmLeiste", UIParent)
    anker:SetSize(g, g)
    anker:SetMovable(true)
    anker:SetClampedToScreen(true)
    -- Position = Mitte der Leiste in UIParent-Einheiten (unabhängig von der
    -- Skalierung, damit Größenänderungen die Leiste nicht wegschieben).
    -- Beides wird je Charakter gespeichert (LeuchtturmCharDB.leiste).
    local function Begrenze(wert) return math.max(0.5, math.min(2.5, wert)) end
    local function SetzeStartposition()
      anker:SetScale(Begrenze(db.skalierung or 1))
      anker:ClearAllPoints()
      local s = anker:GetScale()
      if db.mitte then
        anker:SetPoint("CENTER", UIParent, "BOTTOMLEFT", db.mitte[1] / s, db.mitte[2] / s)
      elseif db.position then                -- gespeichert von v0.3/v0.4
        local pos = db.position
        anker:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
      else
        anker:SetPoint("CENTER", UIParent, "CENTER", 0, -180 / s)
      end
    end
    local function MerkePosition()
      local x, y = anker:GetCenter()
      if not x then return end
      local s = anker:GetScale()
      db.mitte, db.position = { x * s, y * s }, nil
    end
    local function SetzeGroesse(neu)
      if InCombatLockdown() then ns.Ausgabe("Nicht im Kampf.") return end
      MerkePosition()
      db.skalierung = Begrenze(neu)
      SetzeStartposition()
    end
    SetzeStartposition()

    -- Griff zum Verschieben und Skalieren (nur sichtbar nach /ltm verschieben)
    local griff = CreateFrame("Frame", nil, anker)
    griff:SetPoint("TOPLEFT", anker, "TOPLEFT", -6, 22)
    griff:SetPoint("BOTTOMRIGHT", anker, "BOTTOMRIGHT", 6, -6)
    griff:SetFrameStrata("DIALOG")
    griff:EnableMouse(true)
    griff:EnableMouseWheel(true)
    griff:RegisterForDrag("LeftButton")
    local griffFlaeche = griff:CreateTexture(nil, "BACKGROUND")
    griffFlaeche:SetAllPoints()
    griffFlaeche:SetColorTexture(0.31, 0.76, 0.97, 0.35)
    local griffText = griff:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    griffText:SetPoint("TOP", griff, "TOP", 0, -4)
    local function GriffText()
      griffText:SetText(("Ziehen = verschieben · Mausrad = Größe (%d %%) · /ltm verschieben = fertig")
        :format(math.floor((db.skalierung or 1) * 100 + 0.5)))
    end
    griff:SetScript("OnDragStart", function() if not InCombatLockdown() then anker:StartMoving() end end)
    griff:SetScript("OnDragStop", function() anker:StopMovingOrSizing(); MerkePosition(); SetzeStartposition() end)
    griff:SetScript("OnMouseWheel", function(_, richtung)
      SetzeGroesse((db.skalierung or 1) + 0.05 * richtung); GriffText()
    end)
    griff:Hide()
    local function Entsperren(an)
      if an and InCombatLockdown() then ns.Ausgabe("Nicht im Kampf.") return end
      if an then GriffText(); griff:Show() else griff:Hide() end
    end

    for i, e in ipairs(eintraege) do
      local btn = CreateFrame("Button", "LeuchtturmKnopf" .. i, anker, "SecureActionButtonTemplate")
      btn:SetSize(g, g)
      -- Buffs auf dich selbst, Procs (Schattenblitz) aufs Ziel
      btn:SetAttribute("unit", e.art == "proc" and "target" or "player")
      if e.art == "reinigen" then btn:SetAttribute("unit2", "target") end
      btn:RegisterForClicks("AnyUp", "AnyDown")
      btn:RegisterForDrag("RightButton")
      btn:SetScript("OnDragStart", function()
        if IsShiftKeyDown() and not InCombatLockdown() then anker:StartMoving() end
      end)
      btn:SetScript("OnDragStop", function()
        anker:StopMovingOrSizing()
        MerkePosition(); SetzeStartposition()
      end)

      local icon = btn:CreateTexture(nil, "ARTWORK")
      icon:SetAllPoints()
      icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

      local rahmen = btn:CreateTexture(nil, "OVERLAY")
      rahmen:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
      rahmen:SetBlendMode("ADD")
      rahmen:SetPoint("CENTER")
      rahmen:SetSize(g * 1.9, g * 1.9)
      rahmen:Hide()

      local puls = rahmen:CreateAnimationGroup()
      puls:SetLooping("BOUNCE")
      local anim = puls:CreateAnimation("Alpha")
      anim:SetFromAlpha(1.0)
      anim:SetToAlpha(0.25)
      anim:SetDuration(0.45)

      local sweep = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
      sweep:SetAllPoints()
      sweep:SetReverse(true)
      sweep:SetHideCountdownNumbers(true)

      -- Text auf eigener Ebene über dem Sweep
      local textEbene = CreateFrame("Frame", nil, btn)
      textEbene:SetAllPoints()
      textEbene:SetFrameLevel(sweep:GetFrameLevel() + 2)
      local text = textEbene:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
      text:SetPoint("CENTER")

      btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Leuchtturm: " .. e.titel)
        if e.bekannt then GameTooltip:AddLine("Linksklick: " .. e.bekannt, 1, 1, 1) end
        if e.bekanntRechts then GameTooltip:AddLine("Rechtsklick: " .. e.bekanntRechts, 1, 1, 1) end
        if e.wert then GameTooltip:AddLine(("Anzahl: %d (Minimum %d)"):format(e.wert, e.minimum), 1, 1, 1) end
        if e.art == "stein" and e.steinID then
          GameTooltip:AddLine(("%s: %d in den Taschen"):format(e.bekannt or "?", e.steinAnzahl or 0), 1, 1, 1)
          GameTooltip:AddLine((e.hand == "neben" and "Wird auf die Nebenhand angewendet." or
            "Wird auf die Haupthand angewendet."), 0.7, 0.7, 0.7)
        end
        if e.art == "reinigen" then
          GameTooltip:AddLine("Rechtsklick wirkt auf dein Ziel.", 1, 1, 1)
          GameTooltip:AddLine("Grün: du hast einen Debuff, den du entfernen kannst.", 1, 1, 1)
          GameTooltip:AddLine("Gelb mit Zahl: so viele in der Gruppe haben einen.", 1, 1, 1)
        end
        if e.art == "debuff" then
          GameTooltip:AddLine("Rot: fehlt auf deinem Ziel. Gelb: läuft bald aus.", 1, 1, 1)
          GameTooltip:AddLine("Blass ohne feindliches Ziel im Kampf.", 0.7, 0.7, 0.7)
        end
        if e.art == "proc" then
          GameTooltip:AddLine("Leuchtet violett, sobald der Proc da ist.", 1, 1, 1)
          GameTooltip:AddLine(("Procs seit Login: %d"):format(e.anzahl), 1, 1, 1)
        end
        GameTooltip:AddLine("Verschieben/Größe: /ltm verschieben", 0.7, 0.7, 0.7)
        GameTooltip:Show()
      end)
      btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

      e.btn, e.icon, e.rahmen, e.puls, e.sweep, e.text = btn, icon, rahmen, puls, sweep, text
    end

    local function ErsterBekannter(liste)
      for _, n in ipairs(liste) do
        local name, ic = ns.ZauberInfo(n)
        if name then return name, ic end
      end
    end

    -- Stein: Waffe in der Hand bestimmen, besten passenden Stein aus den Taschen
    -- wählen. Liefert ID und Anzahl, sonst nil und den Grund.
    local function WaehleStein(e)
      local platz = HAND_PLATZ[e.hand] or 16
      local waffe = GetInventoryItemID and Sicher(GetInventoryItemID, "player", platz)
      if not waffe then return nil, 0, (e.hand == "neben" and "keine Waffe in der Nebenhand" or "keine Waffe angelegt") end
      local klasse, unterklasse = ItemKlasse(waffe)
      if klasse == nil then return nil, 0, "Waffe noch nicht geladen" end
      if klasse ~= 2 then return nil, 0, "keine Waffe (z. B. Schild)" end
      local art = WAFFENART[unterklasse or -1]
      if not art then return nil, 0, "Waffenart ohne Stein (Fernkampf, Zauberstab …)" end
      local listen = art == "beide" and { e.steine.scharf, e.steine.stumpf } or { e.steine[art] }
      for _, liste in ipairs(listen) do
        for _, id in ipairs(AlsListe(liste)) do
          local n = Gegenstandsanzahl(id)
          if n and n > 0 then return id, n, nil, art end
        end
      end
      return nil, 0, ("kein passender Stein in den Taschen (%s)"):format(WAFFENART_TEXT[art]), art
    end

    -- Was ist sichtbar? Zauber belegen, Buttons anordnen.
    -- (Attribute, Show/Hide und Positionen sind im Kampf gesperrt.)
    local function Anordnen()
      if InCombatLockdown() then return end
      local stufe = UnitLevel and UnitLevel("player") or 60
      local x = 0
      for _, e in ipairs(eintraege) do
        local iconID
        -- Begleiter (und Einträge mit merken = true, z. B. Siegel): der zuletzt
        -- selbst gewirkte kommt zuerst, sonst Config-Reihenfolge
        local letzter = (e.art == "pet" or e.merken) and db.letzter[e.titel]
        if letzter and Enthaelt(e.zauber, letzter) and ns.ZauberInfo(letzter) then
          e.bekannt, iconID = ns.ZauberInfo(letzter)
        else
          e.bekannt, iconID = ErsterBekannter(e.zauber)
        end
        e.bekanntRechts = ErsterBekannter(e.rechts)

        local sichtbar = stufe >= e.abStufe
        if e.voelker and UnitRace then
          local _, volk = Sicher(UnitRace, "player")
          if type(volk) == "string" and not e.voelker[volk] then sichtbar = false end
        end
        if e.art == "stein" then
          local id, n, grund = WaehleStein(e)
          e.steinID, e.steinAnzahl, e.grund = id, n, grund
          e.bekannt = id and ItemName(id) or nil
          sichtbar = sichtbar and id ~= nil
          iconID = id and GegenstandsIcon(id)
        elseif e.art == "zaehler" then
          sichtbar = sichtbar and e.item ~= nil
          iconID = e.item and GegenstandsIcon(e.item)
        elseif e.art == "munition" then
          sichtbar = sichtbar and munitionsPlatz ~= nil
          iconID = (munitionsPlatz and GetInventoryItemTexture("player", munitionsPlatz))
                   or "Interface\\Icons\\INV_Ammo_Arrow_02"
        else
          sichtbar = sichtbar and e.bekannt ~= nil
        end
        e.sichtbar = sichtbar

        if e.art == "stein" then
          -- Stein benutzen, dann die Waffe anklicken (wie das Makro /use … + /use 16)
          e.btn:SetAttribute("type1", e.steinID and "macro" or nil)
          e.btn:SetAttribute("macrotext1", e.steinID and
            ("/use item:%d\n/use %d"):format(e.steinID, HAND_PLATZ[e.hand] or 16) or nil)
          e.btn:SetAttribute("spell1", nil)
        else
          e.btn:SetAttribute("type1", e.bekannt and "spell" or nil)
          e.btn:SetAttribute("spell1", e.bekannt)
        end
        e.btn:SetAttribute("type2", e.bekanntRechts and "spell" or nil)
        e.btn:SetAttribute("spell2", e.bekanntRechts)

        if sichtbar then
          if iconID then e.icon:SetTexture(iconID) end
          e.btn:ClearAllPoints()
          e.btn:SetPoint("LEFT", anker, "LEFT", x, 0)
          e.btn:Show()
          x = x + g + einst.abstand
        else
          e.btn:Hide()
        end
      end
      anker:SetSize(math.max(g, x - einst.abstand), g)
    end

    local function SetzeSweep(e)
      if e.ablauf and e.ablauf ~= DAUERHAFT and e.dauer and e.dauer > 0 then
        e.sweep:SetCooldown(e.ablauf - e.dauer, e.dauer)
      else
        e.sweep:Clear()
      end
    end
    local function AlleSweeps() for _, e in ipairs(eintraege) do SetzeSweep(e) end end

    -- -----------------------------------------------------------------
    -- Anzeige
    -- -----------------------------------------------------------------
    local function Warnen(nachricht, ton)
      local jetzt = GetTime()
      if einst.ton and jetzt - letzterTon > 1 then
        PlaySound(ton or SOUNDKIT.RAID_WARNING, "Master")
        letzterTon = jetzt
      end
      if einst.bildschirmText and RaidNotice_AddMessage and RaidWarningFrame then
        RaidNotice_AddMessage(RaidWarningFrame, nachricht, ChatTypeInfo["RAID_WARNING"])
      end
    end

    local function SetzeZustand(e, neu, text)
      if neu == "aktiv" or neu == "ruhe" then
        e.btn:SetAlpha(neu == "aktiv" and einst.alphaAktiv or einst.alphaRuhe)
        e.icon:SetDesaturated(neu == "aktiv")
        e.rahmen:Hide(); e.puls:Stop()
        e.text:SetTextColor(1, 1, 1)
        e.text:SetText(text or "")
      else
        local r, gr, b = 1, 0.15, 0.1
        if neu == "bald" then r, gr, b = 1, 0.82, 0 end
        if neu == "proc" then r, gr, b = PROC_FARBE[1], PROC_FARBE[2], PROC_FARBE[3] end
        if neu == "fessel" then r, gr, b = FESSEL_FARBE[1], FESSEL_FARBE[2], FESSEL_FARBE[3] end
        if neu == "reinigen" then r, gr, b = REINIGEN_FARBE[1], REINIGEN_FARBE[2], REINIGEN_FARBE[3] end
        if neu == "gruppe" then r, gr, b = 1, 0.82, 0 end
        e.btn:SetAlpha(1)
        e.icon:SetDesaturated(false)
        e.rahmen:SetVertexColor(r, gr, b); e.rahmen:Show()
        if not e.puls:IsPlaying() then e.puls:Play() end
        e.text:SetTextColor(r, gr, b)
        e.text:SetText(text or "")
      end

      -- Ton und Bildschirmtext einmal je Zustand; mit lautNach erst, wenn der
      -- Zustand so lange anhält (Siegel: kurz fehlen gehört zur Rotation)
      local jetzt = GetTime()
      if neu ~= e.zustand then
        e.zustand, e.zustandSeit, e.gewarnt = neu, jetzt, false
      end
      -- (debuff: lautNach nur für "fehlt" – "läuft aus" ist ja schon knapp)
      local warteZeit = (e.art == "debuff" and neu ~= "fehlt") and 0 or e.lautNach
      if not e.gewarnt and jetzt - e.zustandSeit >= warteZeit then
        e.gewarnt = true
        if neu == "bald"  then Warnen(e.meldung.bald:format(e.titel)) end
        if neu == "fehlt" then Warnen(e.meldung.fehlt:format(e.titel)) end
        if neu == "proc" then
          local icon = e.icon:GetTexture()
          local text = e.procText or (e.titel .. "! " .. (e.bekannt or "") .. " ist sofort")
          if icon then text = ("|T%s:0|t %s |T%s:0|t"):format(icon, text, icon) end
          Warnen(text, e.procTon or (SOUNDKIT.ALARM_CLOCK_WARNING_3 or SOUNDKIT.RAID_WARNING))
        end
        if neu == "fessel" then
          local icon = e.icon:GetTexture()
          local text = e.procText or ("%s: %s – klicken!"):format(e.fesselArt or "Gefesselt", e.titel)
          if icon then text = ("|T%s:0|t %s |T%s:0|t"):format(icon, text, icon) end
          -- eigener Ton (Bereitschaftscheck-Glocke), damit er nicht mit Procs verwechselt wird
          Warnen(text, e.procTon or SOUNDKIT.READY_CHECK or 8960)
        end
        if neu == "reinigen" then
          local icon = e.icon:GetTexture()
          local text = ("%s auf dir: %s – klicken!"):format(TYP_DE[e.selbstTyp] or "Debuff", e.titel)
          if icon then text = ("|T%s:0|t %s |T%s:0|t"):format(icon, text, icon) end
          -- eigener Ton (Boss-Emote), damit er sich von Proc und Fessel unterscheidet
          Warnen(text, SOUNDKIT.RAID_BOSS_EMOTE_WARNING or 12197)
        end
      end
    end

    -- Proc erkennen. Drei Wege, jeder reicht:
    --  1. Aura (nur lesbar, solange Forever sie nicht sperrt)
    --  2. Leuchten-Ereignis des Spiels (SPELL_ACTIVATION_OVERLAY_*)
    --  3. Zauberzeit des Zaubers ist 0 (Schattenblitz wird sofort)
    -- Widerspricht Weg 3 länger als 1 s einer lesbaren Aura, wird er abgeschaltet.
    local function PruefeProc(e, jetzt)
      local quelle
      if e.testBis and jetzt < e.testBis then quelle = "Test" else e.testBis = nil end
      if not quelle and e.auraStand then quelle = "Aura" end
      if not quelle and e.overlayBis then
        if jetzt < e.overlayBis then quelle = "Leuchten" else e.overlayBis = nil end
      end
      if e.pruefeZeit then
        local z = Zauberzeit(e.bekannt)
        e.zeitZuletzt = z
        if z == 0 then
          if e.auraStand == false then
            e.widerspruchSeit = e.widerspruchSeit or jetzt
            if jetzt - e.widerspruchSeit > 1 then
              e.pruefeZeit = false
              e.zeitAbgeschaltet = true
            end
          else
            e.widerspruchSeit = nil
            quelle = quelle or "Zauberzeit"
          end
        else
          e.widerspruchSeit = nil
        end
      end

      if quelle and not e.procAktiv then
        e.procAktiv, e.quelle, e.anzahl = true, quelle, e.anzahl + 1
        e.dauer  = e.startDauer
        e.ablauf = e.auraEnde or (jetzt + e.startDauer)
        SetzeSweep(e)
      elseif not quelle and e.procAktiv then
        e.procAktiv, e.ablauf, e.dauer = false, nil, nil
        SetzeSweep(e)
      elseif quelle and e.auraEnde and e.auraEnde ~= e.ablauf then
        e.ablauf = e.auraEnde
        SetzeSweep(e)
      end
    end

    local function ProcPasst(e, id)
      if type(id) ~= "number" or ns.IstGeheim(id) then return false end
      if e.auraIDs[id] then return true end
      local name = ns.ZauberName(id)
      if not name or ns.IstGeheim(name) then return false end
      return e.zaehlt[name] or e.auraNamen[name] or false
    end

    -- -----------------------------------------------------------------
    -- Befreien (Entfesselungskünstler): gefesselt? bereit?
    -- -----------------------------------------------------------------
    local tasten, tasteSeit = {}, nil   -- gedrückte Bewegungstasten (Weg 4)
    local function TasteGedrueckt()
      local vorRueck = (tasten.vor and 1 or 0) + (tasten.rueck and 1 or 0)
      local seite    = (tasten.links and 1 or 0) + (tasten.rechts and 1 or 0)
      -- gegenläufige Tasten heben sich auf: dann steht man auch ungefesselt still
      return vorRueck == 1 or seite == 1
    end
    local tastenAktiv = false
    if hooksecurefunc then
      for name, was in pairs(BEWEGUNG) do
        if type(_G[name]) == "function" then
          local ok = pcall(hooksecurefunc, name, function()
            tasten[was[1]] = was[2]
            if TasteGedrueckt() then tasteSeit = tasteSeit or GetTime() else tasteSeit = nil end
          end)
          tastenAktiv = tastenAktiv or ok
        end
      end
    end

    -- Weg 1: Kontrollverlust des Spiels. Liefert Liste der Arten, false = keine,
    -- nil = API fehlt/gesperrt; zweiter Wert: Anzahl, falls nur die lesbar ist
    local function LeseKontrollverlust()
      local L = C_LossOfControl
      if not L then return nil, nil, "fehlt" end
      local anzahl, hole
      if L.GetActiveLossOfControlDataCount and L.GetActiveLossOfControlData then
        anzahl = Sicher(L.GetActiveLossOfControlDataCount)
        hole = function(i)
          local ok, d = pcall(L.GetActiveLossOfControlData, i)
          if ok and type(d) == "table" then return d.locType end
        end
      elseif L.GetNumEvents and L.GetEventInfo then
        anzahl = Sicher(L.GetNumEvents)
        hole = function(i) return Sicher(L.GetEventInfo, i) end
      else
        return nil, nil, "fehlt"
      end
      if type(anzahl) ~= "number" then return nil, nil, "gesperrt" end
      if anzahl == 0 then return false, 0, "lesbar" end
      local arten = {}
      for i = 1, anzahl do
        local art = hole(i)
        if type(art) ~= "string" or ns.IstGeheim(art) then return nil, anzahl, "Art gesperrt" end
        arten[#arten + 1] = art
      end
      return arten, anzahl, "lesbar"
    end

    -- Weg 3: schädliche Auren nach Namen (nur ohne Sperre)
    local function LeseDebuffs()
      if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then return nil end
      if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return nil end
      local ok, t = pcall(function()
        local namen = {}
        for i = 1, 40 do
          local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HARMFUL")
          if not aura then break end
          if ns.IstGeheim(aura.name) then return nil end
          namen[#namen + 1] = aura.name
        end
        return namen
      end)
      if ok then return t end
    end

    local function Tempo()
      if not GetUnitSpeed then return nil end
      local aktuell, lauf = Sicher(GetUnitSpeed, "player")
      if type(lauf) ~= "number" then return nil end
      return aktuell, lauf
    end

    -- Abklingzeit: aus dem Spiel, sonst ab eigenem Cast geschätzt
    local function LeseAbklingzeit(e, jetzt)
      local start, dauer
      if C_Spell and C_Spell.GetSpellCooldown then
        local ok, cd = pcall(C_Spell.GetSpellCooldown, e.bekannt)
        if ok and type(cd) == "table" and not ns.IstGeheim(cd.startTime) and not ns.IstGeheim(cd.duration) then
          start, dauer = cd.startTime, cd.duration
        end
      elseif GetSpellCooldown then
        start, dauer = Sicher(GetSpellCooldown, e.bekannt)
      end
      if type(start) == "number" and type(dauer) == "number" then
        e.cdQuelle = "Spiel"
        if dauer > GCD then
          e.cdBis = start + dauer
          db.dauer["cd:" .. e.titel] = dauer
        else
          e.cdBis = nil
        end
      else
        e.cdQuelle = "geschätzt"
        if e.gewirkt then
          local cd = db.dauer["cd:" .. e.titel] or e.abklingzeit
          e.cdBis = e.gewirkt + cd
        end
      end
      if e.cdBis and e.cdBis <= jetzt then e.cdBis = nil end
      local neuDauer = e.cdBis and (db.dauer["cd:" .. e.titel] or e.abklingzeit) or nil
      if e.cdBis ~= e.ablauf then
        e.ablauf, e.dauer = e.cdBis, neuDauer
        SetzeSweep(e)
      end
    end

    -- Gefesselt, verlangsamt oder betäubt? Fünf Wege, jeder reicht; welche
    -- Arten zählen, steht in e.gegen (Standard Wurzeln + Verlangsamung):
    --  1. Kontrollverlust des Spiels (Art aus e.gegen, z. B. ROOT/SNARE/STUN)
    --  2. Laufgeschwindigkeit unter normal (nur bei SNARE)
    --  3. Debuff mit bekanntem Namen (Liste in der Config, nur ohne Sperre)
    --  4. Bewegungstaste gedrückt, aber Geschwindigkeit 0 (nur bei ROOT) –
    --     nicht, wenn das Spiel gleichzeitig Betäubung/Furcht o. Ä. meldet
    --  5. keine volle Kontrolle über die Spielfigur und Stillstand (nur bei
    --     STUN, nur wenn Weg 1 die Art nicht lesen kann)
    --  6. keine volle Kontrolle, aber die Figur läuft (nur bei FEAR/CHARM:
    --     verängstigt oder bezaubert; nur wenn Weg 1 die Art nicht lesen kann,
    --     nicht auf dem Flugpfad)
    local function PruefeFessel(e, jetzt)
      local art, quelle, info
      if e.testBis then
        if jetzt < e.testBis then art, quelle = "Gefesselt (Test)", "Test" else e.testBis = nil end
      end

      local arten, anzahl, locStand = LeseKontrollverlust()
      e.wege.kontrolle = locStand
      local andereKontrolle = false
      if arten then
        for _, a in ipairs(arten) do
          if e.gegen[a] then
            if not art then art, quelle, info = KONTROLLE_DE[a] or a, "Kontrollverlust", a end
          else
            andereKontrolle = true
          end
        end
        e.letzteKontrolle = arten[1]
      elseif anzahl and anzahl > 0 then
        e.wege.kontrolle = "aktiv, Art gesperrt"
      end

      local aktuell, lauf = Tempo()
      e.wege.tempo = lauf
      if lauf and not art and e.gegen.SNARE then
        local normal = (BASE_MOVEMENT_SPEED or GRUNDTEMPO)
        if lauf > 0 and lauf < normal * 0.95 then
          art, quelle, info = "Verlangsamung", "Tempo", ("%.1f statt %.1f"):format(lauf, normal)
        end
      end

      local debuffs = LeseDebuffs()
      e.wege.debuffs = debuffs ~= nil
      if debuffs and not art then
        for _, n in ipairs(debuffs) do
          if e.debuffs[n] then
            art, quelle, info = DebuffArt(e.gegen), "Debuff", n
            break
          end
        end
      end

      e.wege.tasten = tastenAktiv and e.gegen.ROOT and true or nil
      if not art and e.gegen.ROOT and tastenAktiv and tasteSeit and jetzt - tasteSeit >= TASTE_WARTEN
          and aktuell == 0 and not andereKontrolle then
        art, quelle, info = "Wurzeln", "Tastendruck", "Taste gedrückt, keine Bewegung"
      end

      if e.gegen.STUN then
        local voll = HasFullControl and Sicher(HasFullControl)
        if ns.IstGeheim(voll) then voll = nil end
        e.wege.steuerung = type(voll) == "boolean" and "lesbar" or (HasFullControl and "gesperrt" or "fehlt")
        if voll == false and aktuell == 0 and locStand ~= "lesbar" and not andereKontrolle then
          e.ohneKontrolleSeit = e.ohneKontrolleSeit or jetzt
          if not art and jetzt - e.ohneKontrolleSeit >= KONTROLLE_WARTEN then
            art, quelle, info = "Betäubung", "Steuerung", "keine Kontrolle, Stillstand"
          end
        else
          e.ohneKontrolleSeit = nil
        end
      end

      if e.gegen.FEAR or e.gegen.CHARM then
        local voll = HasFullControl and Sicher(HasFullControl)
        if ns.IstGeheim(voll) then voll = nil end
        e.wege.steuerung = type(voll) == "boolean" and "lesbar" or (HasFullControl and "gesperrt" or "fehlt")
        local taxi = UnitOnTaxi and Sicher(UnitOnTaxi, "player")
        if voll == false and type(aktuell) == "number" and aktuell > 0 and locStand ~= "lesbar"
            and not andereKontrolle and taxi ~= true then
          e.laeuftOhneKontrolleSeit = e.laeuftOhneKontrolleSeit or jetzt
          if not art and jetzt - e.laeuftOhneKontrolleSeit >= KONTROLLE_WARTEN then
            art, quelle, info = e.gegen.FEAR and "Furcht" or "Bezauberung", "Steuerung", "keine Kontrolle, Figur läuft"
          end
        else
          e.laeuftOhneKontrolleSeit = nil
        end
      end

      if art ~= e.fesselArt then
        if art then
          e.treffer[quelle] = (e.treffer[quelle] or 0) + 1
          e.quelle = quelle
          if db.fesselProtokoll then
            ns.Ausgabe(("%s erkannt über %s%s"):format(art, quelle, info and (" (" .. info .. ")") or ""))
          end
        elseif db.fesselProtokoll then
          ns.Ausgabe("wieder frei")
        end
        e.fesselArt = art
      end
      LeseAbklingzeit(e, jetzt)
    end

    -- -----------------------------------------------------------------
    -- Reinigen (Läutern): entfernbarer Debuff auf dir oder in der Gruppe?
    -- Zwei Wege, jeder reicht:
    --  1. Filter "HARMFUL|RAID": das Spiel liefert nur Debuffs, die du
    --     entfernen kannst. Schon dass es einen Eintrag gibt, reicht – auch
    --     wenn Name und Typ im Kampf gesperrt sind.
    --  2. Debuff-Typ (Magie/Gift/Krankheit) selbst prüfen, solange lesbar.
    -- Liefert true/false (nil = nichts lesbar), Weg und Typ.
    -- -----------------------------------------------------------------
    -- Der Spielfilter "HARMFUL|RAID" soll nur entfernbare Debuffs liefern. In
    -- Forever liefert er auch anderes (Daniel, 08.12.: Läutern schlug ständig
    -- an). Deshalb:
    --  - Ist der Typ lesbar, entscheidet immer der Typ.
    --  - Liefert der Filter lesbar etwas Unpassendes: für die Sitzung abgeschaltet.
    --  - Im Kampf (Felder gesperrt) wird er nur geglaubt, wenn er vorher
    --    bewiesen hat, dass er filtert (lesbar weniger Einträge als alle Debuffs).
    local raidStand, raidZweifel = "ungeprüft", nil   -- "bestätigt" | "abgeschaltet"
    local function Liste(unit, filter)
      local t = {}
      for i = 1, 40 do
        local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, filter)
        if not ok then return nil end
        if d == nil then break end
        if ns.IstGeheim(d) or type(d) ~= "table" or ns.IstGeheim(d.dispelName) or ns.IstGeheim(d.name) then
          t.geheim = true
        end
        t[#t + 1] = d
      end
      return t
    end
    local function ReinigbarAuf(unit, typen)
      if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return nil end
      local alle = Liste(unit, "HARMFUL")
      local raid = raidStand ~= "abgeschaltet" and Liste(unit, "HARMFUL|RAID") or nil

      if alle and not alle.geheim then
        -- lesbar: der Typ entscheidet; nebenbei den Spielfilter prüfen
        if raid and not raid.geheim then
          for _, d in ipairs(raid) do
            if not (d.dispelName and typen[d.dispelName]) then
              raidStand = "abgeschaltet"
              raidZweifel = tostring(d.name or "?") .. " (" .. tostring(d.dispelName or "kein Typ") .. ")"
              break
            end
          end
          if raidStand == "ungeprüft" and #raid < #alle then raidStand = "bestätigt" end
        end
        for _, d in ipairs(alle) do
          if d.dispelName and typen[d.dispelName] then return true, "Typ", d.dispelName end
        end
        return false, nil
      end

      -- gesperrt: nur ein bestätigter Spielfilter zählt
      if raid and raidStand == "bestätigt" then
        if #raid > 0 then return true, "Spiel", nil end
        return false, nil
      end
      return nil, nil
    end

    local function Gruppenmitglieder()
      local units = {}
      local inRaid = IsInRaid and IsInRaid()
      local n = GetNumGroupMembers and GetNumGroupMembers() or 0
      if inRaid then
        for i = 1, n do
          local u = "raid" .. i
          if not (UnitIsUnit and UnitIsUnit(u, "player")) then units[#units + 1] = u end
        end
      else
        for i = 1, 4 do units[#units + 1] = "party" .. i end
      end
      return units
    end

    local function PruefeReinigen(e, jetzt, mitGruppe)
      local typen = Menge(e.typen[e.bekannt] or { "Magic", "Poison", "Disease" })
      local selbst, weg, typ = ReinigbarAuf("player", typen)
      if e.testBis then
        if jetzt < e.testBis then selbst, weg, typ = true, "Test", "Magic" else e.testBis = nil end
      end
      e.reinigWege.selbst = selbst == nil and "gesperrt" or "lesbar"
      if selbst and not e.selbst then
        e.quelle, e.anzahl = weg, e.anzahl + 1
      end
      e.selbst, e.selbstTyp = selbst == true, typ
      if mitGruppe then
        local n, gesperrt = 0, false
        if e.gruppeAn then
          for _, u in ipairs(Gruppenmitglieder()) do
            local da = Sicher(UnitExists, u)
            if da and not Sicher(UnitIsDeadOrGhost, u) then
              local hat = ReinigbarAuf(u, typen)
              if hat then n = n + 1 elseif hat == nil then gesperrt = true end
            end
          end
        end
        e.gruppeN = n
        e.reinigWege.gruppe = not e.gruppeAn and "aus" or (gesperrt and "teils gesperrt" or "lesbar")
      end
    end

    -- -----------------------------------------------------------------
    -- Debuff auf dem Ziel (Demoralisierender Ruf / Gebrüll)
    -- -----------------------------------------------------------------
    -- Liefert die passenden Debuffs auf dem Ziel: Tabelle (ggf. leer) oder
    -- nil, wenn Forever sie sperrt.
    local function ZielDebuff(e)
      if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return nil end
      local treffer = false
      for i = 1, 40 do
        local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, "target", i, "HARMFUL")
        if not ok then return nil end
        if d == nil then break end
        if ns.IstGeheim(d) or type(d) ~= "table" or ns.IstGeheim(d.name) then return nil end
        if e.zaehlt[d.name] then
          local ende = d.expirationTime
          if ns.IstGeheim(ende) or type(ende) ~= "number" then return nil end
          local dauer = (not ns.IstGeheim(d.duration)) and d.duration or 0
          local q = d.sourceUnit
          local mir = (not ns.IstGeheim(q)) and q == "player"
          if mir and dauer > 0 and Enthaelt(e.zauber, d.name) then db.dauer[d.name] = dauer end
          -- längster zählt (eigener oder fremder)
          if not treffer or ende == 0 or (treffer.ende ~= 0 and ende > treffer.ende) then
            treffer = { ende = ende, dauer = dauer }
          end
        end
      end
      return { treffer = treffer }
    end

    local function PruefeDebuff(e, jetzt)
      if testBis and e.testAblauf then
        e.ziel, e.debuffWeg = true, "Test"
        e.ablauf = e.testAblauf > jetzt and e.testAblauf or nil
        e.dauer = e.ablauf and 5 or nil
        return
      end
      e.testAblauf = nil
      local da    = Sicher(UnitExists, "target")
      local feind = da and UnitCanAttack and Sicher(UnitCanAttack, "player", "target")
      local tot   = da and Sicher(UnitIsDead, "target")
      local kampf = da and UnitAffectingCombat and Sicher(UnitAffectingCombat, "target")
      -- gesperrte Werte (nil) zählen im Zweifel als feindlich bzw. im Kampf
      e.ziel = (da and feind ~= false and tot ~= true and kampf ~= false) and true or false
      local alt = e.ablauf
      if not e.ziel then
        e.ablauf, e.dauer = nil, nil
        if alt then SetzeSweep(e) end
        return
      end
      local gelesen = ZielDebuff(e)
      if gelesen then
        e.debuffWeg = "Aura"
        local t = gelesen.treffer
        if not t then
          e.ablauf, e.dauer = nil, nil
        elseif t.ende == 0 then
          e.ablauf, e.dauer = DAUERHAFT, 0
        else
          e.ablauf, e.dauer = t.ende, (t.dauer > 0 and t.dauer or e.startDauer)
        end
      else
        e.debuffWeg = "eigener Timer"
        if e.castAblauf and e.castAblauf > jetzt then
          e.ablauf = e.castAblauf
          e.dauer = e.castDauer or e.startDauer
        else
          e.castAblauf, e.ablauf, e.dauer = nil, nil, nil
        end
      end
      if e.ablauf ~= alt then SetzeSweep(e) end
    end

    -- Liefert Zustand ("aktiv" | "bald" | "fehlt" | "proc" | "fessel" | "reinigen" | "gruppe") und Text
    local function Bewerte(e, jetzt)
      if e.art == "reinigen" then
        if e.selbst then return "reinigen", "!" end
        if e.gruppeN > 0 then return "gruppe", tostring(e.gruppeN) end
        return "aktiv", nil
      elseif e.art == "befreien" then
        local cdText = e.cdBis and Zeitformat(e.cdBis - jetzt) or nil
        if e.fesselArt and not e.cdBis then return "fessel", "!" end
        return "aktiv", cdText
      elseif e.art == "proc" then
        if not e.procAktiv then return "aktiv", nil end
        local rest = e.ablauf and (e.ablauf - jetzt) or 0
        return "proc", rest > 0 and Zeitformat(rest) or "!"
      elseif e.art == "debuff" then
        if not e.ziel then return "aktiv", nil end
        local rest = e.ablauf and (e.ablauf - jetzt) or nil
        if not rest or rest <= 0 then return "fehlt", "!" end
        if rest <= e.warnenAb then return "bald", Zeitformat(rest) end
        return "aktiv", nil
      elseif e.art == "buff" or e.art == "waffe" or e.art == "stein" then
        local rest = e.ablauf and (e.ablauf - jetzt) or nil
        if rest and rest <= 0 then e.ablauf, e.dauer, rest = nil, nil, nil end
        if not rest then return "fehlt", "!" end
        if rest <= e.warnenAb then return "bald", Zeitformat(rest) end
        return "aktiv", nil
      elseif e.art == "pet" then
        if e.petStatus == "weg" then return "fehlt", "!" end
        if e.petStatus == "ungluecklich" then return "bald", ":(" end
        return "aktiv", nil
      else -- zaehler, munition
        if e.wert == nil then return "aktiv", nil end
        if e.wert == 0 then return "fehlt", "0" end
        if e.wert < e.minimum then return "bald", tostring(e.wert) end
        return "aktiv", tostring(e.wert)
      end
    end

    local function KannWirken()
      if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return false end
      if UnitOnTaxi and UnitOnTaxi("player") then return false end
      return true
    end

    local warten, wartenLangsam = 0, 0
    local nachlesenAb = nil   -- nach "verbraucht": echten Stand kurz darauf nachlesen
    local uhr = CreateFrame("Frame")
    uhr:SetScript("OnUpdate", function(_, vergangen)
      warten = warten - vergangen
      wartenLangsam = wartenLangsam - vergangen
      if warten > 0 then return end
      warten = TAKT

      local jetzt = GetTime()
      if jetzt < stummBis then return end      -- Daten nach Ladebildschirm abwarten
      if testBis and jetzt > testBis then testBis = nil; AktualisiereBuffs(); Langsam(); AlleSweeps() end
      local langsamJetzt = wartenLangsam <= 0
      if langsamJetzt then wartenLangsam = TAKT_LANGSAM; Langsam() end
      if nachlesenAb and jetzt >= nachlesenAb then nachlesenAb = nil; AktualisiereBuffs(); AlleSweeps() end

      local wirkbar = KannWirken()
      for _, e in ipairs(eintraege) do
        if e.sichtbar then
          if e.art == "proc" then PruefeProc(e, jetzt) end
          if e.art == "befreien" then PruefeFessel(e, jetzt) end
          if e.art == "reinigen" then PruefeReinigen(e, jetzt, langsamJetzt) end
          if e.art == "debuff" then PruefeDebuff(e, jetzt) end
          local zustand, text = Bewerte(e, jetzt)
          local scharf = wirkbar and (imKampf or e.wann == "immer" or testBis ~= nil or e.art == "proc" or e.art == "befreien" or e.art == "reinigen")
          if zustand ~= "aktiv" and not scharf then
            -- Zähler zeigen ihre Zahl auch in Ruhe; Buffs nicht
            SetzeZustand(e, "ruhe", (e.art == "zaehler" or e.art == "munition") and text or nil)
          else
            SetzeZustand(e, zustand, text)
          end
        end
      end
    end)

    -- -----------------------------------------------------------------
    -- Ereignisse
    -- -----------------------------------------------------------------
    local ev = CreateFrame("Frame")
    ev:RegisterUnitEvent("UNIT_AURA", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    ev:RegisterEvent("PLAYER_REGEN_DISABLED")
    ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("PLAYER_DEAD")
    ev:RegisterEvent("SPELLS_CHANGED")
    ev:RegisterEvent("PLAYER_LEVEL_UP")
    ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")           -- Steine gekauft/verbraucht
    ev:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
    -- Leuchten-Ereignisse gibt es nicht in jedem Client: geschützt anmelden
    for _, name in ipairs({ "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE",
                            "SPELL_ACTIVATION_OVERLAY_SHOW", "SPELL_ACTIVATION_OVERLAY_HIDE" }) do
      pcall(ev.RegisterEvent, ev, name)
    end
    -- Kontrollverlust: nur fürs Protokoll (/ltm fessel), gelesen wird im Takt
    for _, name in ipairs({ "LOSS_OF_CONTROL_ADDED", "PLAYER_CONTROL_LOST" }) do
      pcall(ev.RegisterEvent, ev, name)
    end
    ev:SetScript("OnEvent", function(_, ereignis, a1, _, zauberID)
      if ereignis == "LOSS_OF_CONTROL_ADDED" or ereignis == "PLAYER_CONTROL_LOST" then
        if db.fesselProtokoll then
          local arten, anzahl, stand = LeseKontrollverlust()
          local was = arten and table.concat(arten, ", ") or (anzahl and (anzahl .. " Einträge")) or "?"
          ns.Ausgabe(("Spiel meldet %s (Daten %s: %s)"):format(ereignis, stand or "?", was))
        end
        return
      end
      if ereignis == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or ereignis == "SPELL_ACTIVATION_OVERLAY_SHOW" then
        for _, e in ipairs(eintraege) do
          if e.art == "proc" and ProcPasst(e, a1) then
            e.overlayBis = GetTime() + e.startDauer + 1
            e.overlayGesehen = true
          end
        end
      elseif ereignis == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" or ereignis == "SPELL_ACTIVATION_OVERLAY_HIDE" then
        for _, e in ipairs(eintraege) do
          if e.art == "proc" and (a1 == nil or ProcPasst(e, a1)) then e.overlayBis = nil end
        end
      elseif ereignis == "UNIT_SPELLCAST_SUCCEEDED" then
        if ns.IstGeheim(zauberID) then return end
        local name = ns.ZauberName(zauberID)
        if not name then return end
        for _, e in ipairs(eintraege) do
          -- Proc verbraucht: Leuchten zurücknehmen (Aura/Zauberzeit melden sich selbst)
          if e.art == "proc" and e.zaehlt[name] then e.overlayBis, e.testBis = nil, nil end
          -- Debuff aufs Ziel gewirkt: eigener Timer (zählt, wenn das Spiel sperrt)
          if e.art == "debuff" and e.zaehlt[name] then
            local d = DauerFuer(name, e)
            e.castAblauf, e.castDauer = GetTime() + d, d
          end
          -- Befreit: Abklingzeit startet (Schätzung, falls das Spiel sie sperrt)
          if e.art == "befreien" and e.zaehlt[name] then e.gewirkt, e.testBis = GetTime(), nil end
          -- Begleiter beschworen: diesen künftig auf Linksklick (Anordnen spätestens nach dem Kampf)
          if e.art == "pet" and e.zaehlt[name] and db.letzter[e.titel] ~= name then
            db.letzter[e.titel] = name
            Anordnen()
          end
          -- Siegel o. Ä. gewirkt: dieses künftig auf Linksklick
          if e.merken and e.art ~= "pet" and Enthaelt(e.zauber, name) and db.letzter[e.titel] ~= name then
            db.letzter[e.titel] = name
            Anordnen()
          end
          -- verbrauchtDurch: Buff fehlt ab sofort (lesbar? dann gleich nachprüfen)
          if e.art == "buff" and e.verbraucht[name] and not e.zaehlt[name] then
            e.ablauf, e.dauer = nil, nil
            SetzeSweep(e)
            nachlesenAb = GetTime() + 0.5
          end
        end
        for _, e in ipairs(eintraege) do
          if (e.art == "buff" or e.art == "waffe") and e.zaehlt[name] then
            local d = DauerFuer(name, e)
            if d == 0 then
              e.ablauf, e.dauer = DAUERHAFT, 0
            else
              e.ablauf, e.dauer = GetTime() + d, d
            end
            SetzeSweep(e)
          end
        end
      elseif ereignis == "UNIT_AURA" then
        AktualisiereBuffs(); AlleSweeps()
      elseif ereignis == "PLAYER_REGEN_DISABLED" then
        imKampf = true
        if griff:IsShown() then anker:StopMovingOrSizing(); MerkePosition(); Entsperren(false) end
      elseif ereignis == "PLAYER_REGEN_ENABLED" then
        imKampf = false
        for _, e in ipairs(eintraege) do
          if e.art == "debuff" then e.castAblauf = nil end   -- neuer Kampf, neue Gegner
        end
        Anordnen(); AktualisiereBuffs(); Langsam(); AlleSweeps()
      elseif ereignis == "PLAYER_DEAD" then
        for _, e in ipairs(eintraege) do
          if e.art == "buff" then e.ablauf, e.dauer = nil, nil end
          if e.art == "debuff" then e.castAblauf = nil end
        end
        AlleSweeps()
      elseif ereignis == "SPELLS_CHANGED" or ereignis == "PLAYER_LEVEL_UP"
          or ereignis == "PLAYER_EQUIPMENT_CHANGED" then
        Anordnen(); Langsam()
      elseif ereignis == "BAG_UPDATE_DELAYED" or ereignis == "UNIT_INVENTORY_CHANGED" then
        -- nur relevant, wenn es Stein-Einträge gibt (Anordnen ist im Kampf gesperrt)
        for _, e in ipairs(eintraege) do
          if e.art == "stein" then Anordnen(); Langsam(); AlleSweeps() break end
        end
      elseif ereignis == "PLAYER_ENTERING_WORLD" then
        imKampf = InCombatLockdown()
        stummBis = GetTime() + STUMM_NACH_LADEN
        Anordnen(); AktualisiereBuffs(); Langsam(); AlleSweeps()
      end
    end)

    -- -----------------------------------------------------------------
    -- Befehle
    -- -----------------------------------------------------------------
    ns:RegistriereBefehl("leiste", "alle Einträge der Leiste und ihren Status anzeigen", function()
      local jetzt = GetTime()
      for _, e in ipairs(eintraege) do
        local status
        if not e.sichtbar and e.art == "stein" then
          status = "|cff999999ausgeblendet:|r " .. (e.grund or "?")
        elseif not e.sichtbar then
          if e.art == "zaehler" or e.art == "munition" or (UnitLevel and UnitLevel("player") < e.abStufe) then
            status = "|cff999999ausgeblendet|r"
          else
            status = "|cff999999nicht im Zauberbuch:|r " .. table.concat(e.zauber, ", ")
          end
        elseif e.art == "zaehler" or e.art == "munition" then
          status = ("%s Stück (Minimum %d)"):format(tostring(e.wert or "?"), e.minimum)
        elseif e.art == "proc" then
          status = e.procAktiv and ("|cffbf59ffPROC aktiv|r (erkannt über %s)"):format(e.quelle or "?")
                   or ("bereit, %d Procs seit Login%s"):format(e.anzahl,
                        e.quelle and (", zuletzt erkannt über " .. e.quelle) or "")
          local wege = {}
          wege[#wege + 1] = "Aura " .. (e.auraStand == nil and "gesperrt" or "lesbar")
          wege[#wege + 1] = "Leuchten-Ereignis " .. (e.overlayGesehen and "gesehen" or "noch nicht gesehen")
          if e.zeitAbgeschaltet then
            wege[#wege + 1] = "Zauberzeit abgeschaltet (unzuverlässig)"
          elseif e.pruefeZeit then
            wege[#wege + 1] = "Zauberzeit " .. (e.zeitZuletzt and ("%.1f s"):format(e.zeitZuletzt / 1000) or "unbekannt")
          end
          status = status .. " – " .. table.concat(wege, ", ")
        elseif e.art == "reinigen" then
          status = e.selbst and ("|cff4dff4dDebuff auf dir|r (%s, erkannt über %s)"):format(TYP_DE[e.selbstTyp] or "Typ gesperrt", e.quelle or "?")
                   or "nichts auf dir"
          status = status .. (", Gruppe: %d betroffen"):format(e.gruppeN)
            .. (" – Wege: du %s, Gruppe %s, %d Erkennungen seit Login"):format(
                 e.reinigWege.selbst or "?", e.reinigWege.gruppe or "?", e.anzahl)
            .. (" – Spielfilter %s"):format(raidStand == "abgeschaltet" and ("abgeschaltet (lieferte " .. (raidZweifel or "?") .. ")") or raidStand)
        elseif e.art == "befreien" then
          status = e.fesselArt and ("|cff33e6ff%s|r (erkannt über %s)"):format(e.fesselArt, e.quelle or "?") or "frei"
          if e.cdBis then
            status = status .. (", Abklingzeit noch %s (%s)"):format(Zeitformat(e.cdBis - jetzt), e.cdQuelle or "?")
          else
            status = status .. (", bereit (Abklingzeit %s)"):format(e.cdQuelle or "?")
          end
          local w = e.wege
          local wege = { "Kontrollverlust " .. (w.kontrolle or "?") }
          if e.gegen.SNARE then wege[#wege + 1] = "Tempo " .. (w.tempo and ("%.1f"):format(w.tempo) or "gesperrt") end
          wege[#wege + 1] = "Debuffs " .. (w.debuffs and "lesbar" or "gesperrt")
          if e.gegen.ROOT then wege[#wege + 1] = "Tastendruck " .. (w.tasten and "aktiv" or "nicht verfügbar") end
          if e.gegen.STUN or e.gegen.FEAR or e.gegen.CHARM then wege[#wege + 1] = "Steuerung " .. (w.steuerung or "?") end
          local treffer = {}
          for q, n in pairs(e.treffer) do treffer[#treffer + 1] = q .. " " .. n end
          table.sort(treffer)
          status = status .. " – " .. table.concat(wege, ", ")
            .. " – Erkennungen seit Login: " .. (#treffer > 0 and table.concat(treffer, ", ") or "keine")
        elseif e.art == "debuff" then
          if not e.ziel then
            status = "kein feindliches Ziel im Kampf"
          elseif e.ablauf == DAUERHAFT then
            status = "auf dem Ziel (dauerhaft)"
          elseif e.ablauf then
            status = ("auf dem Ziel, noch %s"):format(Zeitformat(e.ablauf - jetzt))
          else
            status = "|cffff5555fehlt auf dem Ziel|r"
          end
          status = status .. (" – erkannt über %s, Dauer %d s"):format(e.debuffWeg or "?",
            math.floor(DauerFuer(e.bekannt or "", e) + 0.5))
        elseif e.art == "pet" then
          status = ({ da = "da", weg = "|cffff5555fehlt|r", ungluecklich = "|cffffcc00unglücklich|r" })[e.petStatus or ""] or "?"
        elseif e.art == "stein" then
          status = (e.ablauf and ("aktiv, noch %s"):format(Zeitformat(e.ablauf - jetzt)) or "|cffff5555fehlt|r")
            .. (" – Klick: %s (%d in den Taschen)"):format(e.bekannt or "?", e.steinAnzahl or 0)
        elseif e.ablauf == DAUERHAFT then
          status = "aktiv (dauerhaft)"
        elseif e.ablauf then
          status = ("aktiv, noch %s"):format(Zeitformat(e.ablauf - jetzt))
        else
          status = "|cffff5555fehlt|r"
        end
        ns.Ausgabe(("%s: %s"):format(e.titel, status))
      end
    end)
    ns:RegistriereBefehl("test", "Warnungen testen (Buffs laufen in 5 s aus, Procs leuchten 10 s)", function()
      testBis = GetTime() + 40
      stummBis = 0
      for _, e in ipairs(eintraege) do
        if e.art == "proc" then e.testBis = GetTime() + e.startDauer end
        if e.art == "befreien" then e.testBis = GetTime() + 8; e.gewirkt, e.cdBis = nil, nil end
        if e.art == "reinigen" then e.testBis = GetTime() + 8 end
        if e.art == "debuff" then e.testAblauf = GetTime() + 5 end
        if e.art == "buff" or e.art == "waffe" or e.art == "stein" then
          e.ablauf, e.dauer = GetTime() + 5, 5
          SetzeSweep(e)
        end
      end
    end)
    ns:RegistriereBefehl("reinigen", "Läutern-Diagnose: deine Debuffs mit Typ und was der Spielfilter liefert", function()
      if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then ns.Ausgabe("Auren-API fehlt.") return end
      local function Zeile(d)
        if d == nil then return nil end
        if ns.IstGeheim(d) or type(d) ~= "table" then return "gesperrt" end
        local n, t = d.name, d.dispelName
        return ("%s (%s)"):format(ns.IstGeheim(n) and "Name gesperrt" or tostring(n),
          ns.IstGeheim(t) and "Typ gesperrt" or tostring(t or "kein Typ"))
      end
      for _, filter in ipairs({ "HARMFUL", "HARMFUL|RAID" }) do
        local teile = {}
        for i = 1, 40 do
          local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, filter)
          if not ok then teile[#teile + 1] = "Fehler"; break end
          local z = Zeile(d)
          if not z then break end
          teile[#teile + 1] = z
        end
        ns.Ausgabe(("%s: %s"):format(filter, #teile > 0 and table.concat(teile, ", ") or "nichts"))
      end
      ns.Ausgabe("Spielfilter " .. (raidStand == "abgeschaltet" and ("abgeschaltet, lieferte " .. (raidZweifel or "?")) or raidStand))
    end)
    ns:RegistriereBefehl("fessel", "Protokoll an/aus: jede Erkennung von Wurzeln/Verlangsamung/Betäubung/Furcht im Chat", function()
      db.fesselProtokoll = not db.fesselProtokoll or nil
      ns.Ausgabe(db.fesselProtokoll and "Fessel-Protokoll an: jede Erkennung erscheint hier im Chat. Aus mit /ltm fessel."
                 or "Fessel-Protokoll aus.")
    end)
    ns:RegistriereBefehl("reset", "Position und Größe der Leiste zurücksetzen", function()
      if InCombatLockdown() then ns.Ausgabe("Nicht im Kampf.") return end
      db.position, db.mitte, db.skalierung = nil, nil, nil
      SetzeStartposition()
      if griff:IsShown() then GriffText() end
    end)
    ns:RegistriereBefehl("verschieben", "Leiste verschieben und skalieren (nochmal eingeben = fertig)", function()
      Entsperren(not griff:IsShown())
      if griff:IsShown() then
        ns.Ausgabe("Leiste entsperrt: mit der Maus ziehen, Mausrad ändert die Größe. Fertig mit /ltm verschieben.")
      else
        ns.Ausgabe("Leiste gesperrt, Position und Größe gespeichert.")
      end
    end)
    ns:RegistriereBefehl("groesse", "Größe der Leiste in Prozent setzen, z. B. /ltm groesse 80 (50–250)", function(rest)
      local prozent = tonumber((rest or ""):match("%d+"))
      if not prozent then
        ns.Ausgabe(("Größe: %d %%. Ändern mit /ltm groesse 80"):format(math.floor((db.skalierung or 1) * 100 + 0.5)))
        return
      end
      SetzeGroesse(prozent / 100)
      if griff:IsShown() then GriffText() end
      ns.Ausgabe(("Größe der Leiste: %d %%"):format(math.floor((db.skalierung or 1) * 100 + 0.5)))
    end)

    Anordnen(); AktualisiereBuffs(); Langsam(); AlleSweeps()
  end,
})

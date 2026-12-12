--[[ Leuchtturm – Wissen (gemeinsame Grundlagen der Hinweis-Module)

  - Berufe: Schlüssel, deutsche Namen, Skill-Linien, Rezept-Unterklassen
  - Alle Charaktere aller Spieler (eigene LeuchtturmDB + Index der anderen)
  - Gegenstände auswerten (Slot, Rüstungstyp, Rüstungswert, Mindeststufe,
    Klassen-Beschränkung, Rezept-Anforderung)
  - Prüfung "Könnte dieser Charakter das brauchen?" (Schritt 3 und 4)

  Kein eigenes Modul, sondern Hilfsfunktionen unter ns.W.
]]

local ADDON, ns = ...
local W = {}
ns.W = W

-- ---------------------------------------------------------------------
-- Berufe
-- ---------------------------------------------------------------------
-- skill = Skill-Linie (Mainline-API), rezeptKlasse = Unterklasse der
-- Rezept-Gegenstände (Item-Klasse 9), ignoriert = in allen Hinweisen
-- komplett übergangen (Angeln: hat keine Rezepte), nebenberuf = Material
-- zählt nur, solange ein Rezept damit noch orange/gelb ist (Kochen, Erste Hilfe).
W.BERUFE = {
  ALCHEMIE          = { name = "Alchemie",          skill = 171, rezeptKlasse = 6,  namen = { "Alchemy" } },
  SCHMIEDEKUNST     = { name = "Schmiedekunst",     skill = 164, rezeptKlasse = 4,  namen = { "Blacksmithing" } },
  VERZAUBERKUNST    = { name = "Verzauberkunst",    skill = 333, rezeptKlasse = 8,  namen = { "Enchanting" } },
  INGENIEURSKUNST   = { name = "Ingenieurskunst",   skill = 202, rezeptKlasse = 3,  namen = { "Engineering" } },
  LEDERVERARBEITUNG = { name = "Lederverarbeitung", skill = 165, rezeptKlasse = 1,  namen = { "Leatherworking" } },
  SCHNEIDEREI       = { name = "Schneiderei",       skill = 197, rezeptKlasse = 2,  namen = { "Tailoring" } },
  JUWELIERSKUNST    = { name = "Juwelierskunst",    skill = 755, rezeptKlasse = 10, namen = { "Jewelcrafting" } },
  INSCHRIFTENKUNDE  = { name = "Inschriftenkunde",  skill = 773, rezeptKlasse = 11, namen = { "Inscription" } },
  BERGBAU           = { name = "Bergbau",           skill = 186, namen = { "Mining", "Verhüttung", "Smelting" } },
  KRAEUTERKUNDE     = { name = "Kräuterkunde",      skill = 182, namen = { "Herbalism" } },
  KUERSCHNEREI      = { name = "Kürschnerei",       skill = 393, namen = { "Skinning" } },
  KOCHKUNST         = { name = "Kochkunst",         skill = 185, rezeptKlasse = 5,  nebenberuf = true, namen = { "Kochen", "Cooking" } },
  ERSTEHILFE        = { name = "Erste Hilfe",       skill = 129, rezeptKlasse = 7,  nebenberuf = true, namen = { "First Aid" } },
  ANGELN            = { name = "Angeln",            skill = 356, rezeptKlasse = 9,  ignoriert = true, namen = { "Fishing" } },
}

local berufNachName, berufNachSkill, berufNachRezeptKlasse = {}, {}, {}
for key, b in pairs(W.BERUFE) do
  berufNachName[b.name:lower()] = key
  for _, n in ipairs(b.namen or {}) do berufNachName[n:lower()] = key end
  berufNachSkill[b.skill] = key
  if b.rezeptKlasse then berufNachRezeptKlasse[b.rezeptKlasse] = key end
end

-- Liefert den Berufsschlüssel zu Name (deutsch/englisch) oder Skill-Linie
-- Unscharf: auch "Classic-Schmiedekunst", "Schmiedekunst (Classic)" o. Ä.
function W.BerufSchluessel(nameOderSkill)
  if type(nameOderSkill) == "number" then return berufNachSkill[nameOderSkill] end
  if type(nameOderSkill) ~= "string" or nameOderSkill == "" then return nil end
  local klein = nameOderSkill:lower()
  if berufNachName[klein] then return berufNachName[klein] end
  local besterKey, besteLaenge = nil, 0
  for n, key in pairs(berufNachName) do
    if #n > besteLaenge and klein:find(n, 1, true) then besterKey, besteLaenge = key, #n end
  end
  return besterKey
end

function W.IstNebenberuf(key)
  return key ~= nil and W.BERUFE[key] ~= nil and W.BERUFE[key].nebenberuf == true
end

function W.BerufIgnoriert(key)
  return key == nil or (W.BERUFE[key] and W.BERUFE[key].ignoriert) == true
end

W.FARBEN = {              -- Schwierigkeitsfarbe → Anzeige
  orange = "|cffff8040orange|r", gelb = "|cffffff00gelb|r",
  ["grün"] = "|cff40c040grün|r", grau = "|cff808080grau|r",
}

-- ---------------------------------------------------------------------
-- Charaktere aller Spieler
-- ---------------------------------------------------------------------
-- Eigene Daten: LeuchtturmDB.spieler (live). Andere: LeuchtturmFremd, den
-- Abgleich.lua aus LeuchtturmIndex aufbaut. Gibt es einen Charakter in
-- beiden Quellen, gewinnt der neuere Stand.
-- Config-Eintrag eines Charakters (Name oder Name-Realm)
function W.ConfigEintrag(name, key)
  local liste = (Leuchtturm_Config and Leuchtturm_Config.charaktere) or {}
  return (key and liste[key]) or (name and liste[name]) or nil
end

-- Ausgeschlossen: in der Config (ausschliessen = true) oder per /ltm vergessen
function W.Ausgeschlossen(name, key)
  local e = W.ConfigEintrag(name, key)
  if e and e.ausschliessen then return true end
  local v = LeuchtturmDB and LeuchtturmDB.vergessen
  return v ~= nil and ((name and v[name]) or (key and v[key])) and true or false
end

-- Nur Lager (z. B. Bankcharakter): zählt nur als Vorrat, nie als Bedarf
function W.NurLager(c, key)
  local e = W.ConfigEintrag(c.name, key)
  if e and e.nurLager ~= nil then return e.nurLager == true end
  return c.nurLager == true
end

-- Fraktion des eingeloggten Charakters ("Horde"/"Alliance") oder nil
function W.AktuelleFraktion()
  if not ns.fraktion and UnitFactionGroup then
    local f = W.Sicher(UnitFactionGroup, "player")
    if f == "Horde" or f == "Alliance" then ns.fraktion = f end
  end
  return ns.fraktion
end

-- Gehört der Charakter zur selben Fraktion wie der eingeloggte? Unbekannte
-- Fraktion (alte Daten, die der Charakter beim nächsten Login nachträgt)
-- zählt mit – sonst verschwände er bis dahin ganz.
function W.GleicheFraktion(eintrag)
  local ich, er = W.AktuelleFraktion(), eintrag.c.fraktion
  return ich == nil or er == nil or ich == er
end

local FRAKTION_DE = { Horde = "Horde", Alliance = "Allianz" }
function W.FraktionName(f) return FRAKTION_DE[f] or tostring(f or "unbekannt") end

-- Alle Charaktere aller Spieler. mitLager = true nimmt auch Lager-Charaktere
-- mit (nur für den Vorrat); ausgeschlossene fehlen immer. Charaktere der
-- anderen Fraktion fehlen (Tauschen, Post und Handel gehen fraktions-
-- übergreifend nicht), außer mit alleFraktionen = true (Rezeptwissen, /ltm daten).
function W.AlleCharaktere(mitLager, alleFraktionen)
  local nachKey, liste = {}, {}
  local function Nimm(spielerTabelle, quelle)
    for spieler, sp in pairs(spielerTabelle or {}) do
      for key, c in pairs(sp.charaktere or {}) do
        local id = spieler .. "\001" .. key
        local alt = nachKey[id]
        if not alt or (c.aktualisiert or 0) > (alt.c.aktualisiert or 0) then
          nachKey[id] = { spieler = spieler, key = key, c = c, quelle = quelle }
        end
      end
    end
  end
  Nimm(LeuchtturmDB and LeuchtturmDB.spieler, "eigen")
  for _, daten in pairs(ns.fremd or {}) do Nimm(daten.spieler, "fremd") end
  for _, e in pairs(nachKey) do
    if not W.Ausgeschlossen(e.c.name, e.key) and (mitLager or not W.NurLager(e.c, e.key))
       and (alleFraktionen or W.GleicheFraktion(e)) then
      liste[#liste + 1] = e
    end
  end
  table.sort(liste, function(a, b)
    if a.spieler ~= b.spieler then return a.spieler < b.spieler end
    return a.key < b.key
  end)
  return liste
end

-- Vorrat eines Gegenstands bei allen anderen Charakteren:
-- Liste { eintrag, taschen, bank } (nur wo > 0), aktueller Charakter ausgenommen
function W.Vorrat(itemID)
  local liste = {}
  if not itemID then return liste end
  for _, e in ipairs(W.AlleCharaktere(true)) do
    if not W.IstAktuell(e) then
      local t = e.c.taschen and e.c.taschen[itemID] or 0
      local b = e.c.bank and e.c.bank[itemID] or 0
      if t + b > 0 then liste[#liste + 1] = { eintrag = e, taschen = t, bank = b } end
    end
  end
  return liste
end

-- Vorrat als Zeilen: Kopfzeile mit Summe, darunter je Charakter eine Zeile
-- (größter Vorrat zuerst, höchstens maxChars, der Rest zusammengefasst).
-- Lager-Charaktere (nurLager) zählen mit.
function W.VorratZeilen(itemID, maxChars)
  local liste = W.Vorrat(itemID)
  if #liste == 0 then return nil end
  maxChars = maxChars or 3
  local summe = 0
  for _, v in ipairs(liste) do v.summe = v.taschen + v.bank; summe = summe + v.summe end
  table.sort(liste, function(a, b)
    if a.summe ~= b.summe then return a.summe > b.summe end
    return (a.eintrag.c.name or a.eintrag.key) < (b.eintrag.c.name or b.eintrag.key)
  end)
  local zeilen = { ("Vorrat bei anderen: %d Stück"):format(summe) }
  local rest, restSumme = 0, 0
  for i, v in ipairs(liste) do
    if i > maxChars then
      rest, restSumme = rest + 1, restSumme + v.summe
    else
      local wo
      if v.taschen > 0 and v.bank > 0 then
        wo = ("%d (%d im Inventar, %d in der Bank)"):format(v.summe, v.taschen, v.bank)
      elseif v.bank > 0 then
        wo = v.bank .. " in der Bank"
      else
        wo = v.taschen .. " im Inventar"
      end
      zeilen[#zeilen + 1] = ("   %s: %s"):format(v.eintrag.c.name or v.eintrag.key, wo)
    end
  end
  if rest > 0 then
    zeilen[#zeilen + 1] = ("   … und %d weitere (zusammen %d Stück)"):format(rest, restSumme)
  end
  return zeilen
end

function W.VorratText(itemID)
  local z = W.VorratZeilen(itemID)
  return z and table.concat(z, "\n") or nil
end

-- Ist das der gerade eingeloggte Charakter?
function W.IstAktuell(eintrag)
  return ns.charKey ~= nil and eintrag.key == ns.charKey and eintrag.quelle == "eigen"
end

local KLASSEN_DE = {
  WARRIOR = { "Krieger", "Kriegerin" },  PALADIN = { "Paladin", "Paladin" },
  HUNTER  = { "Jäger", "Jägerin" },      ROGUE   = { "Schurke", "Schurkin" },
  PRIEST  = { "Priester", "Priesterin" },SHAMAN  = { "Schamane", "Schamanin" },
  MAGE    = { "Magier", "Magierin" },    WARLOCK = { "Hexenmeister", "Hexenmeisterin" },
  DRUID   = { "Druide", "Druidin" },
}

function W.KlassenName(token, geschlecht)
  local weiblich = geschlecht == 3
  local quelle = weiblich and LOCALIZED_CLASS_NAMES_FEMALE or LOCALIZED_CLASS_NAMES_MALE
  if quelle and quelle[token] then return quelle[token] end
  local de = KLASSEN_DE[token]
  if de then return weiblich and de[2] or de[1] end
  return tostring(token)
end

local function Genitiv(name)
  if name:match("[sßxz]$") then return name .. "'" end
  return name .. "s"
end

-- "Julias Priesterin (Lyra)"
function W.Bezeichnung(eintrag)
  local c = eintrag.c
  return ("%s %s (%s)"):format(Genitiv(eintrag.spieler), W.KlassenName(c.klasse, c.geschlecht), c.name or eintrag.key)
end

function W.Alter(zeitpunkt)
  if not zeitpunkt or zeitpunkt == 0 then return "unbekannt" end
  local d = time() - zeitpunkt
  if d < 120 then return "gerade eben" end
  if d < 3600 then return ("vor %d Min."):format(d / 60) end
  if d < 86400 then return ("vor %d Std."):format(d / 3600) end
  return ("vor %d Tag(en)"):format(d / 86400)
end

-- ---------------------------------------------------------------------
-- Gegenstände
-- ---------------------------------------------------------------------
-- Ruft f geschützt auf; nil bei Fehler oder wenn ein Secret Value dabei ist
local function Pruefe(ok, ...)
  if not ok then return nil end
  for i = 1, select("#", ...) do
    if ns.IstGeheim((select(i, ...))) then return nil end
  end
  return ...
end
local function Sicher(f, ...)
  if not f then return nil end
  return Pruefe(pcall(f, ...))
end
W.Sicher = Sicher

function W.ItemID(linkOderID)
  if type(linkOderID) == "number" then return linkOderID end
  if type(linkOderID) == "string" then return tonumber(linkOderID:match("item:(%-?%d+)")) end
end

local function ItemGrunddaten(x)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  return Sicher(f, x)
end

-- Tooltip-Zeilen eines Gegenstands (linke Spalte), für Rüstung,
-- Klassen-Beschränkung und Berufsanforderung
local scanTip
function W.TooltipZeilen(link)
  local zeilen = {}
  if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
    local daten = Sicher(C_TooltipInfo.GetHyperlink, link)
    if daten and daten.lines then
      for _, z in ipairs(daten.lines) do
        if type(z.leftText) == "string" then zeilen[#zeilen + 1] = z.leftText end
      end
      return zeilen
    end
  end
  if not CreateFrame then return zeilen end
  if not scanTip then
    scanTip = CreateFrame("GameTooltip", "LeuchtturmScanTooltip", nil, "GameTooltipTemplate")
  end
  scanTip:SetOwner(WorldFrame, "ANCHOR_NONE")
  scanTip:ClearLines()
  pcall(scanTip.SetHyperlink, scanTip, link)
  for i = 1, scanTip:NumLines() do
    local fs = _G["LeuchtturmScanTooltipTextLeft" .. i]
    local t = fs and fs:GetText()
    if type(t) == "string" then zeilen[#zeilen + 1] = t end
  end
  scanTip:Hide()
  return zeilen
end

local klassenNachName
local function KlassenNachName()
  if klassenNachName then return klassenNachName end
  klassenNachName = {}
  for token, de in pairs(KLASSEN_DE) do
    klassenNachName[de[1]] = token; klassenNachName[de[2]] = token
  end
  for _, t in ipairs({ LOCALIZED_CLASS_NAMES_MALE or {}, LOCALIZED_CLASS_NAMES_FEMALE or {} }) do
    for token, n in pairs(t) do klassenNachName[n] = token end
  end
  return klassenNachName
end

local SLOTS = {
  INVTYPE_HEAD = { 1 },  INVTYPE_NECK = { 2 },  INVTYPE_SHOULDER = { 3 },
  INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },  INVTYPE_WAIST = { 6 },
  INVTYPE_LEGS = { 7 },  INVTYPE_FEET = { 8 },  INVTYPE_WRIST = { 9 },
  INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
  INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16, 17 }, INVTYPE_2HWEAPON = { 16 },
  INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 },
  INVTYPE_HOLDABLE = { 17 }, INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 },
  INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
W.SLOTS = SLOTS

-- Slots mit sinnvollem Rüstungswert; alle anderen vergleichen die Mindeststufe
local RUESTUNGS_SLOT = {
  INVTYPE_HEAD = true, INVTYPE_SHOULDER = true, INVTYPE_CHEST = true, INVTYPE_ROBE = true,
  INVTYPE_WAIST = true, INVTYPE_LEGS = true, INVTYPE_FEET = true, INVTYPE_WRIST = true,
  INVTYPE_HAND = true, INVTYPE_SHIELD = true,
}

-- Rüstungstypen (Item-Klasse 4): 0 Sonstiges, 1 Stoff, 2 Leder, 3 Kette, 4 Platte, 6 Schild
-- Wert = ab welcher Stufe die Klasse den Typ tragen kann
local RUESTUNG = {
  WARRIOR = { [0] = 1, 1, 1, 1, 40, [6] = 1 },
  PALADIN = { [0] = 1, 1, 1, 1, 40, [6] = 1 },
  HUNTER  = { [0] = 1, 1, 1, 40 },
  SHAMAN  = { [0] = 1, 1, 1, 40, [6] = 1 },
  ROGUE   = { [0] = 1, 1, 1 },
  DRUID   = { [0] = 1, 1, 1 },
  PRIEST  = { [0] = 1, 1 },
  MAGE    = { [0] = 1, 1 },
  WARLOCK = { [0] = 1, 1 },
}
-- Waffen (Item-Klasse 2), erlernbare Waffenfertigkeiten je Klasse
local function Menge(...) local t = {} for _, v in ipairs({ ... }) do t[v] = true end return t end
local WAFFEN = {
  WARRIOR = Menge(0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18),
  PALADIN = Menge(0, 1, 4, 5, 6, 7, 8),
  HUNTER  = Menge(0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18),
  ROGUE   = Menge(2, 3, 4, 7, 13, 15, 16, 18),
  PRIEST  = Menge(4, 10, 15, 19),
  SHAMAN  = Menge(0, 1, 4, 5, 10, 13, 15),
  MAGE    = Menge(7, 10, 15, 19),
  WARLOCK = Menge(7, 10, 15, 19),
  DRUID   = Menge(4, 5, 10, 13, 15),
}

-- Wertet einen Gegenstand aus. Liefert nil, solange der Client ihn noch
-- nicht kennt (dann wird er angefordert; beim nächsten Mal klappt es).
-- Ergebnis: { id, name, link, klasse, unterklasse, slot, stufeMin, ruestung,
--             klassen (Menge oder nil), rezept = { beruf, skill, name } }
local cache = {}
function W.ItemInfo(linkOderID)
  if linkOderID == nil then return nil end
  local id = W.ItemID(linkOderID)
  local schluessel = linkOderID
  if cache[schluessel] then return cache[schluessel] end

  local name, link, _, _, stufeMin, _, _, _, slot, _, _, klasse, unterklasse = ItemGrunddaten(linkOderID)
  if not name then
    if id and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    return nil
  end

  local info = {
    id = id or W.ItemID(link), name = name, link = link, klasse = klasse, unterklasse = unterklasse,
    slot = (slot ~= "" and slot) or nil, stufeMin = stufeMin or 0, ruestung = 0,
  }

  local zeilen = W.TooltipZeilen(link)
  local stats = Sicher((C_Item and C_Item.GetItemStats) or GetItemStats, link)
  if stats and stats.RESISTANCE0_NAME then info.ruestung = stats.RESISTANCE0_NAME end
  for _, z in ipairs(zeilen) do
    local r = z:match("^(%d+) Rüstung") or z:match("^(%d+) Armor")
    if r and info.ruestung == 0 then info.ruestung = tonumber(r) end
    local kl = z:match("^Klassen: (.+)$") or z:match("^Classes: (.+)$")
    if kl then
      info.klassen = {}
      for n in kl:gmatch("[^,]+") do
        local token = KlassenNachName()[n:gsub("^%s+", ""):gsub("%s+$", "")]
        if token then info.klassen[token] = true end
      end
    end
    local beruf, skill = z:match("^Benötigt (.-) %((%d+)%)")
    if not beruf then beruf, skill = z:match("^Requires (.-) %((%d+)%)") end
    if beruf and W.BerufSchluessel(beruf) and not info.rezeptAnf then
      info.rezeptAnf = { beruf = W.BerufSchluessel(beruf), skill = tonumber(skill) }
    end
  end

  if klasse == 9 then -- Rezept
    local beruf = (info.rezeptAnf and info.rezeptAnf.beruf) or berufNachRezeptKlasse[unterklasse]
    info.rezept = {
      beruf = beruf,
      skill = info.rezeptAnf and info.rezeptAnf.skill or nil,
      name  = name:match("^[^:]+:%s*(.+)$") or name,  -- "Muster: Kupferweste" → "Kupferweste"
    }
  end

  cache[schluessel] = info
  return info
end

-- Kurzform zum Speichern in der Datenbasis (damit andere Spieler die Werte
-- auch ohne Item-Cache auswerten können)
function W.Kurzinfo(info)
  if not info then return nil end
  return { slot = info.slot, stufeMin = info.stufeMin, ruestung = info.ruestung,
           klasse = info.klasse, unterklasse = info.unterklasse, klassen = info.klassen }
end

-- Darf der Charakter c den Gegenstand anlegen (Slot, Typ, Klasse, Stufe)?
function W.KannTragen(info, c)
  if not (info and info.slot and SLOTS[info.slot]) then return false end
  if info.klassen and not info.klassen[c.klasse] then return false end
  if (c.stufe or 1) < (info.stufeMin or 0) then return false end
  if info.klasse == 4 then
    local ab = RUESTUNG[c.klasse] and RUESTUNG[c.klasse][info.unterklasse or -1]
    if not ab or (c.stufe or 1) < ab then return false end
  elseif info.klasse == 2 then
    if not (WAFFEN[c.klasse] and WAFFEN[c.klasse][info.unterklasse or -1]) then return false end
  end
  if info.slot == "INVTYPE_SHIELD" and not (RUESTUNG[c.klasse] and RUESTUNG[c.klasse][6]) then return false end
  return true
end

-- Beidhändig kämpfen (Classic): ab welcher Stufe die Nebenhand eine Waffe tragen darf
local BEIDHAENDIG = { WARRIOR = 20, ROGUE = 10, HUNTER = 20 }

-- Slot-Typ eines getragenen Gegenstands (gespeichert oder aus dem Link)
local function GetragenSlot(g)
  if not g then return nil end
  if g.slot then return g.slot end
  local i = g.link and W.ItemInfo(g.link)
  return i and i.slot
end

-- Welche getragenen Slots kommen für den Vergleich in Frage?
-- Liefert eine Liste von Slot-Nummern oder nil (= passt nicht).
local function VergleichsSlots(info, c)
  local slots = SLOTS[info.slot]
  if not slots then return nil end
  local aus = c.ausruestung or {}
  local zweihand = GetragenSlot(aus[16]) == "INVTYPE_2HWEAPON"
  local beid = BEIDHAENDIG[c.klasse] and (c.stufe or 1) >= BEIDHAENDIG[c.klasse]
  if info.slot == "INVTYPE_WEAPON" then
    -- Einhand: Nebenhand nur für Beidhänder, und nie neben einem Zweihänder
    if beid and not zweihand then return { 16, 17 } end
    return { 16 }
  elseif info.slot == "INVTYPE_WEAPONOFFHAND" then
    if not beid or zweihand then return nil end
    return { 17 }
  elseif info.slot == "INVTYPE_SHIELD" or info.slot == "INVTYPE_HOLDABLE" then
    if zweihand then return nil end               -- würde den Zweihänder verdrängen
    return { 17 }
  end
  return slots
end

-- Könnte c das brauchen? Liefert true, den getragenen Gegenstand des
-- Vergleichs-Slots ({ link, ruestung, stufeMin } oder nil = Slot leer) und
-- eine Bewertung (größer = deutlicheres Upgrade, für die Reihenfolge).
-- Regel (Daniel, 28.11.): Rüstungs-Slots Rüstungswert ≥ 95 % des getragenen,
-- übrige Slots Mindeststufe ≥ 95 % der getragenen, jeweils nach oben offen.
-- Bei zwei Slots (Ringe, Schmuck, Einhand bei Beidhändern) zählt der schwächere.
-- Ein leerer Slot zählt nur, wenn die Ausrüstung des Charakters überhaupt erfasst ist.
W.SCHWELLE = 0.95
function W.KoennteBrauchen(info, c)
  if not W.KannTragen(info, c) then return false end
  local slots = VergleichsSlots(info, c)
  if not slots then return false end
  if not (c.ausruestung and next(c.ausruestung)) then return false end   -- nichts erfasst
  local ruestungsSlot = RUESTUNGS_SLOT[info.slot] == true
  local schwaechster, schwaecherWert
  for _, s in ipairs(slots) do
    local g = c.ausruestung[s]
    if not g then return true, nil, math.huge end      -- freier Slot
    local wert = ruestungsSlot and (g.ruestung or 0) or (g.stufeMin or 0)
    if not schwaecherWert or wert < schwaecherWert then schwaechster, schwaecherWert = g, wert end
  end
  local neu = ruestungsSlot and (info.ruestung or 0) or (info.stufeMin or 0)
  if ruestungsSlot and (schwaecherWert or 0) <= 0 then return true, schwaechster, math.huge end
  if neu >= W.SCHWELLE * (schwaecherWert or 0) then
    local bewertung = (schwaecherWert or 0) > 0 and neu / schwaecherWert or math.huge
    return true, schwaechster, bewertung
  end
  return false
end

-- Kurztext zum Vergleich, z. B. "Rüstung 29 statt 30" oder "Stufe 20 statt 12"
function W.VergleichText(info, getragen)
  if not getragen then return "Slot leer" end
  if RUESTUNGS_SLOT[info.slot] then
    return ("Rüstung %d statt %d"):format(info.ruestung or 0, getragen.ruestung or 0)
  end
  return ("Stufe %d statt %d"):format(info.stufeMin or 0, getragen.stufeMin or 0)
end

-- Ist der Gegenstand gebunden bzw. nicht weitergebbar? Prüft Tooltip-Zeilen.
-- (Globale Texte können fehlen → nil; deshalb select statt ipairs)
local GEBUNDEN = {}
local function GebundenTexte(...)
  for i = 1, select("#", ...) do
    local t = select(i, ...)
    if type(t) == "string" then GEBUNDEN[t] = true end
  end
end
GebundenTexte(ITEM_SOULBOUND, ITEM_BIND_ON_PICKUP, ITEM_BIND_QUEST, ITEM_ACCOUNTBOUND,
                     ITEM_BNETACCOUNTBOUND, ITEM_BIND_TO_ACCOUNT, ITEM_BIND_TO_BNETACCOUNT,
                     "Seelengebunden", "Beim Aufheben gebunden", "Questgegenstand", "Accountgebunden",
                     "Battle.net-Accountgebunden", "Soulbound", "Binds when picked up", "Quest Item")
function W.IstGebunden(zeilen)
  for _, z in ipairs(zeilen or {}) do
    if GEBUNDEN[z] then return true end
  end
  return false
end

-- Name eines getragenen Gegenstands aus seinem Link
function W.LinkName(link)
  if type(link) ~= "string" then return "?" end
  return link:match("%[(.-)%]") or link
end

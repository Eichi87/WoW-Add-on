--[[ Leuchtturm – Modul: Tooltips (Schritt 4)

  Jeder Gegenstands-Tooltip bekommt die Charaktere (aller Spieler), die
  den Gegenstand brauchen könnten:
   - Slot, Rüstungstyp und Klasse passen, Mindeststufe erreicht
   - Rüstungs-Slots: Rüstungswert ≥ 95 % des getragenen (nach oben offen)
   - Schmuck, Ringe, Hals, Umhang, Waffen, Distanz: Mindeststufe ≥ der
     des getragenen Gegenstands
  Bei Rezepten gilt das für den Ergebnis-Gegenstand.

  Anzeige:  Könnte brauchen: Julias Priesterin (Lyra), trägt aktuell Robe der Eule
  Reihenfolge: deutlichstes Upgrade zuerst (leerer Slot, dann größtes
  Verhältnis neu/getragen); höchstens 4 Zeilen, der Rest als "… und N weitere".
  Daneben öffnen sich Vergleichs-Tooltips für die ersten zwei mit dem
  getragenen Gegenstand (aus dem gespeicherten Item-Link, mit allen Stats).
  Gebundene Gegenstände (seelengebunden, beim Aufheben gebunden, Quest)
  bekommen keine Zeilen – die kann niemand anderes bekommen.
  Der gerade gespielte Charakter wird nicht aufgeführt – für ihn zeigt
  das Spiel den Vergleich selbst (Shift).
]]

local ADDON, ns = ...
local W = ns.W

local T = {}
ns.Tooltip = T

-- Ergebnis-Gegenstand eines Rezept-Gegenstands
function T.ErgebnisVonRezept(info)
  local r = info.rezept
  for _, e in ipairs(W.AlleCharaktere(true)) do
    local b = r.beruf and e.c.berufe and e.c.berufe[r.beruf]
    local rz = b and b.rezepte and b.rezepte[r.name]
    if rz and rz.ergebnis then
      local voll = W.ItemInfo(rz.ergebnisLink or rz.ergebnis)
      if voll then return voll end
      if rz.ergebnisInfo then
        local k = {}
        for a, v in pairs(rz.ergebnisInfo) do k[a] = v end
        k.name, k.link = W.LinkName(rz.ergebnisLink), rz.ergebnisLink
        return k
      end
    end
  end
  -- Niemand kennt das Rezept: Ergebnis trägt fast immer den Rezeptnamen
  return W.ItemInfo(r.name)
end

-- Text des gerade angezeigten Tooltips (zeigt im Gegensatz zum Link auch
-- "Seelengebunden" bei Gegenständen in Taschen)
function T.AngezeigteZeilen(tooltip)
  local zeilen, name = {}, tooltip.GetName and tooltip:GetName()
  if not name then return zeilen end
  for i = 1, (tooltip.NumLines and tooltip:NumLines() or 0) do
    local fs = _G[name .. "TextLeft" .. i]
    local t = fs and fs.GetText and fs:GetText()
    if type(t) == "string" and not ns.IstGeheim(t) then zeilen[#zeilen + 1] = t end
  end
  return zeilen
end

-- Wird der Gegenstand in irgendeinem gespeicherten Rezept gebraucht?
function T.IstZutat(itemID)
  if not itemID then return false end
  for _, e in ipairs(W.AlleCharaktere(true)) do
    for _, b in pairs(e.c.berufe or {}) do
      for _, rz in pairs(b.rezepte or {}) do
        if rz.zutaten and rz.zutaten[itemID] then return true end
      end
    end
  end
  return false
end

-- Liste { eintrag, getragen, bewertung } für einen Gegenstand, deutlichstes
-- Upgrade zuerst (leerer Slot, dann größtes Verhältnis neu/getragen)
function T.Kandidaten(info)
  local ziel = info
  if info.rezept then ziel = T.ErgebnisVonRezept(info) end
  if not (ziel and ziel.slot) then return {}, ziel end
  local liste = {}
  for _, e in ipairs(W.AlleCharaktere()) do
    if not W.IstAktuell(e) then
      local ja, getragen, bewertung = W.KoennteBrauchen(ziel, e.c)
      if ja then liste[#liste + 1] = { eintrag = e, getragen = getragen, bewertung = bewertung or 0 } end
    end
  end
  table.sort(liste, function(a, b)
    if a.bewertung ~= b.bewertung then return a.bewertung > b.bewertung end
    return W.Bezeichnung(a.eintrag) < W.Bezeichnung(b.eintrag)
  end)
  return liste, ziel
end

ns:RegistriereModul({
  name  = "tooltip",
  titel = "Tooltip-Hinweise",
  standard = { aktiv = true, vergleiche = 2, maxZeilen = 4, altWarnungStunden = 24, vorrat = true, vorratZeilen = 3 },

  init = function(ctx, einst)
    local vergleich = {}
    for i = 1, einst.vergleiche do
      local tt = CreateFrame("GameTooltip", "LeuchtturmVergleich" .. i, UIParent, "GameTooltipTemplate")
      tt:SetFrameStrata("TOOLTIP")
      tt:SetScale(0.9)
      vergleich[i] = tt
    end
    local function VergleichAus()
      for _, tt in ipairs(vergleich) do tt:Hide() end
    end

    local function ZeigeVergleich(tooltip, liste)
      VergleichAus()
      if tooltip ~= GameTooltip then return end
      local anker = tooltip
      for _, n in ipairs({ "ShoppingTooltip2", "ShoppingTooltip1" }) do
        local st = _G[n]
        if st and st:IsShown() then anker = st break end
      end
      local n = 0
      for _, k in ipairs(liste) do
        if n >= #vergleich then break end
        if k.getragen and k.getragen.link then
          n = n + 1
          local tt = vergleich[n]
          tt:SetOwner(tooltip, "ANCHOR_NONE")
          tt:ClearAllPoints()
          local rechtsFrei = (anker:GetRight() or 0) + 300 < (UIParent:GetRight() or 1920)
          if rechtsFrei then tt:SetPoint("TOPLEFT", anker, "TOPRIGHT", 4, 0)
          else tt:SetPoint("TOPRIGHT", anker, "TOPLEFT", -4, 0) end
          if pcall(tt.SetHyperlink, tt, k.getragen.link) then
            tt:AddLine(" ")
            tt:AddLine("Getragen von " .. W.Bezeichnung(k.eintrag), 0.31, 0.76, 0.97)
            tt:Show()
            anker = tt
          else
            tt:Hide(); n = n - 1
          end
        end
      end
    end

    local function Ergaenze(tooltip, link)
      if not link or tooltip.leuchtturmFertig == link then return end
      tooltip.leuchtturmFertig = link
      local info = W.ItemInfo(link)
      if not info then return end
      -- Vorrat anderer Charaktere bei Handwerkswaren, Rezepten und allen Zutaten
      if einst.vorrat and (info.klasse == 7 or info.klasse == 9 or T.IstZutat(info.id)) then
        local z = W.VorratZeilen(info.id, einst.vorratZeilen)
        if z then
          for i, t in ipairs(z) do
            if i == 1 then tooltip:AddLine(t, 0.31, 0.76, 0.97)
            else tooltip:AddLine(t, 0.8, 0.8, 0.8) end
          end
          tooltip:Show()
        end
      end
      -- Gebundene Gegenstände (seelengebunden, beim Aufheben gebunden, Quest)
      -- kann niemand anderes bekommen: keine "Könnte brauchen"-Zeilen
      if W.IstGebunden(T.AngezeigteZeilen(tooltip)) then VergleichAus() return end
      local liste, ziel = T.Kandidaten(info)
      if #liste == 0 then VergleichAus() return end
      local grenze = time() - einst.altWarnungStunden * 3600
      for i, k in ipairs(liste) do
        if i > einst.maxZeilen then
          tooltip:AddLine(("… und %d weitere (/ltm hinweis zeigt alle)"):format(#liste - einst.maxZeilen), 0.6, 0.6, 0.6)
          break
        end
        local getragen = k.getragen and W.LinkName(k.getragen.link) or "nichts in diesem Slot"
        local alt = ""
        if (k.eintrag.c.aktualisiert or 0) < grenze then
          alt = " |cff999999(Stand " .. W.Alter(k.eintrag.c.aktualisiert) .. ")|r"
        end
        tooltip:AddLine(("Könnte brauchen: %s, trägt aktuell %s |cff999999(%s)|r%s"):format(
          W.Bezeichnung(k.eintrag), getragen, W.VergleichText(ziel, k.getragen), alt), 0.31, 0.76, 0.97, true)
      end
      tooltip:Show()
      ZeigeVergleich(tooltip, liste)
    end

    local function Verarbeite(tooltip)
      -- nur der normale und der Link-Tooltip; nie unsere eigenen Vergleichs-
      -- oder Blizzards Shopping-Tooltips (sonst blenden sie sich gegenseitig aus)
      if not (tooltip and tooltip.GetItem) or (tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip) then return end
      local ok, _, link = pcall(tooltip.GetItem, tooltip)
      if not ok or ns.IstGeheim(link) then return end
      pcall(Ergaenze, tooltip, link)
    end

    -- Moderne Tooltip-API (Mainline) oder klassischer Hook
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
      TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
        tooltip.leuchtturmFertig = nil
        Verarbeite(tooltip)
      end)
    else
      for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
        if tt then
          tt:HookScript("OnTooltipSetItem", Verarbeite)
          tt:HookScript("OnTooltipCleared", function(self) self.leuchtturmFertig = nil end)
        end
      end
    end
    GameTooltip:HookScript("OnHide", VergleichAus)
  end,
})

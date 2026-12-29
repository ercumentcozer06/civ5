-- Dunya 2026: oyunun bekleme odasina eklenen parca (iki bilgisayarda da calisir). Uc sorunu kapatir:
-- 1) Oyun listesinde bulamadigi haritaya boyundan 10 kisilik sinir koyuyor, 22 ulkeyle geri sayim hic baslamiyordu.
-- 2) "Senaryoyu yukle" bilgisi arkadasa gitmiyor, onun dunyasi sehirsiz aciliyordu.
-- 3) Secenekler sekmesi acilinca senaryo ev sahibinde de kapaniyordu.
local function D26_Bizim() return string.find(PreGame.GetMapScript() or "", "Dunya_2026", 1, true) ~= nil and PreGame.GetLoadFileName() == ""; end
local d26_enCok, d26_yok, d26_ciz, d26_yer = GetMaxPlayersForCurrentMap, SetupForNonScenarioMap, UpdateDisplay, "";
function GetMaxPlayersForCurrentMap()
	if (string.find(PreGame.GetMapScript() or "", "Dunya_2026", 1, true)) then return 22; end
	return d26_enCok();
end
function SetupForNonScenarioMap()
	if (not D26_Bizim()) then d26_yok(); end
end
local function D26_Senaryo()
	if (not D26_Bizim() or PreGame.GameStarted()) then return; end
	if (not PreGame.GetLoadWBScenario()) then PreGame.SetLoadWBScenario(true); end
	PreGame.SetOverrideScenarioHandicap(true);
	local yer = PreGame.GetCivilization(0) .. "/" .. PreGame.GetCivilization(1);
	if (yer == d26_yer) then return; end
	d26_yer = yer;
	UI.ResetScenarioPlayerSlots();
	for yuva = 0, 1 do		-- ana menu panelindeki siranin aynisi: once ev sahibi, sonra arkadas
		for i, o in ipairs(UI.GetMapPlayers(PreGame.GetMapScript()) or {}) do
			if (o.CivType == PreGame.GetCivilization(yuva)) then UI.MoveScenarioPlayerToSlot(i - 1, yuva); break; end
		end
	end
	print("D26|oda senaryosu|" .. yer);
end
function UpdateDisplay() d26_ciz(); D26_Senaryo(); end
Events.MultiplayerGameLaunched.Add(function() if (not PreGame.GetLoadWBScenario() and D26_Bizim()) then PreGame.SetLoadWBScenario(true); print("D26|HATA|senaryo son anda acildi"); end end);

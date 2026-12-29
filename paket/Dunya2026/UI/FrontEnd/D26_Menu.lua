-- Dunya 2026: ana menu paneli, ulke secimi, tek kisilik ve iki kisilik baslatma.
include("IconSupport");
include("InstanceManager");
include("D26_MenuVeri");

local g_satirlar = InstanceManager:new("UlkeSatiri", "Dugme", Controls.Liste);
local g_kart = InstanceManager:new("KartSatiri", "Zemin", Controls.Kart);
local ZORLUK = { "HANDICAP_CHIEFTAIN", "HANDICAP_PRINCE", "HANDICAP_KING", "HANDICAP_EMPEROR" };
local g_zorluk, g_cok, g_adim, g_secim, g_ilk = 2, false, 1, 3, nil;
local g_oda = nil;		-- kurulmakta olan iki kisilik oda

-- iki: iki kisilik oyunun haritasi (ayni harita, oyunun kendi casuslari kapali).
local function Harita(iki)
	for _, h in ipairs(Modding.GetMapFiles()) do
		if (string.find(h.File, iki and "Dunya_2026_Iki." or "Dunya_2026.", 1, true)) then return h.File; end
	end
	return nil;
end
local function Lider(tip)
	local b = GameInfo.Civilization_Leaders { CivilizationType = tip }();
	return b and GameInfo.Leaders[b.LeaderheadType];
end

-- Senaryodaki ulkeyi istenen oyuncu yuvasina tasir ve oyunu hazirlar.
local function Hazirla(ulkeler, zorluk)
	local dosya = Harita(#ulkeler > 1);
	if (dosya == nil) then print("D26|HATA|harita bulunamadi"); return false; end
	PreGame.SetRandomMapScript(false);
	PreGame.SetRandomWorldSize(false);
	PreGame.SetMapScript(dosya);
	PreGame.SetLoadWBScenario(true);
	PreGame.SetOverrideScenarioHandicap(true);
	local on = UI.GetMapPreview(dosya);
	if (on) then PreGame.SetWorldSize(on.MapSize); PreGame.SetGameSpeed(on.DefaultSpeed); end
	PreGame.SetMaxTurns(0);
	for v in GameInfo.Victories() do PreGame.SetVictory(v.ID, false); end
	PreGame.SetGameOption("GAMEOPTION_NO_BARBARIANS", true);
	PreGame.SetGameOption("GAMEOPTION_NO_GOODY_HUTS", true);
	PreGame.SetGameOption("GAMEOPTION_NO_CITY_RAZING", true);		-- bugunun dunyasinda sehir haritadan silinmez; yikim bitisik sehrin karesini de sahipsiz birakip oyunu cokertiyordu
	PreGame.SetGameOption("GAMEOPTION_NO_TUTORIAL", true);
	-- 63 ulkenin hamlesi animasyonla dakikalar surer: hizli savas ve hizli hareket acik baslar.
	PreGame.SetGameOption("GAMEOPTION_QUICK_COMBAT", true);
	PreGame.SetGameOption("GAMEOPTION_QUICK_MOVEMENT", true);
	PreGame.SetQuickCombat(true);
	PreGame.SetQuickMovement(true);
	UI.ResetScenarioPlayerSlots();
	local liste = UI.GetMapPlayers(dosya);
	if (liste == nil) then print("D26|HATA|senaryo oyunculari okunamadi"); return false; end
	for yuva, tip in ipairs(ulkeler) do
		for i, o in pairs(liste) do
			local u = GameInfo.Civilizations[o.CivType];
			if (u and u.Type == tip) then
				UI.MoveScenarioPlayerToSlot(i - 1, yuva - 1);
				PreGame.SetCivilization(yuva - 1, u.ID);
				PreGame.SetHandicap(yuva - 1, GameInfo.HandicapInfos[zorluk].ID);
				print("D26|secim|" .. tip .. "|senaryo " .. (i - 1) .. " -> yuva " .. (yuva - 1));
				break;
			end
		end
	end
	return true;
end

local function TekBasla(tip, zorluk)
	PreGame.Reset();
	PreGame.SetPersistSettings(false);
	PreGame.SetGameType(GameTypes.GAME_SINGLE_PLAYER);
	PreGame.ResetSlots();
	if (Hazirla({ tip }, zorluk)) then
		Events.SerialEventStartGame();
		UIManager:SetUICursor(1);
	end
end
LuaEvents.D26_TekBasla.Add(TekBasla);

-- Iki kisi: ev sahibi 1. yuvada, arkadas 2. yuvada. Oda kurulunca oyun yuvalari sifirlar; ulkeler odaya bir kez daha yazilir:
-- 1 ev sahibi, 2 arkadasa ayrilmis bos yer, kalan yirmisi yapay zeka. Boylece kimsenin odada ulke aramasi gerekmez.
local function YuvalariYaz(ulkeler, zorluk)
	local sira, z = {}, GameInfo.HandicapInfos[zorluk].ID;
	for i, o in ipairs(UI.GetMapPlayers(Harita(true)) or {}) do sira[i] = o.CivType; end
	for yuva, tip in ipairs(ulkeler) do
		local id = GameInfo.Civilizations[tip].ID;
		for i = 1, #sira do if (sira[i] == id) then sira[i] = sira[yuva]; sira[yuva] = id; break; end end
	end
	for i, id in ipairs(sira) do
		local y = i - 1;
		PreGame.SetCivilization(y, id);
		PreGame.SetTeam(y, y);
		PreGame.SetSlotClaim(y, SlotClaim.SLOTCLAIM_ASSIGNED);
		if (i > #ulkeler) then PreGame.SetSlotStatus(y, SlotStatus.SS_COMPUTER); PreGame.SetHandicap(y, 1);
		else PreGame.SetHandicap(y, z); if (i > 1) then PreGame.SetSlotStatus(y, SlotStatus.SS_OPEN); PreGame.SetSlotClaim(y, SlotClaim.SLOTCLAIM_RESERVED); end end
	end
	Network.BroadcastPlayerInfo();
end
local function CokKur(ben, o, internet)
	PreGame.Reset();
	PreGame.SetPersistSettings(false);
	PreGame.SetInternetGame(internet);
	PreGame.SetGameType(GameTypes.GAME_NETWORK_MULTIPLAYER);
	PreGame.SetLoadFileName("");
	PreGame.ResetGameOptions();
	PreGame.SetGameOption("GAMEOPTION_DYNAMIC_TURNS", false);
	PreGame.SetGameOption("GAMEOPTION_SIMULTANEOUS_TURNS", true);
	PreGame.ResetSlots();
	if (not Hazirla({ ben, o }, ZORLUK[g_zorluk])) then return; end
	local ad = "World 2026";
	local sonuc, bekle;
	if (internet) then sonuc, bekle = Matchmaking.HostInternetGame(ad, 22); else sonuc, bekle = Matchmaking.HostLANGame(ad, 22); end
	print("D26|oda|" .. tostring(internet) .. "|" .. tostring(sonuc) .. "|" .. tostring(bekle));
	g_oda = { ben, o };
end
-- Oda hazir oldugunda (internet odasi birkac saniye sonra acilir) yuvalar bir kez yazilir.
local function OdaHazir()
	if (g_oda and Matchmaking.IsHost()) then local l = g_oda; g_oda = nil; YuvalariYaz(l, ZORLUK[g_zorluk]); print("D26|oda yuvalari yazildi"); end
end
for _, ad in ipairs({ "MultiplayerJoinRoomComplete", "MultiplayerConnectionComplete", "ConnectedToNetworkHost", "PreGameDirty" }) do Events[ad].Add(OdaHazir); end

LuaEvents.D26_CokBasla.Add(CokKur);

---------------------------------------------------------------- ekran
local EN = { kara = 34, deniz = 22, hava = 10, nuk = 10, sehir = 25 };
local KONUM = {
	Democracy = "Governments change here. Parties, courts and the bureaucracy limit what you can order, and voters punish what you cannot hide.",
	Autocracy = "Decisions are quick and mistakes are quiet, until the army or the street decides otherwise.",
	["Hybrid Regime"] = "Elections are real, and so are the power centres behind them. You balance both.",
	Transition = "The state is weak. Rivals at home are as dangerous as armies abroad, and patrons expect to be paid.",
	Theocracy = "Clerics, guards and an elected face. Legitimacy is the front line.",
	Monarchy = "Money buys loyalty and time. Foreign protection buys the rest.",
};
local function Goster(n)
	g_secim = n;
	local u = D26_ULKELER[n];
	local c = GameInfo.Civilizations[u.tip];
	local l = Lider(u.tip);
	Controls.UlkeAd:SetText(u.ad);
	Controls.LiderAd:SetText(u.lider .. "  -  " .. u.rejim);
	Controls.Yazi:SetText(u.yazi);
	Controls.Konum:SetText(KONUM[u.rejim] or "");
	if (c) then
		IconHookup(c.PortraitIndex, 80, c.IconAtlas, Controls.BuyukBayrak);
		Controls.Harita:SetTexture(c.MapImage);
	end
	if (l) then IconHookup(l.PortraitIndex, 128, l.IconAtlas, Controls.Portre); end
	g_kart:ResetInstances();
	for _, s in ipairs({ { "Ground forces", "kara", u.kara * 25 .. ",000 troops" }, { "Navy", "deniz", u.deniz .. " task groups" }, { "Air force", "hava", u.hava .. " wings" },
			{ "Strategic warheads", "nuk", u.nuk > 0 and u.nuk .. " groups" or "none" }, { "Cities", "sehir", tostring(u.sehir) } }) do
		local k = g_kart:GetInstance();
		k.Ad:SetText(s[1]);
		k.Deger:SetText(s[3]);
		k.Cubuk:SetSizeX(math.max(1, math.floor(200 * math.min(1, u[s[2]] / EN[s[2]]))));
	end
	Controls.Kart:CalculateSize();
	Controls.Kart:ReprocessAnchoring();
end
local function Listele()
	g_satirlar:ResetInstances();
	for n, u in ipairs(D26_ULKELER) do
		local s = g_satirlar:GetInstance();
		local c = GameInfo.Civilizations[u.tip];
		s.Ad:SetText(u.ad);
		s.Alt:SetText(u.lider .. ", " .. u.rejim);
		if (c) then IconHookup(c.PortraitIndex, 45, c.IconAtlas, s.Bayrak); end
		s.Secili:SetHide(n ~= g_secim);
		s.Dugme:SetDisabled(g_ilk == n);
		s.Dugme:SetAlpha(g_ilk == n and 0.4 or 1);
		s.Dugme:RegisterCallback(Mouse.eLClick, function() Goster(n); Listele(); end);
	end
	Controls.Liste:CalculateSize();
	Controls.Liste:ReprocessAnchoring();
	Controls.ListePanel:CalculateInternalSize();
end
local function Tazele()
	local z = GameInfo.HandicapInfos[ZORLUK[g_zorluk]];
	Controls.ZorlukYazi:SetText("Difficulty: " .. Locale.ConvertTextKey(z.Description));
	local ikinci = g_cok and g_adim == 2;
	Controls.Baslik:SetText(not g_cok and "Choose Your Country" or (ikinci and "Choose Your Friend's Country" or "Choose Your Country"));
	Controls.BaslaYazi:SetText(not g_cok and "Begin" or (ikinci and "Host Online" or "Next"));
	Controls.YerelDugme:SetHide(not ikinci);
	Listele();
	Goster(g_secim);
end
local function Ac(cok)
	g_cok, g_adim, g_ilk = cok, 1, nil;
	Controls.Panel:SetHide(true);
	Controls.Secim:SetHide(false);
	Tazele();
end
local function Kapat()
	Controls.Secim:SetHide(true);
	Controls.Panel:SetHide(false);
end
Controls.TekDugme:RegisterCallback(Mouse.eLClick, function() Ac(false); end);
Controls.CokDugme:RegisterCallback(Mouse.eLClick, function() Ac(true); end);
Controls.GeriDugme:RegisterCallback(Mouse.eLClick, function()
	if (g_cok and g_adim == 2) then g_adim = 1; g_secim = g_ilk; g_ilk = nil; Tazele(); else Kapat(); end
end);
Controls.ZorlukDugme:RegisterCallback(Mouse.eLClick, function() g_zorluk = g_zorluk % #ZORLUK + 1; Tazele(); end);
Controls.BaslaDugme:RegisterCallback(Mouse.eLClick, function()
	if (not g_cok) then TekBasla(D26_ULKELER[g_secim].tip, ZORLUK[g_zorluk]);
	elseif (g_adim == 1) then g_ilk = g_secim; g_adim = 2; g_secim = (g_ilk == 1) and 3 or 1; Tazele();
	else CokKur(D26_ULKELER[g_ilk].tip, D26_ULKELER[g_secim].tip, true); end
end);
Controls.YerelDugme:RegisterCallback(Mouse.eLClick, function() CokKur(D26_ULKELER[g_ilk].tip, D26_ULKELER[g_secim].tip, false); end);
LuaEvents.D26_Ac.Add(Ac);
print("D26|menu yuklendi|ulke " .. #D26_ULKELER .. "|harita " .. tostring(Harita()) .. "|TR " .. tostring(GameInfo.Civilizations["CIVILIZATION_D26_TURKIYE"] ~= nil));
if (Harita() == nil or Harita(true) == nil) then
	local n = 0;
	for _, h in ipairs(Modding.GetMapFiles()) do n = n + 1; if (n <= 3) then print("D26|harita listesi|" .. h.File); end end
	print("D26|HATA|harita listede yok, listede " .. n .. " harita var");
end

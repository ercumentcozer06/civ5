-- Baglanti nobetcisi (yalniz iki kisilik oyun).
-- Olculen sorun: kopan oyuncu oyuna geri yuklenirken obur taraf ayi bitirirse iki tarafta da kimsenin sirasi olmuyor, oyun orada kaliyor.
-- Cozum: kopan oyuncu donene kadar ay bitirilemez. Beklenince donusten sonraki aylar iki bilgisayarda birebir ayni cikti (olculdu).
-- Network.ForceResync bu surumde bos bir islevdir, kullanilmaz; ayrisma olursa oyunun kendi ay sonu denetimi esitler.
include("IconSupport");
MapModData.D26_Kilit = nil;
if (not PreGame.IsMultiplayerGame()) then ContextPtr:SetHide(true); return; end

local YOK, KATILIYOR = 1, 2;
local BEKLE, TAKILDI = 2, 60;							-- saniye
local g_vardi, g_gitti, g_bekle = {}, {}, 0;
local g_durum, g_kim, g_sure, g_izin, g_donen, g_sessiz, g_adim, g_uyardi = nil, nil, 0, false, nil, 0, 0, false;

local function EvSahibi() return Matchmaking.GetHostID() == Game.GetActivePlayer(); end
local function Ad(i) return Players[i]:GetCivilizationShortDescription(); end

local function Goster(durum, kim)
	if (durum == g_durum and kim == g_kim) then return; end
	print("D26|baglanti|" .. tostring(g_durum) .. " > " .. tostring(durum) .. "|" .. tostring(kim) .. "|ev " .. tostring(EvSahibi()));
	g_durum, g_kim, g_sure = durum, kim, 0;
	Controls.Serit:SetHide(durum == nil);
	if (not durum) then return; end
	IconHookup(GameInfo.Civilizations[Players[kim]:GetCivilizationType()].PortraitIndex, 64, "D26_BAYRAK_ATLAS", Controls.Bayrak);
	Controls.Baslik:SetText(durum == YOK and "Connection lost" or "Rejoining");
	Controls.Devam:SetHide(durum ~= YOK);
end

local function Yazi()
	local n, ad = math.floor(g_sure), Ad(g_kim);
	if (g_durum == YOK) then
		return ad .. " has left the table. The month will not end until they return.[NEWLINE]" .. (EvSahibi() and "They can join this same game again from the multiplayer list." or
			"If it was your own line, leave to the main menu and join this same game again.") .. "  " .. string.format("%d:%02d", math.floor(n / 60), n % 60);
	end
	return ad .. " is loading the game. Everything waits for a moment, then the month goes on where it stopped.";
end

-- Ay bitirme dugmesi (ActionInfoPanel kopyasi) ve Enter tusu bu anahtara bakar.
local function Kilit()
	local eski = MapModData.D26_Kilit;
	MapModData.D26_Kilit = (g_durum == KATILIYOR or (g_durum == YOK and not g_izin)) and Ad(g_kim) or nil;
	if (eski ~= MapModData.D26_Kilit) then LuaEvents.D26_KilitDegisti(); end
	if (MapModData.D26_Kilit and Network.HasSentNetTurnComplete() and Players[Game.GetActivePlayer()]:IsTurnActive()) then Network.SendTurnUnready(); end
end

local function Bak()
	local ben, yok, katilan = Game.GetActivePlayer(), nil, nil;
	for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
		if (i ~= ben) then
			local bagli, yukleniyor = Network.IsPlayerConnected(i), Network.IsPlayerHotJoining(i);
			if (yukleniyor) then katilan = katilan or i; g_gitti[i] = true;
			elseif (bagli) then
				if (g_gitti[i]) then g_donen = i; end
				g_vardi[i], g_gitti[i] = true, nil;
			elseif (g_vardi[i]) then yok = yok or i; g_gitti[i] = true; end
		end
	end
	if (katilan) then g_donen = nil; Goster(KATILIYOR, katilan);
	elseif (g_donen) then									-- dondu: iki taraf da ayni noktaya gelsin diye iki saniye daha
		if (g_durum ~= KATILIYOR) then Goster(KATILIYOR, g_donen); end
		g_bekle = g_bekle + .25;
		if (g_bekle >= BEKLE) then g_donen, g_izin = nil, false; Goster(nil); end
	elseif (yok) then Goster(YOK, yok);
	else g_izin = false; Goster(nil); end
	if (not g_donen) then g_bekle = 0; end
	-- Hic kimsenin sirasi yokken bir dakika boyunca hicbir ulke oynamiyorsa oyun takilmistir: ne yapilacagini soyle.
	g_sessiz = (Game.GetNumGameTurnActive() == 0 and not Game.IsPaused() and g_durum == nil) and g_sessiz + .25 or 0;
	if (g_sessiz >= TAKILDI and not g_uyardi) then
		g_uyardi = true; print("D26|baglanti|takildi");
		Events.GameplayAlertMessage("The month does not move on. The host should load the newest autosave, nothing is lost but this month.");
	elseif (g_sessiz == 0) then g_uyardi = false; end
	Kilit();
end

Events.AIProcessingStartedForPlayer.Add(function() g_sessiz = 0; end);
Events.AIProcessingEndedForPlayer.Add(function() g_sessiz = 0; end);
ContextPtr:SetUpdate(function(dt)
	g_adim = g_adim + dt;
	if (g_adim < .25) then return; end
	g_sure, g_adim = g_sure + g_adim, 0;
	Bak();
	if (g_durum) then Controls.Yazi:SetText(Yazi()); end
end);
ContextPtr:SetInputHandler(function(uiMsg, wParam)
	if (MapModData.D26_Kilit and wParam == Keys.VK_RETURN and (uiMsg == KeyEvents.KeyDown or uiMsg == KeyEvents.KeyUp)) then print("D26|baglanti|enter tutuldu"); return true; end
	return false;
end);
local function Onsuz() g_izin = true; Controls.Serit:SetHide(true); Kilit(); print("D26|baglanti|onsuz devam"); end
Controls.Devam:RegisterCallback(Mouse.eLClick, Onsuz);
LuaEvents.D26_OnsuzDevam.Add(Onsuz);
Controls.Serit:SetHide(true);
print("D26|baglanti|hazir|ev " .. tostring(EvSahibi()));

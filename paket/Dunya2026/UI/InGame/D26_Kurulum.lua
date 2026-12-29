-- Dunya 2026: ACILIS KURULUMU. Oyun ilk acildiginda bir kez calisir; iki bilgisayarda ayni sira, ayni sonuc.
-- Rastgelelik yoktur. Kayda "D26_KURULUM" yazilir, yuklenen oyunda tekrar calismaz.
include("D26_Veri");

local G = GameInfoTypes;
local NATO = {};
for _, k in ipairs(D26_V.nato) do NATO[k] = true; end

D26 = D26 or {};
D26.kod = {};			-- oyuncu numarasi -> ulke kodu
D26.no = {};			-- ulke kodu -> oyuncu numarasi

function D26.Tani()
	for i = 0, GameDefines.MAX_CIV_PLAYERS - 1 do
		local p = Players[i];
		if (p and p:IsEverAlive()) then
			local tip;
			if (i < GameDefines.MAX_MAJOR_CIVS) then
				local c = GameInfo.Civilizations[p:GetCivilizationType()];
				tip = c and D26_V.ulke[c.Type];
			else
				local c = GameInfo.MinorCivilizations[p:GetMinorCivType()];
				tip = c and D26_V.devlet[c.Type];
			end
			if (tip) then D26.kod[i] = tip.kod; D26.no[tip.kod] = i; end
		end
	end
end

-- Her zaman kucuk numaradan buyuge: iki bilgisayarda sira degismesin.
function D26.Sirali()
	local i = -1;
	return function()
		repeat i = i + 1; until (i >= GameDefines.MAX_CIV_PLAYERS or D26.kod[i]);
		if (D26.kod[i]) then return i, D26.kod[i]; end
	end
end

local function Sehir(x, y)
	local k = Map.GetPlot(x, y);
	return k and k:GetPlotCity();
end
local function Takim(kod)
	local n = D26.no[kod];
	return n and Teams[Players[n]:GetTeam()], n;
end

-- Insan oyuncuyla kurulan zorlama dostluk ve kinama lider ekranini acar; onlarla iliski D26.IliskiPuani'ndan gelir.
local function Yapay(a, b) return not Players[a]:IsHuman() and not Players[b]:IsHuman(); end

local POLITIKA = {
	ortak = "TRADITION ARISTOCRACY OLIGARCHY LANDED_ELITE MONARCHY COMMERCE CARAVANS TRADE_UNIONS",
	demokrasi = "RATIONALISM SECULARISM HUMANISM FREE_THOUGHT PATRONAGE CONSULATES LIBERTY REPUBLIC",
	otokrasi = "HONOR DISCIPLINE MILITARY_CASTE PROFESSIONAL_ARMY PATRONAGE CONSULATES",
	melez = "HONOR DISCIPLINE MILITARY_CASTE PROFESSIONAL_ARMY PATRONAGE CONSULATES RATIONALISM SECULARISM",
	gecis = "HONOR DISCIPLINE",
	teokrasi = "PIETY ORGANIZED_RELIGION MANDATE_OF_HEAVEN THEOCRACY HONOR DISCIPLINE MILITARY_CASTE",
	monarsi = "PATRONAGE CONSULATES PHILANTHROPY PIETY ORGANIZED_RELIGION MERCANTILISM",
	FREEDOM = "OPEN_SOCIETY CIVIL_SOCIETY ECONOMIC_UNION UNIVERSAL_HEALTHCARE_F NEW_DEAL",
	AUTOCRACY = "MOBILIZATION FORTIFIED_BORDERS UNITED_FRONT UNIVERSAL_HEALTHCARE_A POLICE_STATE",
};
local INANC = {			-- panteon, kurucu, takipci, takipci 2, gelistirici
	ISLAM = "DESERT_FOLKLORE PILGRIMAGE MOSQUES CHARITABLE_MISSIONS RELIGIOUS_COMMUNITY",
	D26_SII = "SACRED_PATH CEREMONIAL_BURIAL PAGODAS GURUSHIP RELIQUARY",
	CHRISTIANITY = "GODDESS_LOVE PAPAL_PRIMACY CATHEDRALS RELIGIOUS_ART MISSIONARY_ZEAL",
	ORTHODOXY = "MONUMENT_GODS WORLD_CHURCH MONASTERIES LITURGICAL_DRAMA RELIGIOUS_UNITY",
	PROTESTANTISM = "GOD_CRAFTSMEN TITHE JESUIT_EDUCATION RELIGIOUS_CENTER RELIGIOUS_TEXTS",
	JUDAISM = "ANCESTOR_WORSHIP INTERFAITH_DIALOGUE CHORAL_MUSIC PEACE_GARDENS DEFENDER_FAITH",
	D26_ATEIZM = "D26_OZGUR D26_LAIKLIK D26_REFAH D26_HUMANIZM D26_SEKULER",
};

local ADIM = {};
local function Adim(ad, f) ADIM[#ADIM + 1] = { ad, f }; end

Adim("tekno", function()
	local n = 0;
	for i, kod in D26.Sirali() do
		local tip = D26_V.ulke[D26_V.tip[kod]] or D26_V.devlet[D26_V.tip[kod]];
		local t, yok = Teams[Players[i]:GetTeam()], {};
		for _, x in ipairs(D26_V.tekno[tip.duzey]) do yok[x] = true; end
		for _, x in ipairs(D26_V.teknoek[kod] or {}) do yok[x] = nil; end		-- gercekte elinde olan: Rusya'nin Oresnik'i, Turkiye'nin Kizilelma'si
		for r in GameInfo.Technologies() do
			local var = t:IsHasTech(r.ID);
			if (yok[r.Type] and var) then t:SetHasTech(r.ID, false); n = n + 1;
			elseif (not yok[r.Type] and not var) then t:SetHasTech(r.ID, true); n = n + 1; end
		end
	end
	for _, kod in ipairs(D26_V.nukleer) do
		local t = Takim(kod);
		if (t) then t:ChangeProjectCount(G.PROJECT_MANHATTAN_PROJECT, 1); end
	end
	return n;
end);

Adim("politika", function()
	local n = 0;
	for i, kod in D26.Sirali() do
		local u = D26_V.ulke[D26_V.tip[kod]];
		if (u) then
			local p = Players[i];
			local function Ver(liste)
				for ad in string.gmatch(liste or "", "%S+") do
					local dal, pol = G["POLICY_BRANCH_" .. ad], G["POLICY_" .. ad];
					if (dal and not p:IsPolicyBranchUnlocked(dal)) then p:SetPolicyBranchUnlocked(dal, true); end
					if (pol and not p:HasPolicy(pol)) then p:SetHasPolicy(pol, true); n = n + 1; end
				end
			end
			Ver(POLITIKA.ortak); Ver(POLITIKA[u.rejim]);
			if (u.ideoloji) then
				p:SetPolicyBranchUnlocked(G["POLICY_BRANCH_" .. u.ideoloji], true);
				Ver(POLITIKA[u.ideoloji]);
			end
		end
	end
	return n;
end);

Adim("din", function()
	local n = 0;
	for _, din in ipairs({ "ISLAM", "CHRISTIANITY", "ORTHODOXY", "PROTESTANTISM", "JUDAISM", "D26_SII", "D26_ATEIZM" }) do
		local k, b = D26_V.kutsal[din], {};
		for x in string.gmatch(INANC[din], "%S+") do b[#b + 1] = G["BELIEF_" .. x]; end
		local s, kurucu = Sehir(k[3], k[4]), D26.no[k[1]];
		if (s and kurucu) then
			Game.FoundPantheon(kurucu, b[1]);
			Game.FoundReligion(kurucu, G["RELIGION_" .. din], nil, b[2], b[3], -1, -1, s);
			Game.EnhanceReligion(kurucu, G["RELIGION_" .. din], b[4], b[5]);
			n = n + 1;
		end
	end
	for i, kod in D26.Sirali() do
		local tip = D26_V.ulke[D26_V.tip[kod]] or D26_V.devlet[D26_V.tip[kod]];
		for s in Players[i]:Cities() do
			local din = D26_V.sehirdin[s:GetX() .. "," .. s:GetY()] or tip.din;
			if (din) then
				s:AdoptReligionFully(G["RELIGION_" .. din]);
				local karma = D26_V.karma[s:GetX() .. "," .. s:GetY()];
				if (karma) then s:ConvertPercentFollowers(G["RELIGION_" .. karma[1]], G["RELIGION_" .. din], karma[2]); end
				local pay = D26_V.sehirateizm[s:GetX() .. "," .. s:GetY()] or D26_V.ateizm[kod] or 0;
				if (pay > 0) then s:ConvertPercentFollowers(G.RELIGION_D26_ATEIZM, G["RELIGION_" .. din], pay); end
			end
		end
	end
	return n;
end);

Adim("eser", function()
	local n = 0;
	for _, e in ipairs(D26_V.eser) do
		local s = Sehir(e[2], e[3]);
		if (s and G[e[1]]) then
			s:SetNumRealBuilding(G[e[1]], 1);
			if (s:GetBuildingGreatWork(GameInfo.Buildings[e[1]].BuildingClass and G[GameInfo.Buildings[e[1]].BuildingClass], 0) >= 0) then n = n + 1; end
		end
	end
	return n .. "/" .. #D26_V.eser;
end);

-- Kultur birikimi: once eklenir sonra geri alinir, boylece politika parasi degismez ama "simdiye kadar uretilen" sayisi dolar.
Adim("kultur", function()
	for i, kod in D26.Sirali() do
		local k = (D26_V.kultur[kod] or 0) * 1000;
		if (k > 0) then Players[i]:ChangeJONSCulture(k); Players[i]:ChangeJONSCulture(-k); end
	end
	return Players[D26.no.USA]:GetJONSCultureEverGenerated();
end);

Adim("birlik", function()
	local n, gemi = 0, {};
	for i in D26.Sirali() do					-- yerlesimci ve kasif gibi baslangic birimleri
		local sil = {};
		for u in Players[i]:Units() do if (u:GetUnitType() == G.UNIT_SETTLER) then sil[#sil + 1] = u; end end
		for _, u in ipairs(sil) do u:Kill(true, -1); end
	end
	for _, h in ipairs(D26_V.birlik) do
		local p = Players[D26.no[h[1]]];
		if (p and G[h[2]]) then
			local u = p:InitUnit(G[h[2]], h[3], h[4]); n = n + 1;
			if (u and D26_V.gemi[h[1]] and u:GetUnitClassType() == G.UNITCLASS_CARRIER) then		-- ucak gemileri gercek adlariyla
				gemi[h[1]] = (gemi[h[1]] or 0) + 1;
				local ad = D26_V.gemi[h[1]][gemi[h[1]]];
				if (ad) then u:SetName(ad); end
			end
		elseif (p) then print("D26|birlik tipi yok|" .. h[2]); end
	end
	local s = Sehir(D26_V.savunma[1], D26_V.savunma[2]);	-- Corum savunma sanayi ussu
	if (s) then s:SetNumRealBuilding(G.BUILDING_D26_SAVUNMA, 1); end
	for _, h in ipairs(D26_V.siber) do local c = Sehir(h[2], h[3]); if (c) then c:SetNumRealBuilding(G.BUILDING_D26_SIBER, 1); end end	-- siber komutanliklar
	local f = D26_V.cipev and Sehir(D26_V.cipev[1], D26_V.cipev[2]); if (f) then f:SetNumRealBuilding(G.BUILDING_D26_CIP, 1); end			-- Teksas'taki cip fabrikalari
	for kod, f in pairs(D26_V.f35) do			-- F-35 kullanan ulkelerin hava usleri
		if (f >= 100 and D26.no[kod]) then for c in Players[D26.no[kod]]:Cities() do if (c:GetNumRealBuilding(G.BUILDING_AIRPORT) > 0) then c:SetNumRealBuilding(G.BUILDING_D26_F35, 1); end end end
	end
	return n;
end);

Adim("ithalat", function()
	for kod, l in pairs(D26_V.ithal) do
		local n = D26.no[kod];
		for r, m in pairs(l) do if (n and G["RESOURCE_" .. r]) then Players[n]:ChangeNumResourceTotal(G["RESOURCE_" .. r], m, true); end end
	end
	-- Bugun ayakta olan ordu ve sanayi hammaddesini buluyor: eksik kalan kisim da ithalattir
	local k = 0;
	for i in D26.Sirali() do
		if (i < GameDefines.MAX_MAJOR_CIVS) then
			for _, r in ipairs({ "IRON", "HORSE", "COAL", "OIL", "ALUMINUM", "URANIUM" }) do
				local var = Players[i]:GetNumResourceAvailable(G["RESOURCE_" .. r], true);
				if (var < 0) then Players[i]:ChangeNumResourceTotal(G["RESOURCE_" .. r], 1 - var, true); k = k - var; end
			end
		end
	end
	return k;
end);

-- 2026'da bilinmeyen toprak yok: butun haritayi herkes bilir. Yapay zekanin haritasi hemen acilir. Insan oyuncununki baskentten
-- disariya dogru parca parca acilir: oyunun cizim kuyrugu 4 MB, tasmayi denetlemiyor ve butun harita tek karede acilinca
-- (en cok tarlalar yuzunden) 4,4 MB doluyordu; oyun acilista bazen kapaniyordu. Sira her bilgisayarda aynidir.
Adim("harita", function()
	for k = 0, Map.GetNumPlots() - 1 do
		local plot = Map.GetPlotByIndex(k);
		for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
			if (Players[i]:IsAlive() and not Players[i]:IsHuman()) then plot:SetRevealed(Players[i]:GetTeam(), true); end
		end
	end
end);

local g_acilan = nil;		-- { { takim, sirali kareler }, ... }
local g_sira = 0;
function D26.HaritaHazirla()
	g_acilan, g_sira = {}, 0;
	for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
		local p = Players[i];
		if (p:IsAlive() and p:IsHuman()) then
			local s, l, uzak = p:GetCapitalCity(), {}, {};
			for k = 0, Map.GetNumPlots() - 1 do
				local plot = Map.GetPlotByIndex(k);
				if (not plot:IsRevealed(p:GetTeam())) then l[#l + 1] = k; uzak[k] = s and Map.PlotDistance(plot:GetX(), plot:GetY(), s:GetX(), s:GetY()) or 0; end
			end
			table.sort(l, function(a, b) if (uzak[a] ~= uzak[b]) then return uzak[a] < uzak[b]; end return a < b; end);
			g_acilan[#g_acilan + 1] = { p:GetTeam(), l };
		end
	end
end
-- Siradaki parcayi acar; acilan pay (0..1) doner, bitince nil.
function D26.HaritaParca(adet)
	if (g_acilan == nil) then return nil; end
	local en = 0;
	for _, a in ipairs(g_acilan) do
		for n = g_sira + 1, math.min(g_sira + adet, #a[2]) do Map.GetPlotByIndex(a[2][n]):SetRevealed(a[1], true); end
		en = math.max(en, #a[2]);
	end
	g_sira = g_sira + adet;
	if (g_sira >= en) then g_acilan = nil; return nil; end
	return g_sira / en;
end

-- Birlesmis Milletler'in ev sahibi ABD olsun: oyun, herkesi taniyan ILK siradaki ulkeyi kurucu yapiyor. ABD'den onceki siradaki
-- ulkeler Avusturya'yla (Avusturya ise Libya'yla) ikinci ayin basinda tanisir; kurul o arada ABD'de kurulur.
function D26.SonraTanisan()
	local l, abd, aut, lby = {}, D26.no.USA, D26.no.AUT, D26.no.LBY;
	if (not (abd and aut and lby)) then return l; end
	for i = 0, abd - 1 do if (D26.kod[i]) then l[#l + 1] = { i, i == aut and lby or aut }; end end
	return l;
end
function D26.TanismaTamamla()
	for _, x in ipairs(D26.SonraTanisan()) do
		local t, o = Teams[Players[x[1]]:GetTeam()], Players[x[2]]:GetTeam();
		if (not t:IsHasMet(o)) then t:Meet(o, true); end
	end
end
Adim("tanisma", function()
	local l = {};
	for i in D26.Sirali() do l[#l + 1] = i; end
	table.sort(l);
	local sonra = {};
	for _, x in ipairs(D26.SonraTanisan()) do sonra[x[1] * 100 + x[2]] = true; sonra[x[2] * 100 + x[1]] = true; end
	for a = 1, #l do
		for b = a + 1, #l do
			if (l[a] < GameDefines.MAX_MAJOR_CIVS and not sonra[l[a] * 100 + l[b]]) then
				local t, o = Teams[Players[l[a]]:GetTeam()], Players[l[b]]:GetTeam();
				if (not t:IsHasMet(o)) then t:Meet(o, true); end
			end
		end
	end
	return #l;
end);

Adim("savas", function()
	local n = 0;
	for _, s in ipairs(D26_V.savas) do
		local a, b = Takim(s[1]), Takim(s[2]);
		if (a and b and not a:IsAtWar(b:GetID())) then a:DeclareWar(b:GetID()); n = n + 1; end
	end
	return n;
end);

-- Gercek harita bitisik sehirler ister (Kramatorsk-Donetsk, Gazze-Tel Aviv); oyun buna hazir degil: bir sehir el degistirince ya da
-- yok olunca yandaki sehrin kendi karesi de elden gidiyor, sahipsiz kalan sehir karesi yapay zekayi cokertiyor (olculdu). Her sehrin
-- karesi kendi sehrine baglanir; kurulumda, her el degistirmede ve her ulkenin tur basinda denetlenir. Iki bilgisayarda ayni sirayla calisir.
function D26.KareOnar()
	local n = 0;
	for i = 0, GameDefines.MAX_CIV_PLAYERS - 1 do
		local p = Players[i];
		if (p:IsAlive()) then
			for c in p:Cities() do
				local k, no = c:Plot(), c:GetID();
				if (k:GetOwner() ~= i) then k:SetOwner(i, no, true, true); n = n + 1; end
				if (k:GetCityPurchaseID() ~= no) then k:SetCityPurchaseID(no); end
			end
		end
	end
	return n;
end
GameEvents.CityCaptureComplete.Add(function() D26.KareOnar(); end);
Adim("kare", D26.KareOnar);

-- Sehir direnci: buyuk sehir zor duser, savas hattindaki tahkimli sehir daha da zor (iki taraf icin de).
Adim("direnc", function()
	local cephe = 0;
	for i in D26.Sirali() do
		local t = Teams[Players[i]:GetTeam()];
		for s in Players[i]:Cities() do
			local x, y, sicak = s:GetX(), s:GetY(), false;
			for dx = -3, 3 do for dy = -3, 3 do
				local k = Map.PlotXYWithRangeCheck(x, y, dx, dy, 3);
				local o = k and not k:IsWater() and k:GetOwner() or -1;
				if (o >= 0 and o ~= i and t:IsAtWar(Players[o]:GetTeam())) then sicak = true; end
			end end
			s:SetNumRealBuilding(G.BUILDING_D26_DIRENC, 2 + math.floor(s:GetPopulation() / 2) + (sicak and 8 or 0));
			if (sicak) then cephe = cephe + 1; end
		end
	end
	return cephe;
end);

Adim("iliski", function()
	local n = 0;
	for minor, l in pairs(D26_V.etki) do
		local m = D26.no[minor];
		if (m) then
			local sira = {};
			for kod, e in pairs(l) do if (D26.no[kod]) then sira[#sira + 1] = { D26.no[kod], e }; end end
			table.sort(sira, function(a, b) return a[1] < b[1]; end);
			for _, x in ipairs(sira) do
				if (not Teams[Players[m]:GetTeam()]:IsAtWar(Players[x[1]]:GetTeam())) then Players[m]:ChangeMinorCivFriendshipWithMajor(x[1], x[2]); n = n + 1; end
			end
		end
	end
	for _, d in ipairs(D26_V.dost) do
		local a, b = D26.no[d[1]], D26.no[d[2]];
		if (a and b and Yapay(a, b)) then Players[a]:DoForceDoF(b); n = n + 1; end
	end
	for _, d in ipairs(D26_V.kinama) do
		local a, b = D26.no[d[1]], D26.no[d[2]];
		if (a and b and Yapay(a, b)) then Players[a]:DoForceDenounce(b); n = n + 1; end
	end
	return n;
end);

Adim("sifirla", function()						-- kurulusun yan urunleri: bedava secim hakki, birikmis kultur
	for i, kod in D26.Sirali() do
		if (i < GameDefines.MAX_MAJOR_CIVS) then
			local p = Players[i];
			p:SetNumFreePolicies(0); p:SetNumFreeTechs(0); p:SetNumFreeTenets(0); p:SetNumFreeGreatPeople(0); p:SetJONSCulture(0);
			p:SetGold(D26_V.ulke[D26_V.tip[kod]].altin);
		end
	end
end);

Adim("denge", function() for i in D26.Sirali() do D26.Dengele(i); end end);

function D26.Kur()
	local veri = Modding.OpenSaveData();
	if (veri.GetValue("D26_KURULUM") == 1) then return "kayittan"; end
	local seh, ulk = 0, {};
	for i = 0, GameDefines.MAX_CIV_PLAYERS - 1 do local p = Players[i];
		if (p:IsEverAlive()) then seh = seh + p:GetNumCities(); ulk[#ulk + 1] = i .. (D26.kod[i] or "?") .. (p:GetCapitalCity() and "" or "-baskentsiz"); end
	end
	print("D26|dunya hazir|senaryo " .. tostring(PreGame.GetLoadWBScenario()) .. " harita " .. tostring(PreGame.GetMapScript()) .. " sehir " .. seh .. " tur " .. Game.GetGameTurn() .. "|" .. table.concat(ulk, " "));
	local rapor = {};
	for _, a in ipairs(ADIM) do
		print("D26|adim|" .. a[1]);
		local ok, h = pcall(a[2]);
		rapor[#rapor + 1] = a[1] .. (ok and (h and "=" .. tostring(h) or "") or "=HATA " .. tostring(h));
	end
	veri.SetValue("D26_KURULUM", 1);
	return table.concat(rapor, " ");
end

-- Ulkeler arasi kalici iliski: eksi puan yakinlik, arti puan dusmanlik (oyunun kendi olcusu). Yapay zekanin tutumuna eklenir.
local PUAN = {};
function D26.IliskiKur()
	local function Koy(a, b, p)
		local x, y = D26.no[a], D26.no[b];
		if (x and y) then PUAN[x * 100 + y] = (PUAN[x * 100 + y] or 0) + p; end
	end
	for a in pairs(NATO) do for b in pairs(NATO) do if (a ~= b) then Koy(a, b, -25); end end end
	for _, d in ipairs(D26_V.dost) do Koy(d[1], d[2], -60); Koy(d[2], d[1], -60); end
	for _, d in ipairs(D26_V.kinama) do Koy(d[1], d[2], 60); Koy(d[2], d[1], 30); end
	for _, d in ipairs(D26_V.mezhep) do Koy(d[1], d[2], d[3]); Koy(d[2], d[1], d[3]); end		-- mezhep gerilimi ve yakinligi
	for _, d in ipairs(D26_V.savas) do Koy(d[1], d[2], 80); Koy(d[2], d[1], 80); end
end
function D26.IliskiPuani(a, b) return PUAN[a * 100 + b] or 0; end

-- Sehirler ac kalmasin, ulkeler gercekteki toplumsal denge ve butceyle baslasin. Kurulusta ve ilk iki ayda bir kez daha
-- (oyun mutlulugu ve gelirleri ancak tur isledikten sonra tam hesaplar). Sonrasi oyuncunun ve yapay zekanin isidir.
local DENGE = { demokrasi = 14, otokrasi = 10, melez = 7, gecis = 2, teokrasi = 3, monarsi = 16 };
function D26.Dengele(i)
	local veri, p = Modding.OpenSaveData(), Players[i];
	local ad, tur = "D26_DENGE" .. i, Game.GetGameTurn();
	if (tur > 2 or not p:IsAlive() or p:GetNumCities() == 0) then return; end
	local son = veri.GetValue(ad);
	if (son ~= nil and tonumber(son) >= tur) then return; end
	veri.SetValue(ad, tur);
	local nufus = 0;
	for s in p:Cities() do
		nufus = nufus + s:GetPopulation();
		local f = math.floor(s:FoodDifference());
		if (D26_V.kitlik[s:GetX() .. "," .. s:GetY()]) then s:SetNumRealBuilding(G.BUILDING_D26_KITLIK, 2);		-- Sudan: savasin ortasinda gercek kitlik
		elseif (f < 1) then s:SetNumRealBuilding(G.BUILDING_D26_ITHALAT, s:GetNumRealBuilding(G.BUILDING_D26_ITHALAT) + 1 - f); end
	end
	local u = D26_V.ulke[D26_V.tip[D26.kod[i] or ""] or ""];
	local c = p:GetCapitalCity();
	if (not (u and c)) then return; end
	-- Huzur sehirlere nufusla orantili dagilir: sehir elden cikinca yuku de katkisi da birlikte gider.
	local fark = DENGE[u.rejim] - p:GetExcessHappiness();
	if (fark > 0) then
		local kalan = fark;
		for s in p:Cities() do
			local n = math.min(kalan, math.floor(fark * s:GetPopulation() / nufus));
			s:SetNumRealBuilding(G.BUILDING_D26_HUZUR, s:GetNumRealBuilding(G.BUILDING_D26_HUZUR) + n); kalan = kalan - n;
		end
		c:SetNumRealBuilding(G.BUILDING_D26_HUZUR, c:GetNumRealBuilding(G.BUILDING_D26_HUZUR) + kalan);
	elseif (fark < 0) then
		c:SetNumRealBuilding(G.BUILDING_D26_KRIZ, c:GetNumRealBuilding(G.BUILDING_D26_KRIZ) - fark);
	end
	-- Butce: baskentin geliri, birliklerin ve binalarin bakimi dusuldukten sonra gercekci fazlaya gelene kadar ayarlanir.
	local saray, altin = G.BUILDINGCLASS_PALACE, YieldTypes.YIELD_GOLD;
	local konan = tonumber(veri.GetValue("D26_BUTCE" .. i) or 0);
	local hedef = u.gelir + (D26.Ek and D26.Ek(i) or 0);
	for _ = 1, 4 do
		local once = p:CalculateGoldRate();
		if (math.abs(hedef - once) < 3) then break; end
		konan = math.max(-60, konan + math.floor((hedef - once) * 100 / math.max(100, c:GetBaseYieldRateModifier(altin))));
		c:SetBuildingYieldChange(saray, altin, konan);
	end
	veri.SetValue("D26_BUTCE" .. i, konan);
end

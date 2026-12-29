-- Dunya 2026: DENIZ (zararsiz gecis, Bogaz ve Montro, Danimarka bogazlari)
-- Savas gemileri barista herkesin suyundan gecer (PROMOTION_D26_DENIZ), ama orada kalamaz: ayni yabanci suda iki ay basi gorunen gemi en yakin acik suya cikarilir.
-- Bogaz tek su karesidir. Gecemeyecek gemi PROMOTION_D26_KAPALI_BOS tasir, motor onu kareye sokmaz; karenin sahibi kendi gemisini her zaman gecirir.
-- Suveys 1888'den beri savasta da barista da herkese acik. D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla.
D26 = D26 or {};

local BUYUK, HEPSI = GameDefines.MAX_MAJOR_CIVS, GameDefines.MAX_CIV_PLAYERS - 1;
local Sinirla, Bol, Zar, Ayakta, Savasta, Siyasi = D26.Sinirla, D26.Bol, D26.Zar, D26.Ayakta, D26.Savasta, D26.Siyasi;
local EN = 120;
local KIYIDAS = { TUR = true, RUS = true, UKR = true, GEO = true, ROU = true, BGR = true };
local KIYI_SIRA = { "TUR", "RUS", "UKR", "GEO", "ROU", "BGR" };
local IMZACI = { GBR = true, FRA = true, GRC = true, RUS = true, ROU = true, BGR = true, UKR = true };		-- Montro'yu imzalayanlar ve mirascilari
local ULKE_SINIRI, TOPLAM_SINIR, YAKIN = 3, 8, 12;		-- Karadeniz'e kiyisi olmayanlardan ayni anda iceride olabilecek gemi; kapida bekleyen sayilan uzaklik (kare)
local KARADENIZDE = 100;					-- W.dz'de "su sahibi" yerine: Karadeniz'de misafir
D26.BOGAZ_ULKE, D26.BOGAZ_TOPLAM = ULKE_SINIRI, TOPLAM_SINIR;

local function Kare(x, y) return y * EN + x; end
local function Gecit(ad) local g = D26_V.gecit[ad]; return Map.GetPlot(g[1], g[2]); end
function D26.GecitSahibi(ad) local q = Gecit(ad); return q and q:GetOwner() or -1; end
local function Sahip() return D26.GecitSahibi("BOS"); end

-- Karadeniz: Bogaz'dan kuzeye, Bogaz'a girmeden ulasilan butun su (harita degismez, bir kez hesaplanir)
local KARADENIZ;
local function Karadeniz(k)
	if (not KARADENIZ) then
		local b = D26_V.gecit.BOS;
		local bos = Kare(b[1], b[2]);
		KARADENIZ = {};
		local s, n = { { b[1] + 1, b[2] + 1 } }, 1;		-- tek numarali satirda kuzeydogu komsu
		if (Map.GetPlot(s[1][1], s[1][2]):IsWater()) then KARADENIZ[Kare(s[1][1], s[1][2])] = true; else s = {}; end
		while (s[n]) do
			for d = 0, 5 do
				local q = Map.PlotDirection(s[n][1], s[n][2], d);
				if (q and q:IsWater()) then
					local x, y = q:GetX(), q:GetY(); local j = Kare(x, y);
					if (j ~= bos and not KARADENIZ[j]) then KARADENIZ[j] = true; s[#s + 1] = { x, y }; end
				end
			end
			n = n + 1;
		end
	end
	return KARADENIZ[k] == true;
end
D26.KaradenizMi = function(x, y) return Karadeniz(Kare(x, y)); end

local function GemiTuru(u)						-- 1 su ustu, 2 ucak gemisi, 3 denizalti
	local t = u:GetUnitCombatType();
	return t == GameInfoTypes.UNITCOMBAT_CARRIER and 2 or t == GameInfoTypes.UNITCOMBAT_SUBMARINE and 3 or 1;
end
local function Gemiler()						-- butun savas gemileri, oyuncu ve kimlik sirasiyla
	local l = {};
	for i = 0, HEPSI do
		if (Players[i] and Players[i]:IsAlive()) then
			local b = #l;
			for u in Players[i]:Units() do
				if (u:GetDomainType() == DomainTypes.DOMAIN_SEA and u:IsCombatUnit()) then l[#l + 1] = { i = i, id = u:GetID(), u = u, x = u:GetX(), y = u:GetY(), k = Kare(u:GetX(), u:GetY()), tur = GemiTuru(u) }; end
			end
			for a = b + 2, #l do local g, n = l[a], a - 1; while (n > b and l[n].id > g.id) do l[n + 1] = l[n]; n = n - 1; end l[n + 1] = g; end
		end
	end
	return l;
end

---------------------------------------------------------------------
-- Kim gecebilir
---------------------------------------------------------------------
local function Nato(a, b) return D26.Uye("NATO", a) and D26.Uye("NATO", b); end
local function YanYana(a, b)						-- ayni savasta ayni taraf
	for j = 0, HEPSI do if (j ~= a and j ~= b and D26.kod[j] and Players[j]:IsAlive() and Savasta(a, j) and Savasta(b, j)) then return true; end end
	return false;
end
local function KiyidasSavasi(i)					-- Karadeniz'e kiyisi olan biriyle savasta mi
	for _, k in ipairs(KIYI_SIRA) do local j = D26.Kisi(k); if (j and j ~= i and Savasta(i, j)) then return true; end end
	return false;
end
function D26.BogazDost(s, i) return Nato(s, i) or D26.IliskiPuani(s, i) <= -40; end
-- W.bg: 1 Montro'nun kendisi, 2 kiyidas olmayan herkesten gelmemesi istenir (2022'den beri uygulanan), 3 dostlara ve NATO'ya her gemiyle acik, 4 Rusya'ya barista da kapali. 3 ve 4 antlasmayi bozar.
-- donus: gecer mi, neden (kota: sayi ve sure siniriyla)
function D26.BogazHakki(i, tur)
	local s, p = Sahip(), D26.W.bg;
	if (s < 0 or s == i) then return true, "own"; end
	if (Savasta(s, i)) then return false, "war"; end
	if (p == 3 and D26.BogazDost(s, i)) then return true, "open"; end
	if (p == 4 and D26.kod[i] == "RUS") then return false, "shut"; end
	if (s < BUYUK and Teams[Players[s]:GetTeam()]:GetAtWarCount(true) > 0 and not (Nato(s, i) or YanYana(s, i))) then return false, "ownwar"; end	-- madde 20: sahibi savastaysa karar onundur
	if (KIYIDAS[D26.kod[i]]) then
		if (KiyidasSavasi(i)) then return false, "belligerent"; end
		return true, "coast";
	end
	if (p == 2) then return false, "asked"; end
	if (KiyidasSavasi(i)) then return false, "belligerent"; end
	if (tur == 2) then return false, "carrier"; elseif (tur == 3) then return false, "submarine"; end
	return true, "quota";
end
-- Yabanci suda durabilir mi: savasta, sinirlari acikken, NATO ortaginin ya da dost sehir devletinin suyunda evet. Turkiye ile Yunanistan birbirine bu hakki tanimaz.
local TERS = { TUR = "GRC", GRC = "TUR" };
function D26.MisafirMi(i, su, k)
	if (su < 0 or su == i or i >= BUYUK or Savasta(i, su)) then return false; end
	for _, ad in ipairs({ "BOS", "SUE", "DAN" }) do local g = D26_V.gecit[ad]; if (k == Kare(g[1], g[2])) then return true; end end		-- gecitte kimse demir atamaz
	if (Teams[Players[su]:GetTeam()]:IsAllowsOpenBordersToTeam(Players[i]:GetTeam())) then return false; end
	if (Nato(i, su) and TERS[D26.kod[i]] ~= D26.kod[su]) then return false; end
	if (su >= BUYUK and Players[su]:GetMinorCivFriendshipWithMajor(i) >= 30) then return false; end
	return true;
end
-- En yakin bos ve serbest suya cikarir. Karadeniz'den cikarilan gemi Ege'ye birakilir, otekiler Bogaz'i kullanamaz.
local function Cikar(g, disari)
	local b = D26_V.gecit.BOS; local bos = Kare(b[1], b[2]);
	local gor, s, n = { [g.k] = true }, { { g.x, g.y } }, 1;
	while (s[n] and n < 4000) do
		for d = 0, 5 do
			local q = Map.PlotDirection(s[n][1], s[n][2], d);
			if (q and q:IsWater() and not q:IsCity()) then
				local x, y = q:GetX(), q:GetY(); local k = Kare(x, y);
				if (not gor[k] and (k ~= bos or disari)) then
					gor[k] = true; s[#s + 1] = { x, y };
					local su = q:GetOwner();
					if (k ~= bos and q:GetNumUnits() == 0 and not (disari and Karadeniz(k)) and (su < 0 or su == g.i or not D26.MisafirMi(g.i, su, k)) and not (su >= 0 and su ~= g.i and Savasta(g.i, su)) and q:GetFeatureType() ~= GameInfoTypes.FEATURE_ICE) then
						g.u:SetXY(x, y); g.x, g.y, g.k = x, y, k;
						return true;
					end
				end
			end
		end
		n = n + 1;
	end
	return false;
end

---------------------------------------------------------------------
-- Ay basi
---------------------------------------------------------------------
local function Terfi(u, tip, var) if (tip and u:IsHasPromotion(tip) ~= var) then u:SetHasPromotion(tip, var); end end
local function Anahtar(i, id) return i .. ":" .. id; end
local function BogazPolitikasi()					-- yapay zekanin elindeki Bogaz: savas surerken herkesten uzak durmasini ister, bitince antlasmaya doner
	local W, s = D26.W, Sahip();
	if (s < 0 or s >= BUYUK or not Ayakta(s) or Players[s]:IsHuman()) then return; end
	local r, u = D26.Kisi("RUS"), D26.Kisi("UKR");
	local savas = Savasta(r, u);
	local yeni = savas and 2 or 1;
	if (W.bb == 0 and W.bg ~= yeni) then W.bg = yeni; D26.OlayEkle(D26.OLAY.BOGAZ, s, yeni, 0); end
end
local function Istekler()						-- Washington ya da Moskova insan Ankara'dan bir sey ister
	local W, s = D26.W, Sahip();
	if (W.bt > 0) then
		W.bt = W.bt - 1;
		if (W.bt == 0 and W.bi > 0) then
			local a = W.bi - 1; W.bi, W.bt = 0, 12;
			if (s >= 0 and s < BUYUK) then if (D26.kod[a] == "USA") then D26.Kirginlik(s, 4); end D26.OlayEkle(D26.OLAY.BOGAZRICA, a, s, 3); end
		end
		return;
	end
	if (s < 0 or s >= BUYUK or not Ayakta(s) or not Players[s]:IsHuman()) then return; end
	for _, k in ipairs({ "RUS", "USA" }) do
		local a = D26.Kisi(k);
		if (a and a ~= s and not Players[a]:IsHuman() and D26.DunyaOlur(a, "BOGAZRICA", 1) and ((k == "USA" and (W.tir >= 50 or not Savasta(D26.Kisi("RUS"), D26.Kisi("UKR")))) or (k == "RUS" and W.bg ~= 2)) and Zar(8, "D26 bogaz istegi")) then
			D26.DunyaYap(a, "BOGAZRICA", 1); return;
		end
	end
end
function D26.DenizAy()
	local W, T = D26.W, GameInfoTypes;
	if (W.bb > 0) then W.bb = W.bb - 1; end
	BogazPolitikasi(); Istekler();
	local l, eski, kov = Gemiler(), {}, {};
	for _, d in ipairs(W.dz) do eski[Anahtar(d[1], d[2])] = d[3]; end
	W.dz = {};
	local s = Sahip();
	local ic, toplam = {}, 0;
	for _, g in ipairs(l) do
		local q = Map.GetPlot(g.x, g.y);
		local su = q:IsCity() and -1 or q:GetOwner();
		local yabanci = false;						-- Karadeniz'de kiyidas olmayan, savasmayan ve kapinin sahibince serbest birakilmamis donanma
		if (g.i < BUYUK and g.i ~= s and not KIYIDAS[D26.kod[g.i]] and Karadeniz(g.k) and not (s >= 0 and Savasta(s, g.i)) and not KiyidasSavasi(g.i)) then
			local _, neden = D26.BogazHakki(g.i, g.tur); yabanci = neden ~= "open";
		end
		local yer = yabanci and KARADENIZDE or (D26.MisafirMi(g.i, su, g.k) and su) or nil;
		if (yer and eski[Anahtar(g.i, g.id)] == yer and Cikar(g, yabanci)) then
			local a = g.i * 1000 + yer; if (not kov[a]) then kov[a] = 0; kov[#kov + 1] = a; end kov[a] = kov[a] + 1;
			yer, yabanci = nil, false;
		end
		if (yer) then W.dz[#W.dz + 1] = { g.i, g.id, yer }; end
		if (yabanci) then ic[g.i] = (ic[g.i] or 0) + 1; toplam = toplam + 1; end
		if (g.i < BUYUK) then Terfi(g.u, T.PROMOTION_D26_MISAFIR, yer ~= nil); end
	end
	for _, a in ipairs(kov) do D26.OlayEkle(D26.OLAY.GEMI, Bol(a, 1000), a % 1000, kov[a]); end
	W.bk = toplam;
	-- Bogaz: hakki olana acilir; kota isteyenlerden kapiya en yakin gemiler
	local hak, sira, b, dk = {}, {}, D26_V.gecit.BOS, D26.GecitSahibi("DAN");
	for n, g in ipairs(l) do
		local a = g.i * 10 + g.tur;
		if (hak[a] == nil) then local h, neden = D26.BogazHakki(g.i, g.tur); hak[a] = neden == "quota" and 2 or h and 1 or 0; end
		local h, izin = hak[a], false;
		if (h == 1) then izin = true;
		elseif (Karadeniz(g.k) and not KIYIDAS[D26.kod[g.i]]) then izin = not (s >= 0 and Savasta(s, g.i));		-- iceride kalan disari cikabilir
		elseif (h == 2) then local uzak = Map.PlotDistance(g.x, g.y, b[1], b[2]); if (uzak <= YAKIN) then sira[#sira + 1] = uzak * 10000 + n; end end
		g.izin = izin;
		Terfi(g.u, T.PROMOTION_D26_KAPALI_DAN, dk >= 0 and Savasta(dk, g.i));
	end
	table.sort(sira);
	for _, a in ipairs(sira) do
		local g = l[a % 10000];
		if (toplam < TOPLAM_SINIR and (ic[g.i] or 0) < ULKE_SINIRI) then g.izin = true; ic[g.i] = (ic[g.i] or 0) + 1; toplam = toplam + 1; end
	end
	for _, g in ipairs(l) do Terfi(g.u, T.PROMOTION_D26_KAPALI_BOS, not g.izin); end
end

---------------------------------------------------------------------
-- Kararlar
---------------------------------------------------------------------
local K, O = D26.KARARLAR, D26.OLAY;
function D26.BogazIstegi(i)						-- isteyen ulkenin istedigi kural
	local p = D26.W.bg;
	if (D26.kod[i] == "RUS") then return p >= 3 and 1 or 2; end
	return p == 2 and 1 or 3;
end
function D26.BogazKur(s, n)
	local W, r = D26.W, D26.Kisi("RUS");
	local eski = W.bg;
	W.bg = n;
	if (n >= 3 and eski <= 2) then						-- antlasmayi bozmak
		W.bb = 12; Siyasi(s, "kriz", 4); W.tir = Sinirla(W.tir + 10, 0, 100); D26.Kirginlik(s, -15);
		if (r and r ~= s and not Players[r]:IsHuman() and not D26.E.amb[r * 100 + s]) then D26.E.amb[r * 100 + s] = true; W.br = 1; D26.OlayEkle(O.AMBARGO, r, s, 1); end
	elseif (n <= 2 and eski >= 3) then
		W.bb = 6; W.tir = Sinirla(W.tir - 5, 0, 100); D26.Kirginlik(s, 6);
		if (W.br == 1 and r and not Players[r]:IsHuman() and D26.E.amb[r * 100 + s]) then D26.E.amb[r * 100 + s] = nil; D26.OlayEkle(O.AMBARGO, r, s, 0); end
		W.br = 0;
	else W.bb = 3; end
	D26.OlayEkle(O.BOGAZ, s, n, eski);
end
K.BOGAZ = { olur = function(i, n) local W = D26.W; return Sahip() == i and W.bg ~= n and (W.bb == 0 or (n <= 2 and W.bg <= 2)); end,
	bedel = function(i, n) return n <= 2 and D26.W.bg >= 3 and math.max(60, Bol(D26.Uretim(i), 5)) or 0; end,
	yap = function(i, n)
		local W = D26.W;
		local a = W.bi > 0 and W.bi - 1 or nil;
		local istenen = a and D26.BogazIstegi(a);
		D26.BogazKur(i, n);
		if (a and istenen == n) then
			W.bi, W.bt = 0, 12;
			if (D26.kod[a] == "USA") then D26.Kirginlik(i, -12); else W.tir = Sinirla(W.tir - 6, 0, 100); end
			D26.OlayEkle(O.BOGAZRICA, a, i, 1);
		end
	end };
function D26.BogazRicaSansi(i, s)
	local n, y = D26.BogazIstegi(i), D26.IliskiPuani(s, i);
	if (n == 3) then return Sinirla(2 - Bol(y, 8), 0, 25); elseif (D26.kod[i] == "RUS") then return Sinirla((n == 1 and 60 or 45) - Bol(y, 3), 5, 90); end
	return Sinirla((Savasta(D26.Kisi("RUS"), D26.Kisi("UKR")) and 12 or 60) - Bol(y, 4), 3, 90);
end
K.BOGAZRICA = { olur = function(i)
		local W, s = D26.W, Sahip();
		return (D26.kod[i] == "USA" or D26.kod[i] == "RUS") and s >= 0 and s < BUYUK and s ~= i and not Savasta(s, i) and W.bt == 0 and W.bg ~= D26.BogazIstegi(i) and (D26.kod[i] ~= "USA" or W.bg ~= 3);
	end, bedel = function() return 80; end,
	yap = function(i)
		local W, s = D26.W, Sahip();
		if (Players[s]:IsHuman()) then W.bi, W.bt = i + 1, 4; D26.OlayEkle(O.BOGAZRICA, i, s, 2); return; end
		W.bt = 9;
		if (Zar(D26.BogazRicaSansi(i, s), "D26 bogaz ricasi")) then D26.BogazKur(s, D26.BogazIstegi(i)); W.bb = 9; D26.OlayEkle(O.BOGAZRICA, i, s, 1); else D26.OlayEkle(O.BOGAZRICA, i, s, 0); end
	end };

-- Antlasmayi bozanla imzacilarin arasi acilir
function D26.DenizPuani(a, b)
	local W = D26.W;
	if (W.bg < 3) then return 0; end
	local s = Sahip();
	local k = (s == a and D26.kod[b]) or (s == b and D26.kod[a]) or nil;
	if (k == nil) then return 0; end
	return k == "RUS" and (W.bg == 4 and 50 or 30) or (IMZACI[k] and not (W.bg == 4 and k == "UKR")) and 8 or 0;
end

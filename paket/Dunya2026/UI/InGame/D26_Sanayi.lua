-- Dunya 2026: SIRKETLER (dron ve fuze ureticileri, yapay zeka laboratuvarlari)
-- Her ucuz silahin arkasinda bir baskent var. Siparis veren ucuza ordu kurar ama yedek parcaya bagimli olur: satici muslugu kapatinca o silahlarin gucu duser.
-- Kendi dron hattini kuran kimseye muhtac kalmaz. Laboratuvarin ogretisi ordu, bilim ve toplum arasinda bir secimdir.
-- D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla; rastgelelik yalniz Game.Rand.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local Sinirla, Bol, Zar, Ayakta, Savasta, Siyasi, Kat = D26.Sinirla, D26.Bol, D26.Zar, D26.Ayakta, D26.Savasta, D26.Siyasi, D26.Kat;
D26.SIRKET = {
	{ ad = "Baykar", ev = { "TUR" }, bedel = 220 },
	{ ad = "Anduril", ev = { "USA" }, bedel = 260 },
	{ ad = "Helsing", ev = { "DEU" }, bedel = 180 },
	{ ad = "Elbit and Rafael", ev = { "ISR" }, bedel = 240 },
	{ ad = "The Shahed line", ev = { "IRN", "RUS" }, bedel = 110 },
};
local EVLER = { TUR = 1, USA = 2, DEU = 3, ISR = 4, IRN = 5, RUS = 5 };
D26.SIRKET_EV = EVLER;
local SATIS = { TUR = 1, USA = 2, DEU = 2, ISR = 1, IRN = 1, RUS = 1 };			-- 1 dusman olmayan herkese, 2 yalniz muttefiklere, 3 kimseye
local HATLI = { TUR = true, USA = true, DEU = true, ISR = true, IRN = true, RUS = true, UKR = true };	-- seri uretimi bugun calisanlar
D26.LAB = { USA = "Anthropic, OpenAI, Google and xAI", GBR = "Google DeepMind in London", FRA = "Mistral AI", ISR = "The labs around Tel Aviv", ARE = "G42 and the Falcon team", SAU = "Humain" };
local TESLIM_AY, HAT_AY, DRON_SINIR = 3, 12, 6;

local function Ayri(a, b) return D26.IliskiPuani(a, b); end
function D26.Satar(h, i)						-- h, i'ye silah verir mi
	if (h == nil or h == i or not Ayakta(h) or Savasta(h, i) or D26.E.amb[h * 100 + i]) then return false; end
	local w, p = D26.W.p[h], Ayri(h, i);
	if (EVLER[D26.kod[h]] == 5 and (D26.kod[i] == "ISR" or D26.kod[i] == "UKR" or D26.kod[i] == "USA")) then return false; end
	if (D26.kod[h] == "USA" and D26.W.p[i].kc > 0) then return false; end			-- CAATSA
	if (w.ih == 3) then return false; end
	if (w.ih == 2) then return p <= -20 or D26.Hami(i) == h or (D26.Uye("NATO", h) and D26.Uye("NATO", i) and p < 25); end
	return p < (EVLER[D26.kod[h]] == 5 and 15 or 45);			-- Tahran ve Moskova dron hattini yalniz kendine yakin olana acar
end
function D26.Satici(n, i)						-- n sirketinden i'ye satacak baskent
	for _, k in ipairs(D26.SIRKET[n].ev) do local h = D26.Kisi(k); if (h and h ~= i and D26.Satar(h, i)) then return h; end end
	return nil;
end
function D26.SanayiHalk(i) local w = D26.W.p[i]; return w.lb == 2 and 2 or w.lb == 1 and -2 or 0; end
function D26.LabVar(i)							-- kendi buyuk modelini egitebilen ulke
	if (D26.LAB[D26.kod[i]]) then return true; end
	local t = GameInfoTypes.TECH_D26_YZ;
	return t ~= nil and Teams[Players[i]:GetTeam()]:IsHasTech(t) and D26.CipErisimi(i) > 0;
end

---------------------------------------------------------------------
-- Kurulus ve gorunmez binalar
---------------------------------------------------------------------
function D26.SanayiKur()
	for i = 0, BUYUK - 1 do
		local w, k = D26.W.p[i], D26.kod[i];
		if (w) then
			w.ih = SATIS[k] or 0; w.ht = HATLI[k] and 100 or 0;
			w.lb = D26.LAB[k] and (k == "USA" and 3 or 2) or 0;
		end
	end
end
local function Koy(c, tip, n) if (tip and c:GetNumRealBuilding(tip) ~= n) then c:SetNumRealBuilding(tip, n); end end
function D26.SanayiBina()
	local G = GameInfoTypes;
	for i = 0, BUYUK - 1 do
		local w = D26.W.p[i];
		if (w and Ayakta(i)) then
			local bas = Players[i]:GetCapitalCity();
			for c in Players[i]:Cities() do
				local b = bas and c:GetID() == bas:GetID();
				Koy(c, G.BUILDING_D26_HAT, w.ht == 100 and (b or (G.BUILDING_D26_SAVUNMA and c:GetNumRealBuilding(G.BUILDING_D26_SAVUNMA) > 0)) and 1 or 0);
				for n, tip in ipairs({ "BUILDING_D26_LAB_EMIR", "BUILDING_D26_LAB_SINIR", "BUILDING_D26_LAB_PIYASA" }) do Koy(c, G[tip], b and w.lb == n and 1 or 0); end
			end
		end
	end
end
local function TerfiSil(i, ad) local t = GameInfoTypes[ad]; if (t) then for u in Players[i]:Units() do if (u:IsHasPromotion(t)) then u:SetHasPromotion(t, false); end end end end

---------------------------------------------------------------------
-- Teslimat, bagimlilik, kesinti
---------------------------------------------------------------------
local function Rihtim(i)						-- kiyi sehrinin yaninda bos su karesi (dolu kareye inen gemi oyuncunun sirasini kilitler)
	for c in Players[i]:Cities() do
		if (c:IsCoastal(10)) then for d = 0, 5 do local q = Map.PlotDirection(c:GetX(), c:GetY(), d); if (q and q:IsWater() and not q:IsCity() and q:GetNumUnits() == 0 and q:GetOwner() == i) then return q; end end end
	end
	return nil;
end
local function Ver(i, tipler)						-- donus: gelen birlik sayisi
	local p, n = Players[i], 0;
	local c = p:GetCapitalCity();
	for _, x in ipairs(tipler) do
		local yer, tip = c, GameInfoTypes[x[1]];
		if (x[2] == 1) then yer = Rihtim(i); if (not yer) then yer = c; tip = x[3] and GameInfoTypes[x[3]]; end end		-- deniz araci kiyi sehrine iner; kiyisi olmayana yerine baskasi
		if (yer and tip and p:InitUnit(tip, yer:GetX(), yer:GetY())) then n = n + 1; end
	end
	return n;
end
local URUN;
local function Urunler(n)						-- n sirketinin teslim ettigi birlik tipleri
	if (not URUN) then
		URUN = {};
		for k, l in ipairs(D26_V.siparis) do URUN[k] = {}; for _, x in ipairs(l) do for _, ad in ipairs({ x[1], x[3] }) do if (GameInfoTypes[ad]) then URUN[k][GameInfoTypes[ad]] = true; end end end end
	end
	return URUN[n] or {};
end
function D26.DronSayisi(i)
	local n = 0;
	for u in Players[i]:Units() do local t = u:GetUnitType(); for k = 1, #D26.SIRKET do if (Urunler(k)[t]) then n = n + 1; break; end end end
	return n;
end
local function Yedek(i, kesik)						-- yedek parcasi kesilen silahlar
	local w, t = D26.W.p[i], GameInfoTypes.PROMOTION_D26_YEDEK;
	if (not t or w.tb == 0) then return; end
	local l = Urunler(w.tb);
	for u in Players[i]:Units() do if (l[u:GetUnitType()] and u:IsHasPromotion(t) ~= kesik) then u:SetHasPromotion(t, kesik); end end
end
function D26.SanayiAy()
	local W, O, tur = D26.W, D26.OLAY, D26.S.tur;
	local kalan = {};
	for _, s in ipairs(W.sp) do
		local i, n = s[1], s[2];
		s[3] = s[3] - 1;
		if (not Ayakta(i)) then
		elseif (s[3] > 0) then kalan[#kalan + 1] = s;
		elseif (not D26.Satici(n, i)) then Players[i]:ChangeGold(Bol(D26.SIRKET[n].bedel, 2)); D26.OlayEkle(O.TESLIM, i, n, 0);
		else D26.OlayEkle(O.TESLIM, i, n, Ver(i, D26_V.siparis[n])); end
	end
	W.sp = kalan;
	for i = 0, BUYUK - 1 do
		local w = W.p[i];
		if (w and Ayakta(i)) then
			if (w.tb > 0) then
				if (tur % 2 == 0) then w.tn = math.max(0, w.tn - 1); end
				local kesik = D26.Satici(w.tb, i) == nil;
				if (kesik and w.ky == 0) then w.ky = 1; Yedek(i, true); D26.OlayEkle(O.IHRACAT, i, w.tb, 0);
				elseif (not kesik and w.ky == 1) then w.ky = 0; Yedek(i, false); D26.OlayEkle(O.IHRACAT, i, w.tb, 1); end
				if (w.tn == 0 and w.ky == 0) then w.tb = 0; end
			end
			if (w.ht > 0 and w.ht < 100) then
				w.ht = w.ht + 1;
				if (w.ht > HAT_AY) then w.ht = 100; Kat(i, "oz", 6); D26.OlayEkle(O.HAT, i, 1); end
			end
			if (w.lk > 0) then w.lk = w.lk - 1; end
			-- Her emre uyan makine savasta bir gun yanlis hedefi secer
			if (w.lb == 1 and Teams[Players[i]:GetTeam()]:GetAtWarCount(true) > 0 and Zar(3, "D26 yapay zeka hatasi")) then
				Siyasi(i, "m", -4); Siyasi(i, "d", 3); w.kt = math.min(100, w.kt + 3); D26.OlayEkle(O.LABKAZA, i, 0);
			elseif (w.lb == 3 and tur % 4 == 0) then D26.E.p[i].is = math.min(100, D26.E.p[i].is + 1); end
			-- Savastaki uretici kendi hattindan cephesine yollar
			if (w.ht == 100 and not Players[i]:IsHuman() and tur % 3 == i % 3 and Teams[Players[i]:GetTeam()]:GetAtWarCount(true) > 0 and Players[i]:GetGold() > 250) then
				local l = D26_V.hat[D26.kod[i]];
				if (l and D26.DronSayisi(i) < DRON_SINIR and Ver(i, { { l[1] }, { l[1] } }) > 0) then Players[i]:ChangeGold(-60); end
			end
		end
	end
	D26.SanayiBina();
end
-- Silah satan ile alan yakinlasir, muslugu kapatan arayi acar
function D26.SanayiPuani(a, b)
	local function P(h, i) local w, n = D26.W.p[i], EVLER[D26.kod[h] or ""]; if (not w or not n or w.tb ~= n) then return 0; end return w.ky == 1 and 12 or -Bol(w.tn, 6); end
	return P(a, b) + P(b, a);
end

---------------------------------------------------------------------
-- Kararlar
---------------------------------------------------------------------
local K, O = D26.KARARLAR, D26.OLAY;
K.SIPARIS = { olur = function(i, n)
		local w = D26.W.p[i];
		if (n == 6) then return w.ht == 0 and D26.S.p[i].k >= 40; end
		if (not D26.SIRKET[n] or EVLER[D26.kod[i]] == n or not Players[i]:GetCapitalCity()) then return false; end
		for _, s in ipairs(D26.W.sp) do if (s[1] == i) then return false; end end		-- ayni anda tek siparis
		return D26.Satici(n, i) ~= nil;
	end,
	bedel = function(i, n) return n == 6 and math.max(300, D26.Uretim(i)) or D26.SIRKET[n].bedel; end,
	yap = function(i, n)
		local W, w = D26.W, D26.W.p[i];
		if (n == 6) then w.ht = 1; D26.OlayEkle(O.HAT, i, 0); return; end
		local h = D26.Satici(n, i);
		W.sp[#W.sp + 1] = { i, n, TESLIM_AY };
		if (w.tb ~= n) then if (w.ky == 1) then Yedek(i, false); w.ky = 0; end w.tb, w.tn = n, 0; end
		w.tn = math.min(100, w.tn + 30); Kat(i, "oz", -2);
		Players[h]:ChangeGold(Bol(D26.SIRKET[n].bedel * 6, 10));
		if (n == 5) then D26.Kirginlik(i, 9); elseif (n == 2) then D26.Kirginlik(i, -4); end
		D26.OlayEkle(O.SIPARIS, i, n, h);
	end };
K.IHRACAT = { olur = function(i, n) return EVLER[D26.kod[i]] ~= nil and D26.W.p[i].ih ~= n; end,
	yap = function(i, n) D26.W.p[i].ih = n; D26.OlayEkle(O.IHRACAT, i, EVLER[D26.kod[i]], 10 + n); end };
K.LAB = { olur = function(i, n) local w = D26.W.p[i]; return w.lk == 0 and w.lb ~= n and D26.LabVar(i); end, bedel = function(i, n) return n == 3 and 0 or math.max(60, Bol(D26.Uretim(i), 6)); end,
	yap = function(i, n)
		local w = D26.W.p[i];
		local once = w.lb;
		w.lb, w.lk = n, 6;
		if (once == 1) then TerfiSil(i, "PROMOTION_D26_YZ"); end
		if (n == 1) then Siyasi(i, "o", 3); Siyasi(i, "d", 3); elseif (n == 2) then Siyasi(i, "m", 2); Siyasi(i, "o", -2); end
		D26.SanayiBina(); D26.OlayEkle(O.LAB, i, n, once);
	end };

function D26.SanayiYapayZeka(i)
	local w, u, k, p = D26.W.p[i], D26.S.p[i], D26.kod[i], Players[i];
	if ((D26.S.tur + 2 * i) % 6 ~= 0) then return; end
	local altin, sv = p:GetGold(), Teams[p:GetTeam()]:GetAtWarCount(true) - u.sv;
	if (w.lb ~= 0 and w.lb ~= 1 and sv > 0 and k ~= "FRA" and altin > 300 and Zar(30, "D26 ogreti")) then D26.DunyaYap(i, "LAB", 1); return;
	elseif (w.lb == 1 and sv <= 0 and Zar(25, "D26 ogreti")) then D26.DunyaYap(i, "LAB", (k == "USA" and u.iktidar == 1) and 3 or 2); return; end
	if (w.ht == 0 and altin > 3 * D26.DunyaBedel(i, "SIPARIS", 6) and Zar(12, "D26 kendi hatti")) then D26.DunyaYap(i, "SIPARIS", 6); return; end
	if (altin > 700 and w.ht ~= 100 and (sv > 0 or Zar(20, "D26 siparis")) and D26.DronSayisi(i) < 4) then
		local en, n = 0, nil;
		for s = 1, #D26.SIRKET do
			if (D26.DunyaOlur(i, "SIPARIS", s) and not (s == 5 and D26.Uye("NATO", i))) then
				local h = D26.Satici(s, i);
				local puan = 200 - D26.IliskiPuani(i, h);
				if (puan > en) then en, n = puan, s; end
			end
		end
		if (n) then D26.DunyaYap(i, "SIPARIS", n); end
	end
end

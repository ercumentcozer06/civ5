-- Dunya 2026: EKONOMI VE TICARET KURALLARI (borc, faiz, enflasyon, kur, rezerv, IMF, iflas, ticaret yollari, bogazlar, ambargo)
-- D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla; rastgelelik yalniz Game.Rand.
-- Oranlar baz puandir (100 = yuzde 1). Altin gercek degerdir: aylik GSYH = 4 x ulkenin aylik geliri.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local AFRIKA = { WAF = true, ETH = true, EGY = true, LBY = true, LNA = true, SDN = true, TUN = true, DZA = true, MAR = true };
local EURO = { "DEU", "FRA", "ITA", "ESP", "AUT", "GRC" };
local YAPTIRIM = { USA = 3, GBR = 1, DEU = 1, FRA = 1, ITA = 1, ESP = 1, POL = 1 };	-- ambargosunun mali agirligi
local IMFSIZ = { RUS = true, IRN = true, SYR = true, USA = true };
D26.EKO_EYLEM = { INDIR2 = 1, INDIR = 2, ARTIR = 3, ARTIR2 = 4, BAGIMSIZ = 5, DALGALI = 6, YONETILEN = 7, SABIT = 8, SERMAYE = 9, SIKI = 10, DENGELI = 11, GEVSEK = 12, FINANSMAN = 13, IFLAS = 14, BORCLAN = 15, ODE = 16, AMBARGO = 17, IMF = 39, F35 = 40, F35_ONAY = 41, F35_BLOK = 63, TURAN = 85 };	-- 86..88 fonun teklifi (D26_Fon)
D26.E = nil;

-- Kayit erisimi olmazsa oyun surer, deger bellekte tutulur
local BELLEK = {};
local function Al(k) local ok, v = pcall(function() return Modding.OpenSaveData().GetValue(k); end); return ok and v or BELLEK[k]; end
local function Koy(k, v) BELLEK[k] = v; pcall(function() Modding.OpenSaveData().SetValue(k, v); end); end

D26.Al, D26.Koy = Al, Koy;
local function Sinirla(x, alt, ust) if (x < alt) then return alt; elseif (x > ust) then return ust; end return x; end
local function Bol(a, b) return math.floor(a / b); end
local function Veri(i) return D26_V.eko[D26.kod[i]]; end			-- 1 gsyh 2 borc% 3 faiz 4 borc maliyeti 5 enflasyon 6 rezerv ayi x10 7 doviz borcu% 8 acik 9 kur rejimi 10 kontrol 11 esik 12 capa 13 egilim
local function Gelir(i) return D26_V.ulke[D26_V.tip[D26.kod[i]]].gelir; end
local function Gelismis(v) return v[11] >= 75; end

---------------------------------------------------------------------
-- Durum
---------------------------------------------------------------------
-- gd: uretim endeksi (100000 = bugun), borc, pf: politika faizi, ef: borcun ortalama faizi, en: enflasyon, cap: beklenti, kur: 1 dolarin fiyati (100000 = bugun),
-- rez: rezerv, kr: rejim, sk: sermaye kontrolu, du: 0 kemer sikma 1 dengeli 2 genisleme, oto: merkez bankasi bagimsiz, af: 1 para basarak finansman, bas: basilan para baskisi,
-- imf, tem: kalan ay, al: alisilan arz kaybi, sok: arz soku, pk: eksik petrol birimi, by: buyume, sp: risk primi, fa: 10 yillik faiz, tic, tic0: ticaret geliri x10, fz0: ilk faiz gideri,
-- yp0: ilk yaptirim agirligi, ek: butceye islenen degisim, cek: baskent, son, sira: son karar, bek: son karardan beri kapali piyasa ayi, ta: tahil kaybi, fp: F-35 programinda mi, fi: ilerleme (100 = uretebilir), fb: ABD engelledi mi, sd, sm, sb: fonun saldirisi (D26_Fon)
local ALANLAR = { "gd", "borc", "pf", "ef", "en", "cap", "kur", "rez", "kr", "sk", "du", "oto", "af", "bas", "imf", "tem", "al", "sok", "pk", "by", "sp", "fa", "tic", "tic0", "fz0", "yp0", "ek", "cek", "son", "sira", "bek", "ta", "fp", "fi", "fb", "os", "is", "ca", "ag", "sd", "sm", "sb" };

function D26.Uretim(i) return math.max(1, Bol(4 * Gelir(i) * Bol(D26.E.p[i].gd, 100), 1000)); end	-- aylik GSYH, altin
local Uretim = D26.Uretim;
D26.Uretim = Uretim;
function D26.BorcOrani(i) return Bol(D26.E.p[i].borc * 100, 12 * Uretim(i)); end
function D26.FaizGideri(i) local e = D26.E.p[i]; return Bol(Bol(e.borc * e.ef, 1000), 120); end
function D26.RezervAyi(i) return Bol(D26.E.p[i].rez * 40, Uretim(i)); end			-- ithalat ayi x10 (ithalat = GSYH'nin dortte biri)

function D26.EkoYeni()
	local E = { petrol = 1000, tahil = 1000, hasar = 70, fon = 6, tu = 0, tp = { 0, 0, 0, 0 }, p = {}, amb = {}, ac = {} };	-- tu: Turan 0 yok 1 surec 2 birlik, tp: uyelerin yakinligi
	D26.E = E;
	for i = 0, BUYUK - 1 do
		local v = D26.kod[i] and Players[i]:IsEverAlive() and Veri(i);
		if (v) then
			local g = 4 * Gelir(i);
			E.p[i] = { gd = 100000, borc = Bol(v[2] * 12 * g, 100), pf = v[3], ef = v[4], en = v[5], cap = Bol(v[5] + v[12], 2), kur = 100000, rez = Bol(v[6] * g, 40), kr = v[9], sk = v[10], du = 1, oto = 1, af = 0, bas = 0,
				imf = 0, tem = 0, al = 0, sok = 0, pk = 0, by = v[13], sp = 0, fa = v[3], tic = 0, tic0 = -1, fz0 = 0, yp0 = 0, ek = 0, cek = -1, son = 0, sira = 0, bek = 0, ta = 0, fp = D26_V.f35[D26.kod[i]] and 1 or 0, fi = D26_V.f35[D26.kod[i]] or 0, fb = 0, os = 0, is = 0, ca = 1, ag = 0, sd = 0, sm = 0, sb = 0 };
			E.p[i].fz0 = D26.FaizGideri(i);
		end
	end
	for _, a in ipairs(D26_V.ambargo) do if (D26.no[a[1]] and D26.no[a[2]]) then E.amb[D26.no[a[1]] * 100 + D26.no[a[2]]] = true; end end
	for i = 0, BUYUK - 1 do if (E.p[i]) then E.p[i].yp0 = D26.YaptirimYuku(i); end end
	D26.Akislar();
	for i = 0, BUYUK - 1 do local e = E.p[i]; if (e) then e.tic0 = e.tic; e.al = e.kayip or 0; local u = D26.S.p[i]; e.sp, e.fa = D26.RiskPrimi(i, u.kriz, u.k); end end
	E.hur = D26.BogazAcikligi("HUR");
	D26.GelecekKur();
	return E;
end

function D26.EkoYaz()
	local E, t = D26.E, {};
	t[1] = "D26e1"; t[2] = table.concat({ E.petrol, E.tahil, E.hasar, E.hur, E.arz0P, E.arz0T, E.tu, E.tp[1], E.tp[2], E.tp[3], E.tp[4], E.gi, E.agi, E.fon }, ",");
	for i = 0, BUYUK - 1 do
		local e = E.p[i];
		if (e) then local s = "P" .. i; for _, a in ipairs(ALANLAR) do s = s .. "," .. e[a]; end t[#t + 1] = s; end
	end
	local l = {};
	for k in pairs(E.amb) do l[#l + 1] = k; end
	table.sort(l);
	t[#t + 1] = "M," .. table.concat(l, ",");
	return table.concat(t, "|");
end

function D26.EkoOku(yazi)
	if (type(yazi) ~= "string" or string.sub(yazi, 1, 6) ~= "D26e1|") then return nil; end
	local E, n = { p = {}, amb = {}, ac = {} }, 0;
	for parca in string.gmatch(yazi, "[^|]+") do
		n = n + 1;
		local d = {};
		for x in string.gmatch(parca .. ",", "([^,]*),") do d[#d + 1] = x; end
		if (n == 2) then E.petrol, E.tahil, E.hasar, E.hur, E.arz0P, E.arz0T = tonumber(d[1]), tonumber(d[2]), tonumber(d[3]), tonumber(d[4]), tonumber(d[5]), tonumber(d[6]); E.tu = tonumber(d[7]); E.tp = { tonumber(d[8]), tonumber(d[9]), tonumber(d[10]), tonumber(d[11]) }; E.gi, E.agi = tonumber(d[12]) or 0, tonumber(d[13]) or -1; E.fon = tonumber(d[14]) or 6;
		elseif (string.sub(parca, 1, 1) == "P") then
			local e = {};
			for j, a in ipairs(ALANLAR) do e[a] = tonumber(d[j + 1]) or 0; end
			E.p[tonumber(string.sub(d[1], 2))] = e;
		elseif (string.sub(parca, 1, 1) == "M") then for j = 2, #d do if (d[j] ~= "") then E.amb[tonumber(d[j])] = true; end end end
	end
	return E;
end

function D26.EkoKaydet() Koy("D26_EKO", D26.EkoYaz()); end
function D26.EkoYukle()
	D26.E = D26.EkoOku(Al("D26_EKO"));
	if (D26.E) then D26.Akislar(true); else D26.EkoYeni(); end
end

---------------------------------------------------------------------
-- Ticaret: her akisin acikligi (yuzde) savas, ambargo, bogaz, transit ulke ve yoldaki dusman donanmasindan dogar
---------------------------------------------------------------------
local function Savasta(a, b) return a and b and a ~= b and Teams[Players[a]:GetTeam()]:IsAtWar(Players[b]:GetTeam()); end
local function Ambargo(a, b) return a and b and (D26.E.amb[a * 100 + b] or D26.E.amb[b * 100 + a]) or false; end
D26.AmbargoVar = Ambargo;
function D26.YaptirimYuku(i)
	local n = 0;
	for kod, w in pairs(YAPTIRIM) do local j = D26.no[kod]; if (j and j ~= i and D26.E.amb[j * 100 + i] and Players[j]:IsAlive()) then n = n + w; end end
	return n;
end
local function Sahip(kare) local q = Map.GetPlotByIndex(kare); return q and q:GetOwner() or -1; end	-- Bogaz ve Suveys su karesidir; kiyidaki sehir el degistirince kare de degistirir

-- Bogazin bugunku gecirgenligi; a, b: akisin iki ucu
function D26.BogazAcikligi(ad, a, b)
	local no = D26.no;
	if (ad == "BOS" or ad == "SUE") then
		local s = Sahip(D26_V.bogaz[ad]);
		if (D26.kod[s] and (Savasta(s, a) or Savasta(s, b))) then return ad == "BOS" and 0 or 55; end		-- Suveys kapaninca Umit Burnu dolasilir: pahali ama mumkun
		return 100;
	elseif (ad == "HUR" and D26.W and D26.W.mn > 0) then					-- mayin herkese ayni: aciklik kalan guvenli gecitle carpilir
		local mn = D26.W.mn;
		D26.W.mn = 0; local x = D26.BogazAcikligi(ad, a, b); D26.W.mn = mn;
		return math.max(5, Bol(x * (100 - mn), 100));
	elseif (ad == "HUR") then
		local i = no.IRN;
		if (not i or not Players[i]:IsAlive()) then return 100; end
		if (a == i or b == i) then return Savasta(i, no.USA) and 45 or 100; end						-- ABD ablukasi
		for _, k in ipairs({ "SAU", "ARE", "QAT", "KWT", "OMN" }) do if (Savasta(i, no[k])) then return 20; end end
		return (Savasta(i, no.USA) or Savasta(i, no.ISR)) and 75 or 100;
	elseif (ad == "BAB") then
		local h = no.HUT;
		if (not h or not Players[h]:IsAlive() or a == no.RUS or a == no.IRN) then return 100; end
		return (Savasta(h, no.USA) or Savasta(h, no.ISR) or Savasta(h, no.SAU)) and 60 or 100;
	end
	for _, k in ipairs(ad == "DAN" and { "DNK" } or { "GBR", "ESP" }) do if (Savasta(no[k], a) or Savasta(no[k], b)) then return 0; end end
	return 100;
end

-- Yol uzerinde iki uctan biriyle savasan bir ulkenin savas gemisi (karada birligi) varsa tasima yariya iner
local function YolKesik(f, a, b)
	local deniz = (f[5] == "D" or f[5] == "G");
	for _, k in ipairs(D26_V.yol[f[6]]) do
		local q = Map.GetPlotByIndex(k);
		if (q and q:GetNumUnits() > 0) then
			for n = 0, q:GetNumUnits() - 1 do
				local u = q:GetUnit(n);
				local o = u and u:GetOwner();
				if (o and D26.kod[o] and u:IsCombatUnit() and (Savasta(o, a) or Savasta(o, b)) and (u:GetDomainType() == DomainTypes.DOMAIN_SEA) == deniz) then return true; end
			end
		end
	end
	return false;
end

local function Savasiyor(i) return i and Teams[Players[i]:GetTeam()]:GetAtWarCount(true) > 0; end
function D26.AkisDurumu(f)						-- donus: yuzde, neden
	local a, b = D26.no[f[1]], D26.no[f[2]];
	if ((f[1] ~= "ASYA" and not (a and Players[a]:IsAlive())) or (f[2] ~= "ASYA" and not (b and Players[b]:IsAlive()))) then return 0, "gone"; end
	if (Savasta(a, b)) then return 0, "war"; end
	if (f[3] ~= "AID" and Ambargo(a, b)) then return 0, "embargo"; end
	for _, k in ipairs(f[8]) do
		local t = D26.no[k];
		if (t and Players[t]:IsAlive() and t ~= a and t ~= b and (Savasta(t, a) or Savasta(t, b))) then return 0, "transit"; end
		if (t and t < BUYUK and (D26.E.amb[t * 100 + (a or 99)] or D26.E.amb[t * 100 + (b or 99)])) then return 0, "transit"; end
	end
	local n, neden = 100, nil;
	for _, k in ipairs(f[7]) do local x = D26.BogazAcikligi(k, a, b); if (x < 100) then n = Bol(n * x, 100); neden = k; end end
	if (f[1] == "QAT" and f[3] == "GAS") then n = Bol(n * (100 - D26.E.hasar), 100); neden = neden or "damage"; end
	if (n > 0 and (Savasiyor(a) or Savasiyor(b)) and YolKesik(f, a, b)) then n = Bol(n, 2); neden = "raid"; end
	return n, neden;
end

function D26.Akislar(yukleme)					-- yukleme: yalniz yol durumu yeniden kurulur, kayittaki gelir aynen kalir
	local E, no = D26.E, D26.no;
	local ham, top = { OIL = 0, GRAIN = 0 }, { OIL = 0, GRAIN = 0 };
	local ene, ene0, pet, pet0, tah, tah0 = {}, {}, {}, {}, {}, {};
	local sue, sue0 = 0, 0;
	for i = 0, BUYUK - 1 do if (E.p[i]) then if (not yukleme) then E.p[i].tic = 0; end ene[i], ene0[i], pet[i], pet0[i], tah[i], tah0[i] = 0, 0, 0, 0, 0, 0; end end
	for n, f in ipairs(D26_V.akis) do
		local y, neden = D26.AkisDurumu(f);
		E.ac[n] = { y, neden };
		local a, b, mal, usd = no[f[1]], no[f[2]], f[3], f[4];
		y = Bol(y * D26.AkisCarpani(f), 100);								-- kota, kaya petrolu, yardim karari: yol acik olsa da musluk kisilir
		if (ham[mal]) then ham[mal] = ham[mal] + Bol(usd * y, 100); top[mal] = top[mal] + usd; end
		for _, k in ipairs(f[7]) do if (k == "SUE") then sue = sue + Bol(usd * y, 100); sue0 = sue0 + usd; end end
		if (a and E.p[a] and not yukleme) then
			local x = Bol(f[9] * y, 100);
			if (mal == "OIL") then x = Bol(x * E.petrol, 1000); elseif (mal == "GRAIN") then x = Bol(x * E.tahil, 1000); end
			E.p[a].tic = E.p[a].tic + x;
		end
		if (b and E.p[b]) then
			if (not yukleme) then E.p[b].tic = E.p[b].tic + Bol(f[10] * y, 100); end
			if (mal == "OIL" or mal == "GAS") then ene[b] = ene[b] + usd * y; ene0[b] = ene0[b] + usd; end
			if (mal == "OIL") then pet[b] = pet[b] + usd * y; pet0[b] = pet0[b] + usd; end
			if (mal == "GRAIN") then tah[b] = tah[b] + usd * y; tah0[b] = tah0[b] + usd; end
		end
	end
	local misir = no.EGY and E.p[no.EGY];					-- Suveys gecis ucreti: tam acikken yilda 9 milyar dolar
	if (misir and not yukleme and Sahip(D26_V.bogaz.SUE) == no.EGY) then misir.tic = misir.tic + Bol(14 * sue, math.max(1, sue0)); end
	if (E.tu == 2 and not yukleme) then for kod, n in pairs({ TUR = 90, AZE = 40 }) do if (no[kod] and E.p[no[kod]]) then E.p[no[kod]].tic = E.p[no[kod]].tic + n; end end end	-- Turan ortak pazari
	for i = 0, BUYUK - 1 do
		local e = E.p[i];
		if (e) then
			e.kayip = ene0[i] > 0 and Bol((100 - Bol(ene[i], ene0[i])) * D26.FuzyonPayi(i), 100) or 0;
			e.petKayip = pet0[i] > 0 and 100 - Bol(pet[i], pet0[i]) or 0;
			e.tahKayip = tah0[i] > 0 and 100 - Bol(tah[i], tah0[i]) or 0;
		end
	end
	E.arzPetrol = Bol(ham.OIL * 1000, math.max(1, top.OIL)) + D26.ArzEki(); E.arzTahil = Bol(ham.GRAIN * 1000, math.max(1, top.GRAIN)) + D26.TahilEki();
	if (E.arz0P == nil) then E.arz0P, E.arz0T = E.arzPetrol, E.arzTahil; end
end

---------------------------------------------------------------------
-- Piyasa: risk primi ve on yillik faiz
---------------------------------------------------------------------
function D26.RiskPrimi(i, kriz, k)
	local e, v = D26.E.p[i], Veri(i);
	local r = D26.BorcOrani(i);
	local sp = math.max(0, r - v[11]) * 5 + math.max(0, r - v[11] - 40) * 7 + math.max(0, 55 - k) * 6 + math.max(0, kriz - 25) * 6 + Bol(math.max(0, e.en - 1000), 8) + (D26.YaptirimYuku(i) - e.yp0) * 40;
	if (e.tem > 0) then sp = sp + 1200; end
	if (e.imf > 0) then sp = sp - 250; end
	sp = sp + D26.FonRisk(i) + D26.DunyaRisk(i);
	if (e.kr ~= 3 and not Gelismis(v) and D26.RezervAyi(i) < 20) then sp = sp + 200; end
	if (e.kr == 3) then sp = Bol(sp, 2); end						-- Avrupa Merkez Bankasi arkasinda durur
	sp = Sinirla(sp, 0, 4000);
	local fa = math.max(Bol(e.pf + e.cap + 150, 2), e.cap + 100) + (e.kr == 3 and 0 or 60) + sp;
	return sp, fa;
end
-- Disaridan ayakta tutulan devlet (bugun Ukrayna): acik kalan yardim akislarinin payi, yuzde. Yardim surdukce acigi dusuk faizli ortak kredisi kapatir.
function D26.YardimPayi(i)
	local top, acik = 0, 0;
	for n, f in ipairs(D26_V.akis) do
		if (f[3] == "AID" and D26.no[f[2]] == i) then top = top + f[4]; acik = acik + Bol(Bol(f[4] * (D26.E.ac[n] and D26.E.ac[n][1] or 0), 100) * D26.AkisCarpani(f), 100); end
	end
	return 2 * top >= Veri(i)[1] and math.min(100, Bol(100 * acik, top)) or 0;			-- GSYH'nin yuzde 5'inin altindaki yardim devleti ayakta tutmaz
end
function D26.PiyasaKapali(i) local e = D26.E.p[i]; return e.tem > 0 or e.sp >= 1200 or e.fa >= 4800; end
function D26.NotrFaiz(i)							-- bagimsiz merkez bankasinin hedefledigi faiz
	local e, v, a = D26.E.p[i], Veri(i), D26.no.USA;
	if (e.kr == 2 and a and D26.E.p[a] and a ~= i) then return D26.E.p[a].pf + 50 + Bol(math.max(0, e.cap - 400), 4); end
	return math.max(0, e.cap + (Gelismis(v) and 100 or 300) + Bol(e.en - v[12], 2));
end

-- Ekonominin siyasete yansimasi: kriz gostergesine eklenen puan
function D26.EkoKriz(i)
	local e, v = D26.E and D26.E.p[i], D26.E and D26.E.p[i] and Veri(i);
	if (not e) then return 0; end
	return Sinirla(Bol(e.en - v[5], 80), -8, 25) + Sinirla(Bol(Bol(v[13], 2) - e.by, 30), -5, 15) + (e.tem > 0 and 15 or 0) + Bol(e.sok, 4) + Bol(e.ta, 5);
end
function D26.EkoHalk(i) local e = D26.E and D26.E.p[i]; return e and (e.du - 1) * 4 - (e.imf > 0 and 3 or 0) - (e.sd == 3 and 4 or 0) - Bol(e.is, 5) or 0; end
function D26.Ek(i) local e = D26.E and D26.E.p[i]; return e and e.ek or 0; end

---------------------------------------------------------------------
-- Butce: ticaret, buyume ve faizdeki degisim baskentin gelirine islenir; boylece ust cubuktaki altin geliri hep dogrudur
---------------------------------------------------------------------
function D26.ButceIsle(i, hedef)
	local e, p = D26.E.p[i], Players[i];
	local c, saray, altin = p:GetCapitalCity(), GameInfoTypes.BUILDINGCLASS_PALACE, YieldTypes.YIELD_GOLD;
	if (not c) then return; end
	local konan = tonumber(Al("D26_BUTCE" .. i) or 0);
	if (e.cek >= 0 and e.cek ~= c:GetID()) then						-- baskent degisti: gelir yeni baskente gecer
		local eski = p:GetCityByID(e.cek);
		if (eski) then eski:SetBuildingYieldChange(saray, altin, 0); end
		c:SetBuildingYieldChange(saray, altin, konan);
	end
	e.cek = c:GetID();
	for _ = 1, 3 do
		local fark = hedef - e.ek;
		if (fark == 0) then break; end
		local adim = Bol(math.abs(fark) * 100, math.max(100, c:GetBaseYieldRateModifier(altin)));
		if (adim == 0) then break; end
		if (fark < 0) then adim = -adim; end
		local once = p:CalculateGoldRate();
		c:SetBuildingYieldChange(saray, altin, konan + adim);
		local fiili = Bol(p:CalculateGoldRate() - once + 0.5, 1);
		if (fiili == 0) then c:SetBuildingYieldChange(saray, altin, konan); break; end
		konan = konan + adim; e.ek = e.ek + fiili;
	end
	Koy("D26_BUTCE" .. i, konan);
	if (hedef ~= e.ek) then p:ChangeGold(hedef - e.ek); end				-- sehir gelirine sigmayan kismi hazineden
end

---------------------------------------------------------------------
-- Finansman, IMF, iflas
---------------------------------------------------------------------
local function Kriz(i, n) local u = D26.S.p[i]; if (u) then u.kriz = Sinirla(u.kriz + n, 0, 100); end end
local function Itibar(i, n) local u = D26.S.p[i]; if (u) then u.m = Sinirla(u.m + n, 0, 100); end end
function D26.Borclan(i, tutar) local e = D26.E.p[i]; e.borc = e.borc + tutar; Players[i]:ChangeGold(tutar); end
local function ParaBas(i, tutar) local e = D26.E.p[i]; e.bas = Sinirla(e.bas + Bol(tutar * 100, Uretim(i)), 0, 400); Players[i]:ChangeGold(tutar); end
function D26.ImfOlur(i) local e = D26.E.p[i]; return not IMFSIZ[D26.kod[i]] and e.imf == 0 and (e.sp >= 350 or D26.RezervAyi(i) < 25 or D26.PiyasaKapali(i)); end
function D26.ImfTutari(i) return 3 * Uretim(i); end
local function Imf(i)
	local e = D26.E.p[i];
	D26.Borclan(i, D26.ImfTutari(i));
	e.rez = e.rez + Bol(Uretim(i), 2); e.imf, e.du, e.oto, e.tem = 24, 0, 1, math.min(e.tem, 6);
	Itibar(i, -5); D26.OlayEkle(D26.OLAY.IMF, i);
end
local function Iflas(i)
	local e = D26.E.p[i];
	e.borc, e.ef = Bol(e.borc, 2), Bol(e.ef, 2); e.tem, e.bek = 30, 0; e.kr = e.kr == 2 and 1 or e.kr;
	if (e.kr ~= 3) then e.kur = Bol(e.kur, 4) * 5; e.en = e.en + 800; end
	Kriz(i, 20); Itibar(i, -8); D26.OlayEkle(D26.OLAY.IFLAS, i);
end
function D26.BorcDilimi(i) return math.max(50, Bol(Uretim(i), 2)); end			-- tek seferde cikarilan tahvil: yarim aylik GSYH

---------------------------------------------------------------------
-- Karar (insan ve yapay zeka ayni kapidan)
---------------------------------------------------------------------
local function FaizAdimi(pf) return math.max(25, Bol(Bol(pf, 20) + 12, 25) * 25); end
D26.FaizAdimi = FaizAdimi;
function D26.EkoUygula(i, x)
	local e, A, p = D26.E.p[i], D26.EKO_EYLEM, Players[i];
	if (not e) then return; end
	if (D26.ProgramUygula(i, x) or D26.FonUygula(i, x)) then return; end
	if (x <= 5 and e.kr == 3) then return; end					-- faiz Frankfurt'ta belirlenir
	if (x >= A.INDIR2 and x <= A.ARTIR2) then
		local a = FaizAdimi(e.pf) * ((x == 1 or x == 4) and 4 or 1);
		e.pf = Sinirla(e.pf + (x <= 2 and -a or a), 0, 10000); e.oto = 0;
	elseif (x == A.BAGIMSIZ) then e.oto = 1;
	elseif (x >= A.DALGALI and x <= A.SABIT) then if (e.kr == 3) then return; end e.kr = x - A.DALGALI;
	elseif (x == A.SERMAYE) then e.sk = 1 - e.sk; if (e.sk == 1) then e.cap = e.cap + 100; end
	elseif (x >= A.SIKI and x <= A.GEVSEK) then if (e.imf > 0) then return; end e.du = x - A.SIKI;
	elseif (x == A.FINANSMAN) then if (e.kr == 3) then return; end e.af = 1 - e.af;
	elseif (x == A.IFLAS) then if (e.tem > 0) then return; end Iflas(i); return;
	elseif (x == A.BORCLAN) then
		if (D26.PiyasaKapali(i)) then D26.OlayEkle(D26.OLAY.PIYASA, i); return; end
		D26.Borclan(i, D26.BorcDilimi(i));
	elseif (x == A.ODE) then
		local t = math.min(D26.BorcDilimi(i), p:GetGold(), e.borc);
		if (t <= 0) then return; end
		p:ChangeGold(-t); e.borc = e.borc - t;
	elseif (x == A.IMF) then if (D26.ImfOlur(i)) then Imf(i); end return;
	elseif (x >= A.AMBARGO and x < A.AMBARGO + BUYUK) then
		local j = x - A.AMBARGO;
		if (j == i or not D26.E.p[j]) then return; end
		local k = i * 100 + j;
		if (D26.Uye("AB", i)) then						-- ticaret politikasi Bruksel'in yetkisinde: uyenin istegi Konsey'e onerge olur
			if (D26.Uye("AB", j) or not D26.OnergeAc("AB", D26.TIP.AB.YAPTIRIM, j, i)) then D26.OlayEkle(D26.OLAY.ONERGE, 0, j, i); end
			return;
		end
		D26.E.amb[k] = (not D26.E.amb[k]) or nil;
		D26.OlayEkle(D26.OLAY.AMBARGO, i, j, D26.E.amb[k] and 1 or 0);
		return;
	else return; end
	D26.OlayEkle(D26.OLAY.EKO, i, x);
end

---------------------------------------------------------------------
-- Ay basi
---------------------------------------------------------------------
local function Yaklas(x, hedef, adim) if (x < hedef) then return math.min(hedef, x + adim); end return math.max(hedef, x - adim); end

local function AvroBolgesi()							-- ortak faiz, ortak kur: en buyuk dort ekonominin ortalamasi
	local E, w, en, cap, pf = D26.E, 0, 0, 0, nil;
	for _, kod in ipairs(EURO) do
		local i = D26.no[kod]; local e = i and E.p[i];
		if (e and e.kr == 3 and Players[i]:IsAlive()) then local g = Bol(D26_V.eko[kod][1], 100); w = w + g; en = en + g * e.en; cap = cap + g * e.cap; pf = pf or e.pf; end
	end
	if (w == 0) then return nil; end
	en, cap = Bol(en, w), Bol(cap, w);
	pf = Yaklas(pf, Bol(math.max(0, cap + 60 + Bol(en - 200, 2)), 25) * 25, 25);
	return { pf = pf, en = en, cap = cap };
end

local function UlkeAyi(i, av)
	local E, e, v, p, u = D26.E, D26.E.p[i], Veri(i), Players[i], D26.S.p[i];
	local us = D26.no.USA and E.p[D26.no.USA] or { pf = 425, cap = 245 };
	local g, notr = Uretim(i), Gelismis(v) and 100 or 300;
	-- Merkez bankasi
	if (e.kr == 3) then e.pf = av.pf; elseif (e.oto == 1) then e.pf = Yaklas(e.pf, Bol(D26.NotrFaiz(i) + 12, 25) * 25, FaizAdimi(e.pf)); end
	local reel, reelUS = e.pf - e.cap, us.pf - us.cap;
	-- Arz soku: ithalatci kaybettigi enerjiye ayda 5 puan alisir (yeni tedarikci bulur, ama pahaliya)
	e.sok = math.max(0, e.kayip - e.al); e.al = Yaklas(e.al, e.kayip, 5);
	e.ta = Yaklas(e.ta, math.max(0, e.tahKayip), 6);
	-- Kur: enflasyon farki eksi reel getiri farki, arti risk; dovize kisit ve mudahale yavaslatir
	local dk;
	if (e.kr == 3) then dk = Bol((av.cap - us.cap) - ((av.pf - av.cap) - reelUS), 12);
	else dk = Bol((e.cap - us.cap) - (reel - reelUS - 100 - e.sp), 12); end
	dk = dk + math.max(0, u.kriz - 50) * 4 + (D26.YaptirimYuku(i) - e.yp0) * 20 + Sinirla(Bol((e.tic0 - e.tic) * 10, g), -60, 200) + Bol(e.bas, 2) + D26.FonBaski(i);
	dk = Sinirla(dk, -100, 1500);
	if (e.sk == 1 and dk > 0) then dk = Bol(dk, 2); end
	e.rez = math.max(0, e.rez - Bol(g * D26.FonErit(i), 1000));
	if (e.kr == 1) then
		if (dk > 0 and D26.RezervAyi(i) > 25) then e.rez = math.max(0, e.rez - Bol(Bol(dk, 2) * g * 3, 10000) - 1); dk = Bol(dk, 2); elseif (dk < 0) then e.rez = e.rez + Bol(-dk * g * 3, 10000); dk = Bol(dk, 2); end
	elseif (e.kr == 2) then
		if (dk > 0) then e.rez = e.rez - Bol(dk * g * 6, 10000); else e.rez = e.rez + Bol(math.min(60, -dk) * g * 3, 10000); end
		-- Spekulatif saldiri: rezerv azaldikca ve baski surdukce sabit kur cokebilir
		local zayif = 30 - D26.RezervAyi(i);
		if (e.rez <= 0 or (dk > 60 and zayif > 0 and Game.Rand(100, "D26 kur saldirisi") < Bol(dk - 60, 8) + zayif)) then
			e.kr, e.rez = 1, math.max(0, e.rez); dk = 3000; Kriz(i, 12); D26.OlayEkle(D26.OLAY.KUR, i, e.sd == 1 and 1 or 0);
			if (e.sd == 1) then D26.FonTeklif(i, 1); end		-- ayin sonunda bir ay eksilir
		else dk = 0; end
	end
	e.rez = Sinirla(e.rez, 0, 12 * g);
	e.kur = Sinirla(e.kur + Bol(Bol(e.kur, 100) * dk, 100), 20000, 4000000);
	-- Enflasyon ve beklenti
	local ithalci = (v[9] == 2) and 1 or 3;
	local hedef = e.cap - Bol(reel - notr, 3) + 3 * math.max(-100, dk - Bol(e.cap - us.cap, 12)) + ithalci * Bol(E.petrol - 1000, 10) + Bol(E.tahil - 1000, 10) + 20 * e.bas + 6 * e.sok + D26.DunyaFiyat(i);
	e.en = Sinirla(e.en + Bol(Sinirla(hedef, -200, 30000) - e.en, 6), -200, 30000);
	e.cap = e.cap + Bol(e.en - e.cap, 24);
	if (reel > notr) then e.cap = e.cap + Bol(v[12] - e.cap, 40); end
	e.cap = Sinirla(e.cap, 50, 30000); e.bas = Bol(e.bas * 9, 10);
	-- Buyume (yillik)
	local by = v[13] - Sinirla(Bol(reel - notr, 8), -60, 400) - math.max(0, u.kriz - u.tkr) * 8 - (D26.YaptirimYuku(i) - e.yp0) * 25 + (e.du - 1) * 65 - 6 * e.sok - (e.tem > 0 and 150 or 0) - Bol(math.max(0, e.en - 2000), 20) - Sinirla(Bol((e.tic0 - e.tic) * 25, g), -100, 400) + D26.DunyaBuyume(i);
	e.by = e.by + Bol(Sinirla(by, -1500, 900) - e.by, 4);
	e.gd = Sinirla(e.gd + Bol(Bol(e.gd, 1000) * e.by, 120), 20000, 400000);
	-- Borc: butce acigi ekler, enflasyon yerli para borcunu eritir, kur kaybi doviz borcunu buyutur
	local acik = v[8] + (e.du - 1) * 250 - Bol(e.by - v[13], 2);
	local reelKur = dk - Bol(e.en - us.en, 12);
	e.borc = math.max(0, e.borc + Bol(g * acik, 10000) - Bol(Bol(e.borc * (100 - v[7]), 100) * Bol(e.en, 12), 10000) + Bol(Bol(e.borc * v[7], 100) * Sinirla(reelKur, -300, 3000), 10000));
	e.sp, e.fa = D26.RiskPrimi(i, u.kriz, u.k);
	local vade = Gelismis(v) and 84 or ((D26.kod[i] == "UKR" or D26.kod[i] == "SYR") and 120) or 30;
	local yardim = D26.YardimPayi(i);
	if (yardim >= 50) then e.ef = Yaklas(e.ef, 100, 10);				-- eski borc yeniden yapilanir, yenisi ortaklarin yuzde birlik kredisidir
	elseif (not D26.PiyasaKapali(i)) then e.ef = e.ef + Bol(e.fa - e.ef, vade); end		-- piyasa kapaliyken yeni tahvil cikmaz, eski borcun faizi de degismez
	if (e.imf > 0) then e.imf = e.imf - 1; if (e.imf == 0) then e.du = 1; end end
	if (e.tem > 0) then e.tem = e.tem - 1; end
	-- Petrol birlikleri: soktaki pay kadar ithal petrol eksilir, alisinca geri gelir
	local pay, r = D26_V.ithal[D26.kod[i]], GameInfoTypes.RESOURCE_OIL;
	local eksik = pay and pay.OIL and Bol(pay.OIL * math.min(100, math.max(0, e.petKayip - e.al)), 100) or 0;
	if (eksik ~= e.pk) then p:ChangeNumResourceTotal(r, e.pk - eksik, true); e.pk = eksik; end
	-- Butce ve hazine
	D26.ButceIsle(i, Bol(e.tic - e.tic0, 10) + Bol(Gelir(i) * Bol(e.gd - 100000, 100), 1000) - (D26.FaizGideri(i) - e.fz0));
	local altin, oran = p:GetGold(), p:CalculateGoldRate();
	if (altin < 60 + 2 * math.max(0, -oran)) then
		local t = math.max(D26.BorcDilimi(i), Bol(-6 * oran, 1));
		if (e.af == 1) then ParaBas(i, t);
		elseif (yardim >= 50 or not D26.PiyasaKapali(i)) then D26.Borclan(i, t); if (p:IsHuman()) then D26.OlayEkle(D26.OLAY.TAHVIL, i, t); end
		elseif (p:IsHuman()) then D26.OlayEkle(D26.OLAY.PIYASA, i); end
	end
	if (D26.PiyasaKapali(i)) then e.bek = e.bek + 1; else e.bek = 0; end
end

local function EkoYapayZeka(i)
	local E, e, p, u, v = D26.E, D26.E.p[i], Players[i], D26.S.p[i], Veri(i);
	D26.FonYapayZeka(i);
	if (e.imf == 0 and e.sd ~= 3) then
		if (e.sp >= 600 or D26.BorcOrani(i) > v[11] + 60) then e.du = 0; elseif (e.by < 0 and e.sp < 250) then e.du = 2; else e.du = 1; end
	end
	local altin = p:GetGold();
	local ust = 1000 + 6 * Gelir(i);
	if (altin > ust and e.borc > 0) then local t = math.min(Bol(altin - ust, 2), e.borc, 1 + Bol(Uretim(i), 50)); p:ChangeGold(-t); e.borc = e.borc - t; end
	if (D26.PiyasaKapali(i) and altin < 100) then
		if (D26.ImfOlur(i) and e.bek >= 2) then Imf(i);
		elseif (e.bek >= 6 and e.tem == 0 and D26.BorcOrani(i) > v[11]) then Iflas(i);
		elseif (e.kr ~= 3) then ParaBas(i, D26.BorcDilimi(i)); end
	end
	-- Darbe girisimi ortaya cikan ulkeye ambargo; iktidar degisince ya da iliski duzelince kalkar
	if (u.dusman >= 0 and E.p[u.dusman] and not E.amb[i * 100 + u.dusman] and D26.IliskiPuani(i, u.dusman) >= 60) then D26.EkoUygula(i, D26.EKO_EYLEM.AMBARGO + u.dusman); end
	if ((D26.S.tur + i) % 6 == 0) then
		for j = 0, BUYUK - 1 do
			if (E.p[j] and E.amb[i * 100 + j] and D26.IliskiPuani(i, j) <= -40 and not Savasta(i, j)) then D26.EkoUygula(i, D26.EKO_EYLEM.AMBARGO + j); break; end
		end
	end
end

function D26.EkoAy()
	local E, eski = D26.E, D26.BogazAcikligi("HUR");
	D26.Akislar();
	if (E.hasar > 0) then E.hasar = E.hasar - 2; end					-- Ras Laffan ayda biraz daha onarilir
	E.petrol = E.petrol + Bol(Sinirla(1000 + Bol((E.arz0P - E.arzPetrol) * 25, 10), 500, 2500) - E.petrol, 3);
	E.tahil = E.tahil + Bol(Sinirla(1000 + Bol((E.arz0T - E.arzTahil) * 15, 10), 600, 2000) - E.tahil, 3);
	if (E.hur ~= eski) then D26.OlayEkle(D26.OLAY.HURMUZ, E.hur, eski); end
	E.hur = eski;
	local av = AvroBolgesi();
	for i = 0, BUYUK - 1 do
		if (E.p[i] and D26.S.p[i] and Players[i]:IsAlive() and Players[i]:GetNumCities() > 0) then
			if (E.p[i].kr == 3 and not av) then E.p[i].kr = 0; end
			UlkeAyi(i, av);
			if (not Players[i]:IsHuman()) then EkoYapayZeka(i); end
		end
	end
	D26.FonAy();
	D26.ProgramAy();
	D26.GelecekAy();
	D26.Gida();
end

---------------------------------------------------------------------
-- Gida: Afrika disinda her sehir kendini besler, eksigini devlet ithal eder; Afrika'da savas ve kesilen tahil kitlik dogurur
---------------------------------------------------------------------
function D26.Gida()
	local G = GameInfoTypes;
	for i, kod in D26.Sirali() do
		local p = Players[i];
		if (p:IsAlive()) then
			local afrika = AFRIKA[kod];
			local e = D26.E.p[i];
			local tahil = e and e.ta or 0;
			for s in p:Cities() do
				local f = Bol(s:FoodDifference(), 1);
				if (afrika) then
					local n = s:GetNumRealBuilding(G.BUILDING_D26_KITLIK);
					local yeni = D26_V.kitlik[s:GetX() .. "," .. s:GetY()] and Savasiyor(i) and 2 or 0;
					if (tahil >= 25) then yeni = yeni + Bol(tahil * s:GetPopulation(), 250); end
					if (n ~= yeni) then s:SetNumRealBuilding(G.BUILDING_D26_KITLIK, yeni); if (yeni > n and s:GetPopulation() >= 8) then D26.OlayEkle(D26.OLAY.KITLIK, i, s:GetID()); end end
				elseif (f < 0) then s:SetNumRealBuilding(G.BUILDING_D26_ITHALAT, s:GetNumRealBuilding(G.BUILDING_D26_ITHALAT) - f);
				elseif (f > 3) then
					local n = s:GetNumRealBuilding(G.BUILDING_D26_ITHALAT);
					if (n > 0) then s:SetNumRealBuilding(G.BUILDING_D26_ITHALAT, math.max(0, n - f + 1)); end
				end
			end
		end
	end
end

-- Borc oraninin yillik yonu (puan x10): acik eksi buyume ve enflasyonun erittigi
function D26.BorcYonu(i)
	local e, v = D26.E.p[i], Veri(i);
	local acik = v[8] + (e.du - 1) * 250 - Bol(e.by - v[13], 2);
	return Bol(acik - Bol(D26.BorcOrani(i) * (e.by + Bol(e.en * (100 - v[7]), 100)), 100), 10);
end

function D26.EkoKat(Kat)							-- uyum koduna ekonomi
	local E = D26.E;
	Kat(E.petrol); Kat(E.tahil); Kat(E.tu); Kat(E.fon);
	for n = 1, 4 do Kat(E.tp[n]); end
	for i = 0, BUYUK - 1 do local e = E.p[i]; if (e) then for _, a in ipairs(ALANLAR) do Kat(e[a] + 5000); end end end
	for i = 0, BUYUK * 100 do if (E.amb[i]) then Kat(i); end end
end

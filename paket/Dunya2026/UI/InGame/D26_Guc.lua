-- Dunya 2026: GUC (devlet icindeki odaklar, silahli orgutler, yukselen asiri sag, Imamoglu, buyuk gucler: ozerklik, Cin, Palantir, Pasifik, Ukrayna; dunya olaylari)
-- Partiler sandikta yarisir, guc odaklari devletin icinde. Oyuncu devletin surekliligidir: bir odagi destekler, gucu yeterse rakibini tasfiye ettirir, ama hukumeti dogrudan yonetmez.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local Sinirla, Bol, Zar, Ayakta, Savasta, Siyasi, Yuru = D26.Sinirla, D26.Bol, D26.Zar, D26.Ayakta, D26.Savasta, D26.Siyasi, D26.Yuru;
local function Kod(k) return D26.no[k]; end

---------------------------------------------------------------------
-- Guc odaklari: { ad, taban guc, hangi iktidarla guclenir (0 hicbiri) }. Sayilar tasarim tahminidir.
---------------------------------------------------------------------
D26.ODAK = {
	TUR = { { "Nationalists", 34, 1 }, { "Islamists", 38, 1 }, { "Kemalists", 26, 2 }, { "Capital", 28, 2 } },
	USA = { { "MAGA movement", 44, 1 }, { "Security establishment", 40, 0 }, { "Silicon Valley", 36, 1 }, { "Progressives", 28, 2 } },
	RUS = { { "Siloviki", 54, 1 }, { "Technocrats", 34, 1 }, { "Ultranationalists", 30, 1 }, { "Oligarchs", 24, 2 } },
	GBR = { { "Civil service", 38, 0 }, { "City of London", 36, 0 }, { "Trade unions", 28, 1 }, { "Populist right", 34, 2 } },
	FRA = { { "Republican elite", 38, 1 }, { "Big business", 34, 1 }, { "National right", 36, 2 }, { "Radical left", 26, 2 } },
	DEU = { { "Industry", 40, 0 }, { "Social democrats", 30, 1 }, { "National right", 32, 2 }, { "Greens and left", 24, 2 } },
	ISR = { { "Religious right", 38, 1 }, { "Security establishment", 42, 0 }, { "Secular centre", 34, 2 }, { "High tech", 28, 2 } },
	IRN = { { "Revolutionary Guards", 56, 1 }, { "Clergy", 38, 1 }, { "Reformists", 24, 2 }, { "Bazaar", 26, 2 } },
	IRQ = { { "Tehran's allies", 44, 1 }, { "Sadrists", 32, 2 }, { "Kurdish parties", 26, 1 }, { "Sunni blocs", 24, 2 } },
	SYR = { { "Old HTS command", 44, 1 }, { "Turkish-backed officers", 30, 1 }, { "Kurdish officers", 24, 2 }, { "Old state apparatus", 22, 2 } },
	SAU = { { "Crown prince's court", 56, 1 }, { "Technocrats", 34, 1 }, { "Clergy", 26, 2 }, { "Rival princes", 20, 2 } },
	EGY = { { "Army", 58, 1 }, { "Bureaucracy", 34, 1 }, { "Business", 28, 0 }, { "Islamists", 22, 2 } },
	UKR = { { "Presidential office", 40, 1 }, { "Army command", 42, 0 }, { "Reformers", 28, 2 }, { "Oligarchs", 22, 2 } },
	LBY = { { "Tripoli militias", 44, 1 }, { "Misrata commanders", 38, 1 }, { "Oil technocrats", 24, 0 }, { "Haftar's friends", 32, 2 } },
	GENEL = { { "Ruling circle", 42, 1 }, { "Security services", 36, 0 }, { "Business", 32, 0 }, { "Rival circle", 28, 2 } },
};
-- Baskin odagin dis politikaya etkisi (eksi = yakinlik)
local EGIM = {
	TUR = { { USA = -10, AZE = -15, GRC = 15, RUS = 5 }, { SAU = -15, QAT = -20, EGY = -10, ISR = 15, DEU = 10, FRA = 12, SYR = -10 }, { DEU = -15, FRA = -12, GBR = -10, SAU = 8, SYR = 10, QAT = 8 }, { DEU = -12, GBR = -10, USA = -8, ISR = -8 } },
	USA = { { RUS = -12, UKR = 12, DEU = 8, FRA = 6, ISR = -8 }, { RUS = 12, IRN = 8, GBR = -8, UKR = -8 }, { ISR = -8, ARE = -10, SAU = -6 }, { ISR = 15, SAU = 12, DEU = -8, RUS = 8 } },
	RUS = { {}, { DEU = -10, USA = -10, TUR = -5 }, { UKR = 20, USA = 12, GBR = 10, POL = 10 }, { DEU = -15, GBR = -12, USA = -12, FRA = -12 } },
	IRN = { { USA = 15, ISR = 15, RUS = -12, SAU = 8 }, { ISR = 8 }, { USA = -30, DEU = -20, FRA = -20, GBR = -15, SAU = -10 }, { TUR = -10, ARE = -12, USA = -12 } },
	IRQ = { { IRN = -25, USA = 15 }, { IRN = 12, USA = 10 }, { USA = -12, TUR = 6 }, { SAU = -15, TUR = -10, IRN = 15 } },
	ISR = { { IRN = 10, TUR = 8 }, {}, { USA = -8, FRA = -8 }, { USA = -8, ARE = -8 } },
	SYR = { {}, { TUR = -20, IRN = 8 }, { TUR = 15, USA = -10 }, { RUS = -20, IRN = -10 } },
	EGY = { {}, {}, { ARE = -10, SAU = -8 }, { QAT = -20, TUR = -15, ISR = 20, ARE = 12 } },
	FRA = { {}, {}, { RUS = -10, DEU = 8 }, { USA = 8, ISR = 10 } },
	LBY = { {}, { TUR = -15 }, { ITA = -12 }, { RUS = -15, ARE = -15, TUR = 12 } },
};
function D26.OdakEgimi(i, n) local e = EGIM[D26.kod[i]]; return e and e[n] or {}; end
function D26.Odaklar(i) return D26.ODAK[D26.kod[i]] or D26.ODAK.GENEL; end
function D26.Baskin(i) local w, n = D26.W.p[i], 1; for k = 2, 4 do if (w["f" .. k] > w["f" .. n]) then n = k; end end return n; end
-- Desteklenen odak iktidarda degilse devletin geri kalani isi agirdan alir: dunya siyasetinin her karari ceyrek kadar pahali
function D26.Ayakbagi(i) local w = D26.W.p[i]; return w.fd > 0 and D26.Baskin(i) ~= w.fd; end
local function OdakGucu(i, n)
	local o, u = D26.Odaklar(i)[n], D26.S.p[i];
	return o[2] + (o[3] == u.iktidar and 6 or o[3] == 3 - u.iktidar and -4 or 0) + (D26.W.p[i].fd == n and 12 or 0);
end
function D26.TasfiyeSansi(i, n)
	local w = D26.W.p[i];
	return Sinirla(45 + w["f" .. math.max(1, w.fd)] - w["f" .. n] + Bol(D26.S.p[i].k, 6) - (D26.Odaklar(i)[n][3] == D26.S.p[i].iktidar and 12 or 0), 5, 90);
end
function D26.MuhtiraSansi(i)
	local w, u = D26.W.p[i], D26.S.p[i];
	if (w.fd == 0) then return 0; end
	return Sinirla(w["f" .. w.fd] - 32 + (50 - u.m) + Bol(70 - u.o, 2) + Bol(w.fl, 6) + Bol(u.kriz - u.tkr, 2), 2, 85);
end

---------------------------------------------------------------------
-- Asiri sag: { bugunku oy orani, hangi taraf (1 iktidardaki 2 muhalefetteki), Moskova'ya sicak mi, adi, hukumette agir basmasi icin gereken oy (yoksa 20) }
---------------------------------------------------------------------
local ASIRI = { FRA = { 34, 2, true, "National Rally" }, DEU = { 27, 2, true, "AfD" }, AUT = { 36, 2, true, "FPÖ" }, GBR = { 30, 2, false, "Reform UK" }, ITA = { 30, 1, false, "Brothers of Italy" }, ESP = { 19, 2, false, "Vox" }, POL = { 25, 2, false, "Confederation" },
	USA = { 42, 1, false, "the America First movement" }, GRC = { 14, 2, true, "Greek Solution" }, ISR = { 22, 1, false, "the religious right" }, TUR = { 12, 1, false, "the ultranationalists", 35 }, UKR = { 8, 2, false, "the nationalist right" } };
function D26.Asiri(i) return ASIRI[D26.kod[i]]; end
function D26.SagRusyaci(i) local a = D26.Asiri(i); return a ~= nil and a[3]; end
function D26.SagIktidar(i) local a = D26.Asiri(i); return a ~= nil and D26.S.p[i].iktidar == a[2] and D26.W.p[i].as >= (a[5] or 20); end
-- Secime katki: asiri sagin bugunden bu yana degisimi ve Imamoglu'nun adayligi
function D26.SecimEki(i)
	if (not D26.W or not D26.W.p[i]) then return 0; end
	local a, n = D26.Asiri(i), 0;
	if (a) then n = (D26.W.p[i].as - a[1]) * (a[2] == 1 and 1 or -1); end
	if (D26.kod[i] == "TUR" and D26.W.im == 1 and D26.S.p[i].iktidar == 1) then n = n - 15; end
	return n;
end

---------------------------------------------------------------------
-- Silahli orgutler. Oyuncu para, silah ve istihbarat verir; ne yapacaklarina kendileri karar verir.
---------------------------------------------------------------------
-- tur: 1 ayrilikci 2 milis 3 cihatci 4 siyasi hareket. destek: bugunku hamiler. Sehirler D26_V.orgut'ten.
D26.ORGUT = {
	{ ad = "PKK", ev = "TUR", tur = 1, g = 14, s = 60, v = 1, akraba = "KRG", taban = 12, destek = {} },
	{ ad = "SDF and YPG", ev = "SYR", tur = 1, g = 30, s = 55, v = 1, akraba = "KRG", taban = 24, destek = { USA = 25 } },
	{ ad = "Iraqi militias", ev = "IRQ", tur = 2, g = 45, s = 0, v = 0, taban = 26, destek = { IRN = 60 } },
	{ ad = "Chechen underground", ev = "RUS", tur = 1, g = 6, s = 0, v = 0, taban = 5, destek = {} },
	{ ad = "Islamic State", ev = "SYR", tur = 3, g = 16, s = 0, v = 0, taban = 8, destek = {} },
	{ ad = "Baloch insurgents", ev = "IRN", tur = 1, g = 20, s = 0, v = 0, taban = 12, destek = {} },
	{ ad = "Libyan militias", ev = "LBY", tur = 2, g = 36, s = 0, v = 0, akraba = "LNA", taban = 18, destek = { ARE = 20 } },
	{ ad = "Muslim Brotherhood", ev = "EGY", tur = 4, g = 14, s = 0, v = 0, taban = 11, destek = { QAT = 15 } },
};
local function Ev(n) return D26.Kisi(D26.ORGUT[n].ev); end
D26.OrgutEvi = Ev;
function D26.OrgutDestegi(g) local n = 0; for _, i in ipairs(D26.Anahtarlar(g.d)) do n = n + g.d[i]; end return n; end
local function OrgutHedefi(n)
	local o, g, h = D26.ORGUT[n], D26.W.org[n], Ev(n);
	local u = D26.S.p[h];
	return Sinirla(o.taban + Bol(D26.OrgutDestegi(g), 5) + Bol(math.max(0, 50 - u.k), 3) + Bol(math.max(0, 45 - u.m), 3), 0, 95);
end
local function OrgutSehri(n, haric)					-- orgutun yasadigi sehirlerden hala ev sahibinde olan biri
	local h, l = Ev(n), {};
	for _, k in ipairs(D26_V.orgut[n] or {}) do local q = Map.GetPlot(k[1], k[2]); local c = q and q:GetPlotCity(); if (c and c:GetOwner() == h and c ~= haric) then l[#l + 1] = c; end end
	if (#l == 0) then return nil; end
	return l[Game.Rand(#l, "D26 orgut sehri") + 1];
end

-- 0 sehirde catisma, 1 sehir akraba devlete gecer, 2 milisler hukumeti teslim alir, 3 ic savas, 4 ic savas biter
function D26.Ayaklan(n)
	local o, g, h, c = D26.ORGUT[n], D26.W.org[n], Ev(n), OrgutSehri(n);
	if (not c) then return; end
	local ak, no = o.akraba and D26.Kisi(o.akraba), c:GetID();
	g.g = Bol(g.g * 3, 5); Siyasi(h, "m", -8); Siyasi(h, "kriz", 10);
	if (o.tur == 2 and ak and not D26.IcSavasta(h, ak)) then	-- ulkenin obur yarisi hukumete yurur
		D26.IcSavasAc(h, ak); D26.IsyanciKoy(h, c, 3, o.ad); D26.OlayEkle(D26.OLAY.ORGUT_AYAKLANMA, n, ak, 3);
	elseif (o.tur == 2) then								-- milis hukumeti teslim alir: en buyuk hamisinin adami gelir
		local en, ham = 20, -1;
		for _, j in ipairs(D26.Anahtarlar(g.d)) do if (g.d[j] > en) then en, ham = g.d[j], j; end end
		D26.IktidarDegis(h, ham, true); D26.OlayEkle(D26.OLAY.ORGUT_AYAKLANMA, n, -1, 2);
	elseif (ak and not c:IsCapital() and Players[h]:GetNumCities() > 1) then
		D26.OlayEkle(D26.OLAY.ORGUT_AYAKLANMA, n, no, 1);
		Players[ak]:AcquireCity(c, false, true); D26.KareOnar();
	else
		c:ChangeResistanceTurns(6); D26.IsyanciKoy(h, c, 3, o.ad); D26.OlayEkle(D26.OLAY.ORGUT_AYAKLANMA, n, no, 0);
		local d = OrgutSehri(n, c);							-- silah sesi ikinci sehre de siciyor
		if (d) then D26.IsyanciKoy(h, d, 2, o.ad); end
	end
end

local function OrgutAy(n)
	local o, g, h = D26.ORGUT[n], D26.W.org[n], Ev(n);
	if (not h) then return; end
	local u, dis = D26.S.p[h], D26.OrgutDestegi(g);
	local ak = o.tur == 2 and o.akraba and D26.Kisi(o.akraba);
	if (ak and D26.S.savas[-(10000 + h * 100 + ak)] and (not D26.IcSavasta(h, ak) or Zar(6, "D26 ic savas biter"))) then D26.IcSavasBitir(h, ak); D26.OlayEkle(D26.OLAY.ORGUT_AYAKLANMA, n, ak, 4); end
	for _, i in ipairs(D26.Anahtarlar(g.d)) do
		g.d[i] = g.d[i] - ((o.destek[D26.kod[i]] or 0) >= g.d[i] and Players[i]:IsAlive() and 0 or 3);
		if (g.d[i] <= 0 or not Players[i]:IsAlive()) then g.d[i] = nil; end
	end
	if (g.v == 2) then									-- kendini feshetti; ancak buyuk dis destek geri getirir
		if (dis >= 80) then g.v, g.g, g.s = 0, 15, 0; D26.OlayEkle(D26.OLAY.SUREC, n, 0); end
		return;
	end
	g.g = Yuru(g.g, OrgutHedefi(n), 1);
	if (g.v == 1) then
		g.s = g.s + D26.S.tur % 2 + (u.m >= 45 and 1 or 0) + (u.k >= 55 and 1 or 0) - (dis >= 40 and 3 or 0);
		if (D26.S.tur % 2 == 0) then g.g = math.max(1, g.g - 1); end
		if (Zar(7 + Bol(dis, 20), "D26 surec")) then g.s = g.s - 20; end
		if (g.s >= 100) then g.v, g.g, g.s = 2, 0, 100; Siyasi(h, "m", 8); u.td = Sinirla(u.td - 3, 0, 100); D26.OlayEkle(D26.OLAY.SUREC, n, 2);
		elseif (g.s <= 0) then g.v, g.s, g.g = 0, 0, math.min(95, g.g + 10); D26.OlayEkle(D26.OLAY.SUREC, n, 0); end
		return;
	end
	if (o.tur == 4) then if (g.g >= 25) then u.d = Sinirla(u.d + Bol(g.g, 25), 0, 85); end return; end
	if (g.g >= 55 and Zar(Bol(g.g - 48, 3) + math.max(0, Bol(50 - u.k, 5)), "D26 ayaklanma")) then D26.Ayaklan(n);
	elseif (Zar(Bol(g.g, 4), "D26 orgut saldirisi")) then
		local c = OrgutSehri(n);
		if (c and D26.IsyanciKoy(h, c, g.g >= 40 and 2 or 1, o.ad)) then D26.OlayEkle(D26.OLAY.ORGUT_SALDIRI, n, c:GetID()); Siyasi(h, "m", -1); end
	end
end

---------------------------------------------------------------------
-- Ozerklik ve hami. ABD guvencesi altindaki ulke ozerklestikce Washington kirilir: CAATSA, F-35, ambargo.
---------------------------------------------------------------------
local OZ = { USA = 100, RUS = 95, IRN = 80, FRA = 75, TUR = 58, GBR = 55, ARE = 55, AZE = 55, SAU = 50, ISR = 45, EGY = 45, AUT = 45, ESP = 40, DEU = 38, ITA = 36, GRC = 30, QAT = 30, SYR = 30, POL = 25, IRQ = 25, LBY = 20, UKR = 15 };
local KS0 = { TUR = 35, SAU = 15, IRQ = 25, EGY = 15, DEU = 10 };			-- 2026 sonunda Washington'a kirginlik
local CN0 = { RUS = 45, IRN = 40, EGY = 25, SAU = 15, ARE = 15, SYR = 5, IRQ = 20, LBY = 5, TUR = 8 };	-- Cin'e bagimlilik
local HAMILI = { GBR = true, DEU = true, ITA = true, ESP = true, POL = true, GRC = true, TUR = true, ISR = true, EGY = true, SAU = true, ARE = true, QAT = true, UKR = true, IRQ = true };
function D26.Hami(i)
	local a, u = D26.Kisi("USA"), D26.S.p[i];
	if (u.hami >= 0 and Ayakta(u.hami)) then return u.hami; end
	if (a and a ~= i and HAMILI[D26.kod[i]] and D26.W.p[i].oz < 85 and not Savasta(a, i)) then return a; end
	return nil;
end
function D26.Kirginlik(i, n)
	local w, a = D26.W.p[i], D26.Kisi("USA");
	local once = w.ks;
	w.ks = Sinirla(w.ks + n, 0, 100);
	if (not a or a == i or Players[a]:IsHuman()) then return; end			-- insan Washington yaptirima kendisi karar verir
	if (once < 60 and w.ks >= 60) then w.kc = 12; D26.E.p[i].fb = 1; D26.OlayEkle(D26.OLAY.CAATSA, i, 1);
	elseif (once < 90 and w.ks >= 90 and not D26.E.amb[a * 100 + i]) then D26.E.amb[a * 100 + i] = true; D26.OlayEkle(D26.OLAY.AMBARGO, a, i, 1); end
end
function D26.OzerkBedeli(i, n) return n == 1 and math.max(40, Bol(D26.Uretim(i), 4)) or math.max(20, Bol(D26.Uretim(i), 10)); end
function D26.CinOlur(i) local k = D26.kod[i]; return k ~= "USA" and k ~= "GBR" and k ~= "ISR" and k ~= "UKR"; end
function D26.CinTutari(i) return 2 * D26.Uretim(i); end

---------------------------------------------------------------------
-- Ukrayna: yardim, tirmanma, dondurma
---------------------------------------------------------------------
local BAGISCI = { DEU = true, GBR = true, FRA = true, ITA = true, POL = true, USA = true };
D26.BAGISCI = BAGISCI;
function D26.UkraynayaBirlik(n)
	local i = D26.Kisi("UKR");
	if (not i) then return; end
	local l, k = D26_V.yardim.UKR, 0;
	for c in Players[i]:Cities() do
		if (k < n and Map.GetPlot(c:GetX(), c:GetY()):GetNumUnits() == 0) then Players[i]:InitUnit(GameInfoTypes[l[(D26.S.tur + k) % #l + 1]], c:GetX(), c:GetY()); k = k + 1; end
	end
end
function D26.DondurmaIster(i)
	local W, u, p = D26.W, D26.S.p[i], Players[i];
	local kayip = D26.W.p[i].sh - p:GetNumCities();
	if (D26.kod[i] == "UKR") then return W.ua < 60 or kayip >= 2 or u.kriz >= 62 or u.m < 38; end
	return u.kriz >= 50 or kayip >= 2 or W.ua >= 150 or u.m < 45 or W.tir >= 85;
end
local function Dondur(r, k)
	D26.W.don, D26.W.dt = 3, 0;
	Teams[Players[r]:GetTeam()]:MakePeace(Players[k]:GetTeam());
	D26.W.tir = Sinirla(D26.W.tir - 15, 0, 100);
	Siyasi(k, "m", -4); Siyasi(r, "kriz", -5);
	D26.OlayEkle(D26.OLAY.UKR_DONMA, r, 3);
end
local function UkraynaAy()
	local W, r, k, tur = D26.W, D26.Kisi("RUS"), D26.Kisi("UKR"), D26.S.tur;
	if (not (r and k)) then W.don = 0; W.tir = math.max(0, W.tir - 2); return; end
	local savas = Savasta(r, k);
	if (W.don == 3) then
		if (savas) then W.don = 0; W.tir = Sinirla(W.tir + 15, 0, 100); D26.OlayEkle(D26.OLAY.UKR_DONMA, r, 4);
		elseif (not Players[r]:IsHuman() and not D26.Uye("NATO", k) and W.ua < 70 and Zar(2, "D26 cephe yeniden")) then
			W.don = 0; D26.SavasAc(r, k); D26.S.savas[100000 + math.min(r, k) * 100 + math.max(r, k)] = true; D26.OlayEkle(D26.OLAY.UKR_DONMA, r, 4);
		end
	elseif (not savas) then W.don = 3;
	elseif (W.don == 0) then
		-- Savas yorgunlugu yillar icinde artar; Washington'da pazarlikci hukumet varken masa daha cabuk kurulur
		local istR, istK, abd = D26.DondurmaIster(r), D26.DondurmaIster(k), D26.Kisi("USA");
		local yorgun = 1 + Bol(tur, 24) + ((abd and D26.S.p[abd].iktidar == 1) and 1 or 0) + (istR and istK and 18 or (istR or istK) and 3 or 0);
		if (not Players[r]:IsHuman() and not Players[k]:IsHuman()) then if (Zar(yorgun, "D26 ateskes")) then Dondur(r, k); end
		elseif (Zar(yorgun * 2, "D26 ateskes teklifi")) then		-- karsisinda insan varsa yapay zeka masaya teklif koyar
			if (not Players[r]:IsHuman()) then W.don, W.dt = 1, 4; D26.OlayEkle(D26.OLAY.UKR_DONMA, r, 1);
			elseif (not Players[k]:IsHuman()) then W.don, W.dt = 2, 4; D26.OlayEkle(D26.OLAY.UKR_DONMA, k, 2); end
		end
	elseif (W.dt == 0) then W.don = 0; end
	local hedef = W.don == 3 and 12 or 35 + Bol(W.ua - 100, 3) + (W.nh > 0 and 5 or 0) + (D26.Uye("NATO", k) and 25 or 0);
	W.tir = Yuru(W.tir, Sinirla(hedef, 5, 95), 1);
	if (W.tir >= 65 and Zar(Bol(W.tir - 60, 3), "D26 hibrit")) then			-- sabotaj, kablo, drone, siber: Avrupa'da bir ulke
		local l = {};
		for i = 0, BUYUK - 1 do if (BAGISCI[D26.kod[i]] and D26.kod[i] ~= "USA" and Ayakta(i)) then l[#l + 1] = i; end end
		if (#l > 0) then local i = l[Game.Rand(#l, "D26 hibrit hedef") + 1]; Siyasi(i, "kriz", 6); Siyasi(i, "m", -2); D26.OlayEkle(D26.OLAY.HIBRIT, i); end
	end
end

---------------------------------------------------------------------
-- Turkiye: Imamoglu
---------------------------------------------------------------------
-- 0 tutuklu, 1 serbest, 2 iktidarda, 3 darbeyle devrildi
function D26.ImamSansi()							-- bu ay tahliye ihtimali: halk yonetimden ne kadar mutsuzsa
	local t = D26.Kisi("TUR"); local u = t and D26.S.p[t];
	if (not u or D26.W.im ~= 0) then return 0; end
	return Sinirla((52 - u.m) + Bol(u.d - 54, 2) + Bol(u.kriz - 50, 4), 0, 30);
end
function D26.KlikSansi()							-- iktidardayken devlet icindeki kliklerin darbe ihtimali (ayda, binde)
	local t = D26.Kisi("TUR"); local u, w = t and D26.S.p[t], t and D26.W.p[t];
	if (not u or D26.W.im ~= 2 or u.m >= 48) then return 0; end
	return Sinirla((w.f1 + w.f2 - 62) * 2 + (48 - u.m) * 3 + (75 - u.o) * 2 + (u.kriz - 45), 0, 250);
end
function D26.ImamIktidar(t) D26.W.im = 2; D26.OlayEkle(D26.OLAY.IMAM, t, 2); local w = D26.W.p[t]; w.f3, w.f4 = math.min(95, w.f3 + 12), math.min(95, w.f4 + 8); w.ks = math.max(0, w.ks - 10); end
local function ImamAy()
	local W, t = D26.W, D26.Kisi("TUR");
	if (not t) then return; end
	local u = D26.S.p[t];
	if (W.im == 0 and Zar(D26.ImamSansi(), "D26 tahliye")) then W.im = 1; Siyasi(t, "d", 6); D26.OlayEkle(D26.OLAY.IMAM, t, 1); end
	if (u.iktidar == 2 and W.im <= 1) then D26.ImamIktidar(t);
	elseif (u.iktidar == 1 and W.im == 2) then W.im = 1; D26.OlayEkle(D26.OLAY.IMAM, t, 5); end		-- secimi kaybetti
	if (W.im == 2 and Game.Rand(1000, "D26 klik") < D26.KlikSansi()) then
		D26.IktidarDegis(t, -1, true); W.im = 3; D26.OlayEkle(D26.OLAY.KLIK, t, D26.Baskin(t));
	end
end

---------------------------------------------------------------------
-- Dunya olaylari: ortalama iki ayda bir. Liderler adsizdir.
---------------------------------------------------------------------
-- 1 petrol tesisine saldiri 2 kotu hasat 3 goc dalgasi 4 deprem 5 suikast 6 liderin olumu 7 siber saldiri 8 banka krizi 9 genel grev 10 yangin ve sel
local FAY = { "TUR", "IRN", "GRC", "ITA", "SYR", "AZE", "TUR", "IRN" };
local YASLI = { "RUS", "IRN", "SAU", "EGY", "AZE", "IRQ" };
local function Sec(l, ad) local a = {}; for _, k in ipairs(l) do local i = D26.Kisi(k); if (i) then a[#a + 1] = i; end end return #a > 0 and a[Game.Rand(#a, ad) + 1] or nil; end
local function Rastgele(ad) local a = {}; for i = 0, BUYUK - 1 do if (D26.W.p[i] and Ayakta(i)) then a[#a + 1] = i; end end return a[Game.Rand(#a, ad) + 1]; end
function D26.DunyaOlayi(n)
	local W, i, b = D26.W, nil, -1;
	if (n == 1) then i = Sec({ "SAU", "IRQ", "RUS", "ARE", "LBY" }, "D26 olay yeri"); W.os = 4;
	elseif (n == 2) then W.gs = 6; i = Sec({ "UKR", "RUS", "USA", "FRA" }, "D26 olay yeri");
	elseif (n == 3) then W.gc = 10; i = Sec({ "SYR", "LBY", "EGY", "IRQ" }, "D26 olay yeri"); for _, k in ipairs({ "TUR", "GRC", "ITA", "DEU", "AUT", "FRA" }) do local j = D26.Kisi(k); if (j) then Siyasi(j, "kriz", 4); end end
	elseif (n == 4) then
		i = Sec(FAY, "D26 olay yeri");
		if (i) then
			local e, u = D26.E.p[i], D26.S.p[i];
			local say, sira, k = Players[i]:GetNumCities(), 0, 0;
			sira = Game.Rand(say, "D26 deprem sehri");
			for c in Players[i]:Cities() do if (k == sira) then b = c:GetID(); if (c:GetPopulation() > 4) then c:ChangePopulation(-1, true); end end k = k + 1; end
			e.borc = e.borc + Bol(D26.Uretim(i), 2); Siyasi(i, "kriz", 8); Siyasi(i, "m", u.k >= 65 and 3 or -6);	-- isleyen devlet itibar kazanir, islemeyen kaybeder
		end
	elseif (n == 5) then
		i = Sec({ "IRN", "RUS", "SYR", "IRQ", "LBY", "UKR", "ISR", "EGY", "AZE" }, "D26 olay yeri");
		if (i) then
			Siyasi(i, "o", -4); Siyasi(i, "kriz", 7);
			local en, kim = 0, nil;									-- en guclu dusman ag: iz onu gosterebilir
			for j = 0, BUYUK - 1 do local a = D26.S.p[i].ag[j] or 0; if (a > en and Ayakta(j) and D26.IliskiPuani(j, i) >= 30) then en, kim = a, j; end end
			if (kim) then local s, g = D26.IzBirak(kim, i, 0); D26.Infial(i, s, g, 5); end
		end
	elseif (n == 6) then
		i = Sec(YASLI, "D26 olay yeri");
		if (i) then local u, w = D26.S.p[i], D26.W.p[i]; Siyasi(i, "m", -8); Siyasi(i, "o", -8); Siyasi(i, "kriz", 10); for k = 1, 4 do w["f" .. k] = Sinirla(w["f" .. k] + Game.Rand(17, "D26 miras kavgasi") - 8, 5, 95); end b = D26.Baskin(i); end
	elseif (n == 7) then i = Rastgele("D26 olay yeri"); Siyasi(i, "kriz", 5); b = Bol(D26.Uretim(i), 10); Players[i]:ChangeGold(-math.min(b, Players[i]:GetGold()));
	elseif (n == 8) then
		local en = -1;
		for j = 0, BUYUK - 1 do local e = D26.E.p[j]; if (e and Ayakta(j) and e.sp > en) then en, i = e.sp, j; end end
		if (i) then Siyasi(i, "kriz", 12); D26.E.p[i].borc = D26.E.p[i].borc + D26.Uretim(i); end
	elseif (n == 9) then
		local en = 101;
		for j = 0, BUYUK - 1 do local u = D26.S.p[j]; if (u and Ayakta(j) and D26_SIYASET[D26.kod[j]] and u.m < en) then en, i = u.m, j; end end
		if (i) then Siyasi(i, "d", 6); Siyasi(i, "m", -3); Siyasi(i, "kriz", 4); end
	else i = Sec({ "GRC", "ITA", "ESP", "TUR", "USA", "DEU", "FRA" }, "D26 olay yeri"); if (i) then D26.E.p[i].borc = D26.E.p[i].borc + Bol(D26.Uretim(i), 4); Siyasi(i, "kriz", 4); end end
	if (i) then D26.OlayEkle(D26.OLAY.DUNYA, n, i, b); end
	W.ol = 0;
end

---------------------------------------------------------------------
-- Kurulus, bina, ay basi
---------------------------------------------------------------------
function D26.GucKur()
	local W = D26.W;
	for i = 0, BUYUK - 1 do
		local w, k = W.p[i], D26.kod[i];
		if (w) then
			w.oz, w.as = OZ[k] or 40, ASIRI[k] and ASIRI[k][1] or 0;
			for n = 1, 4 do w["f" .. n] = OdakGucu(i, n); end
			if (k == "USA" or k == "GBR" or k == "ISR") then w.pl = 1; end
			if (D26.SagIktidar(i)) then w.sy = 12; end
		end
	end
	for k, x in pairs(KS0) do if (Kod(k) and W.p[Kod(k)]) then W.p[Kod(k)].ks = x; end end
	for k, x in pairs(CN0) do if (Kod(k) and W.p[Kod(k)]) then W.p[Kod(k)].cn = x; end end
	for n, o in ipairs(D26.ORGUT) do
		local d = {};
		for k, x in pairs(o.destek) do if (Kod(k)) then d[Kod(k)] = x; end end
		W.org[n] = { g = o.g, s = o.s, v = o.v, d = d };
	end
end
-- Palantir ve savunma sanayii gercek binadir: ustunluk savas alaninda gorulur
local function Koy(c, tip, n) if (c and tip and c:GetNumRealBuilding(tip) ~= n) then c:SetNumRealBuilding(tip, n); end end
function D26.GucBina()
	local G, W = GameInfoTypes, D26.W;
	for i = 0, BUYUK - 1 do
		local w = W.p[i];
		if (w and Ayakta(i)) then
			local bas = Players[i]:GetCapitalCity();
			local s = (W.nh > 0 and D26.Uye("NATO", i) and 1 or 0) + (W.es > 0 and D26.Uye("AB", i) and 1 or 0) + ((w.oz >= 70 and (OZ[D26.kod[i]] or 0) < 70) and 1 or 0);
			for c in Players[i]:Cities() do
				Koy(c, G.BUILDING_D26_PALANTIR, (bas and c:GetID() == bas:GetID() and w.pl == 1) and 1 or 0);
				Koy(c, G.BUILDING_D26_SILAHLANMA, s);
			end
		end
	end
end
local function PalantirKes(i)
	D26.W.p[i].pl = 0;
	local t = GameInfoTypes.PROMOTION_D26_PALANTIR;
	if (t) then for u in Players[i]:Units() do if (u:IsHasPromotion(t)) then u:SetHasPromotion(t, false); end end end
end

function D26.GucAy()
	local W, E, tur = D26.W, D26.E, D26.S.tur;
	W.ol = W.ol + 1;
	if (tur >= 1 and Zar(math.min(80, 10 + W.ol * 14), "D26 dunya olayi")) then D26.DunyaOlayi(Game.Rand(10, "D26 hangi olay") + 1); end
	UkraynaAy();
	ImamAy();
	local dalga = 0;									-- asiri sagin iktidarda oldugu ulke sayisi: basari bulasicidir
	for i = 0, BUYUK - 1 do if (W.p[i] and Ayakta(i) and D26.SagIktidar(i)) then dalga = dalga + 1; end end
	for i = 0, BUYUK - 1 do
		local w, u, e = W.p[i], D26.S.p[i], E.p[i];
		if (w and u and e and Ayakta(i)) then
			for n = 1, 4 do w["f" .. n] = Yuru(w["f" .. n], Sinirla(OdakGucu(i, n), 5, 90), 1); end
			if (w.fd > 0) then w.fl = math.min(100, w.fl + 1); end			-- desteklenen odak sadik kalir
			if (w.ft > 0) then w.ft = w.ft - 1; end
			if (w.cs > 0) then w.cs = w.cs - 1; end
			-- Asiri sag: kriz, guvensizlik, goc, issizlik, pahalilik ve komsudaki ornek buyutur
			local a = ASIRI[D26.kod[i]];
			if (a) then
				local h = a[1] + Bol(tur, 12) + Bol(u.kriz - u.tkr, 2) + Bol(u.tm - u.m, 2) + (W.gc > 0 and 6 or 0) + Bol(e.is, 5) + Sinirla(Bol(e.en - D26_V.eko[D26.kod[i]][5], 150), 0, 8) + (dalga - 3) - (D26.SagIktidar(i) and Bol(w.sy, 8) or 0);
				w.as = Yuru(w.as, Sinirla(h, 3, 60), 1);
				if (D26.SagIktidar(i)) then w.sy = w.sy + 1; if (w.sy == 1) then D26.OlayEkle(D26.OLAY.SAG_IKTIDAR, i); end else w.sy = 0; end
			end
			-- Secimden once kesenin agzi acilir: oyuncu istese de istemese de
			local bilgi = D26_SIYASET[D26.kod[i]];
			if (u.secim == 6 and bilgi and bilgi.serbest and u.m < 50 and e.imf == 0 and e.sd ~= 3 and e.du < 2) then e.du = 2; D26.OlayEkle(D26.OLAY.SECIM_BUTCE, i); end
			-- Hami ile aradaki kirginlik zamanla yumusar, ozerklik surdukce tam gecmez
			if (tur % 2 == 0) then w.ks = Yuru(w.ks, (D26.Hami(i) and w.oz >= 65) and 30 or 0, 1); end
			if (w.kc > 0) then w.kc = w.kc - 1; if (w.kc == 0 and w.ks < 50) then e.fb = 0; D26.OlayEkle(D26.OLAY.CAATSA, i, 0); elseif (w.kc == 0) then w.kc = 6; end end
			if (w.cn > 0 and tur % 6 == 0) then w.cn = w.cn - 1; end
			if (w.cn >= 60) then Players[i]:ChangeGold(-math.min(Players[i]:GetGold(), Bol(D26.Uretim(i), 60))); end	-- limanin geliri Pekin'e akar
		end
	end
	for n = 1, #D26.ORGUT do OrgutAy(n); end
	-- Pasifik: ABD cekildikce Tayvan bogazi isinir
	local abd = D26.Kisi("USA");
	W.tw = Yuru(W.tw, Sinirla(abd and 45 + (2 - W.pc) * 22 + (Teams[Players[abd]:GetTeam()]:GetAtWarCount(true) - D26.S.p[abd].sv) * 5 or 95, 5, 100), 1);
	if (abd and W.pc ~= 2) then local n = (2 - W.pc) * 15; if (n > 0 or Players[abd]:GetGold() >= -n) then Players[abd]:ChangeGold(n); end end
	if (W.ct == 0 and tur >= 6 and W.tw >= 42 and Game.Rand(1000, "D26 tayvan") < Bol((W.tw - 38) * (W.tw - 38), 25)) then		-- agirlik yerindeyken ayda binde 2, cekilince yuzde 3-10
		W.ct, W.tw = 12, 50; D26.OlayEkle(D26.OLAY.TAYVAN);
		for i = 0, BUYUK - 1 do if (W.p[i] and Ayakta(i)) then Siyasi(i, "kriz", 6); end end
	end
	D26.GucBina();
end

function D26.GucBuyume(i)
	local W, w = D26.W, D26.W.p[i];
	return (W.ct > 0 and -140 or 0) + (w.kc > 0 and -20 or 0) + math.min(20, Bol(w.cn, 3)) + ((D26.kod[i] == "TUR" and W.im == 2) and 30 or 0) - Bol(D26.OrgutYuku(i), 2);
end
function D26.GucRisk(i)
	local W, w = D26.W, D26.W.p[i];
	return (w.kc > 0 and 70 or 0) + ((D26.kod[i] == "TUR" and W.im == 2) and -150 or 0) + ((D26.SagIktidar(i) and D26.SagRusyaci(i) and w.sy <= 12) and 60 or 0) + 2 * D26.OrgutYuku(i) + ((w.np == 1 and w.ny == 1) and 40 or 0);
end
function D26.OrgutYuku(i)							-- evindeki silahli orgutun bugunku guce gore fazlasi
	local n = 0;
	for k, o in ipairs(D26.ORGUT) do if (D26.no[o.ev] == i) then n = n + math.max(0, D26.W.org[k].g - o.g); end end
	return n;
end

-- Iliskiler: baskin odak, asiri sagin yakinliklari, Imamoglu, hamiye kirginlik, Cin'e yakinlik, orgutlere destek
local AVRUPA = { DEU = true, FRA = true, ITA = true, ESP = true, POL = true, AUT = true, GRC = true, GBR = true };
local function Egim(a, b)
	local k, h = D26.kod[a], D26.kod[b];
	local w, n = D26.W.p[a], 0;
	if (not w or not D26.W.p[b]) then return 0; end
	local e = EGIM[k];
	if (e) then local x = e[D26.Baskin(a)]; n = n + (x and x[h] or 0); end
	if (D26.SagIktidar(a) and w.sy > 0) then
		if (h == "RUS" and D26.SagRusyaci(a)) then n = n - 30; elseif (h == "UKR" and D26.SagRusyaci(a)) then n = n + 25; end
		if (D26.SagIktidar(b)) then n = n - 8; end
	end
	if (k == "TUR" and D26.W.im == 2) then n = n + (AVRUPA[h] and -20 or h == "USA" and -10 or h == "RUS" and 12 or h == "QAT" and 10 or 0); end
	if (h == "USA") then n = n + Bol(w.ks - (KS0[k] or 0), 3) + Bol(w.cn - (CN0[k] or 0), 8); end		-- bugunku kirginlik kalici puanlarda zaten var
	return n;
end
function D26.GucPuani(a, b)
	if (a >= BUYUK or b >= BUYUK) then return 0; end
	return Egim(a, b) + Egim(b, a);
end

---------------------------------------------------------------------
-- Kararlar
---------------------------------------------------------------------
local K, O = D26.KARARLAR, D26.OLAY;
K.HDESTEK = { olur = function(i, n) return D26.W.p[i].fd ~= n or D26.W.p[i]["f" .. n] < 90; end, bedel = function(i, n) return 70 + D26.W.p[i]["f" .. n]; end,
	yap = function(i, n)
		local w = D26.W.p[i];
		if (w.fd ~= n) then if (w.fd > 0) then Siyasi(i, "m", -2); end w.fd, w.fl = n, 50; else w.fl = math.min(100, w.fl + 10); end
		w["f" .. n] = math.min(95, w["f" .. n] + 6);
		D26.OlayEkle(O.ODAK_DESTEK, i, n);
	end };
K.HTASFIYE = { olur = function(i, n) local w = D26.W.p[i]; return w.fd > 0 and w.fd ~= n and w.ft == 0 and w.fl >= 55 and w["f" .. w.fd] >= w["f" .. n] - 10; end, bedel = function(i, n) return 120 + 2 * D26.W.p[i]["f" .. n]; end,
	yap = function(i, n)
		local w, u = D26.W.p[i], D26.S.p[i];
		w.ft = 8;
		if (Zar(D26.TasfiyeSansi(i, n), "D26 tasfiye")) then
			w["f" .. n] = Bol(w["f" .. n] * 2, 5); Siyasi(i, "m", -3); Siyasi(i, "o", -2); Siyasi(i, "k", -1); Siyasi(i, "d", 3); D26.OlayEkle(O.TASFIYE, i, n, 1);
		else
			w["f" .. n] = math.min(95, w["f" .. n] + 6); w.fl = math.max(20, w.fl - 12); Siyasi(i, "kriz", 5); D26.OlayEkle(O.TASFIYE, i, n, 0);
			if (w["f" .. n] >= 50 and u.o < 65 and Zar(Bol(D26.DarbeSansi(i, 30), 2), "D26 odak darbesi")) then D26.IktidarDegis(i, -1, true); D26.OlayEkle(O.IC_DARBE, i, u.iktidar); end
		end
	end };
K.MUHTIRA = { olur = function(i) local w = D26.W.p[i]; return w.fd > 0 and w.ft == 0 and w.fl >= 65 and w["f" .. w.fd] >= 45; end, bedel = function() return 300; end,
	yap = function(i)
		local w, u = D26.W.p[i], D26.S.p[i];
		local taraf = D26.Odaklar(i)[w.fd][3];
		w.ft = 18;
		if (Zar(D26.MuhtiraSansi(i), "D26 muhtira")) then
			for n = 1, 4 do if (n ~= w.fd) then w["f" .. n] = math.max(5, w["f" .. n] - 10); end end
			w["f" .. w.fd] = math.min(95, w["f" .. w.fd] + 8);
			local devrildi = taraf ~= 0 and taraf ~= u.iktidar;
			if (devrildi) then D26.IktidarDegis(i, -1, true); if (D26.kod[i] == "TUR" and D26.W.im == 2) then D26.W.im = 3; end else Siyasi(i, "k", 3); Siyasi(i, "m", -4); end
			D26.OlayEkle(O.MUHTIRA, i, w.fd, devrildi and 2 or 1);
		else w["f" .. w.fd] = Bol(w["f" .. w.fd], 2); w.fl = 30; Siyasi(i, "m", 4); Siyasi(i, "o", -6); D26.OlayEkle(O.MUHTIRA, i, w.fd, 0); end
	end };
K.ODESTEK = { olur = function(i, n) local h = D26.ORGUT[n] and Ev(n); return h ~= nil and h ~= i and D26_GUC[D26.kod[i]] ~= nil; end, bedel = function(i, n) return 70 + D26.W.org[n].g; end,
	yap = function(i, n)
		local g, h = D26.W.org[n], Ev(n);
		g.d[i] = Sinirla((g.d[i] or 0) + 25, 0, 100); g.g = math.min(95, g.g + 3);
		D26.OlayEkle(O.ORGUT_DESTEK, i, n);
		if (Zar(12 + Bol(D26.S.p[h].k, 5), "D26 orgut izi")) then local s, c = D26.IzBirak(i, h, 5); D26.Infial(h, s, c, 6); end
	end };
K.OVUR = { olur = function(i, n)
		local h = D26.ORGUT[n] and Ev(n);
		if (h == nil or D26.W.org[n].g < 4 or D26.W.org[n].v == 2) then return false; end
		return h == i or (D26_GUC[D26.kod[i]] ~= nil and D26_GUC[D26.kod[i]] >= 3);
	end, bedel = function() return 110; end,
	yap = function(i, n)
		local g, h = D26.W.org[n], Ev(n);
		local z = 6 + (D26_GUC[D26.kod[i]] or 1) + Game.Rand(6, "D26 orgut vurus") + (D26.W.p[i].pl == 1 and 3 or 0);
		g.g = math.max(1, g.g - z);
		if (g.v == 1) then g.v, g.s, g.g = 0, 0, math.min(95, g.g + 12); D26.OlayEkle(O.SUREC, n, 0); end
		if (h ~= i and D26.IliskiPuani(h, i) >= 0) then Siyasi(h, "m", -2); if (not Players[h]:IsHuman()) then D26.S.p[h].dusman = i; end end	-- izinsiz operasyon egemenlik meselesidir
		D26.OlayEkle(O.ORGUT_VURUS, i, n, z);
	end };
function D26.KendiOrgutu(i) for n, o in ipairs(D26.ORGUT) do if (o.tur == 1 and D26.no[o.ev] == i) then return n; end end return nil; end
K.SUREC = { olur = function(i) local n = D26.KendiOrgutu(i); return n ~= nil and D26.W.org[n].v ~= 2; end,
	yap = function(i) local n = D26.KendiOrgutu(i); local g = D26.W.org[n]; if (g.v == 1) then g.v, g.s = 0, 0; else g.v, g.s = 1, 20; Siyasi(i, "m", -2); end D26.OlayEkle(O.SUREC, n, g.v); end };
function D26.SagHedef(i, j) return j ~= i and D26.W.p[j] ~= nil and ASIRI[D26.kod[j]] ~= nil and Ayakta(j); end
K.SAG = { olur = function(i, n) return D26_GUC[D26.kod[i]] ~= nil and D26.SagHedef(i, n - 1); end, bedel = function(i, n) return 70 + D26.S.p[n - 1].k; end,
	yap = function(i, n)
		local j = n - 1; local w, u, a = D26.W.p[j], D26.S.p[j], ASIRI[D26.kod[j]];
		w.as = math.min(60, w.as + 4);
		local yan = u.iktidar == a[2] and 1 or 2;
		u["d" .. yan] = Sinirla(u["d" .. yan] + 5, 0, 40); u["k" .. yan] = i;
		D26.OlayEkle(O.SAG_DESTEK, i, j);
		if (Zar(Bol(u.k, 4), "D26 sag izi")) then local s, g = D26.IzBirak(i, j, 0); if (g >= 60) then w.as = math.max(3, w.as - 9); D26.Infial(j, s, g, 5); end end
	end };
K.OZERK = { olur = function(i, n) local w = D26.W.p[i]; return D26.kod[i] ~= "USA" and (n == 1 and w.oz < 95 or n == 2 and w.ks > 0 and D26.Hami(i) ~= nil); end, bedel = function(i, n) return D26.OzerkBedeli(i, n); end,
	yap = function(i, n)
		local w, h = D26.W.p[i], D26.Hami(i);
		if (n == 1) then
			w.oz = math.min(95, w.oz + 6);
			if (h) then D26.S.p[i].ag[h] = math.max(0, (D26.S.p[i].ag[h] or 0) - 4); D26.Kirginlik(i, 9); end
		else w.ks = math.max(0, w.ks - 14); w.oz = math.max(5, w.oz - 4); end
		D26.OlayEkle(O.OZERK, i, n);
	end };
K.CIN = { olur = function(i, n) local w = D26.W.p[i]; if (n == 3) then return w.cn >= 10; end return D26.CinOlur(i) and w.cs == 0 and w.cn < 90; end,
	bedel = function(i, n) return n == 2 and 260 or n == 3 and Bol(D26.Uretim(i), 3) or 0; end,
	yap = function(i, n)
		local w, p = D26.W.p[i], Players[i];
		if (n == 1) then D26.Borclan(i, D26.CinTutari(i)); w.cn, w.cs = math.min(100, w.cn + 14), 8;
		elseif (n == 2) then
			local c = p:GetCapitalCity();
			if (c) then for _, t in ipairs({ "UNIT_D26_J_10CE", "UNIT_D26_HQ_9B" }) do if (GameInfoTypes[t]) then p:InitUnit(GameInfoTypes[t], c:GetX(), c:GetY()); end end end
			w.cn, w.cs = math.min(100, w.cn + 10), 6;
		else w.cn = math.max(0, w.cn - 18); end
		if (n < 3 and D26.Hami(i)) then D26.Kirginlik(i, 8); end
		D26.OlayEkle(O.CIN, i, n);
	end };
K.UKR = {
	olur = function(i, n)
		local W, k, r, u = D26.W, D26.kod[i], D26.Kisi("RUS"), D26.Kisi("UKR");
		if (not (r and u)) then return false; end
		if (n == 1) then return BAGISCI[k] == true and W.ua < 200; elseif (n == 2) then return BAGISCI[k] == true and W.ua > 0;
		elseif (n == 3) then return BAGISCI[k] == true and Savasta(r, u) and not Savasta(i, r); end
		return (i == r or i == u) and Savasta(r, u);
	end,
	bedel = function(i, n) return n == 1 and Bol(D26.Uretim(i), 10) or n == 3 and Bol(D26.Uretim(i), 5) or 0; end,
	yap = function(i, n)
		local W, r, u = D26.W, D26.Kisi("RUS"), D26.Kisi("UKR");
		if (n == 1) then W.ua = Sinirla(W.ua + 15, 0, 200); D26.OlayEkle(O.UKR_YARDIM, i, 1);
		elseif (n == 2) then W.ua = Sinirla(W.ua - (D26.kod[i] == "USA" and 25 or 15), 0, 200); D26.OlayEkle(O.UKR_YARDIM, i, 0);
		elseif (n == 3) then D26.UkraynayaBirlik(2); W.tir = Sinirla(W.tir + 12, 0, 100); Siyasi(i, "m", -2); D26.OlayEkle(O.UKR_ASKER, i);
		else
			local o = i == r and u or r;
			local masada = (i == r and W.don == 2) or (i == u and W.don == 1);
			if (masada or (not Players[o]:IsHuman() and D26.DondurmaIster(o))) then Dondur(r, u);
			else W.don, W.dt = i == r and 1 or 2, 4; D26.OlayEkle(O.UKR_DONMA, i, W.don); end
		end
	end };
K.PASIFIK = { olur = function(i, n) return D26.kod[i] == "USA" and (n == 1 and D26.W.pc < 3 or n == 2 and D26.W.pc > 0); end,
	yap = function(i, n) D26.W.pc = D26.W.pc + (n == 1 and 1 or -1); D26.OlayEkle(O.PASIFIK, i, D26.W.pc, n); end };
local PALANTIRLI = { "GBR", "ISR" };
K.PALANTIR = { olur = function(i, n) return D26.kod[i] == "USA" and D26.Kisi(PALANTIRLI[n]) ~= nil; end,
	yap = function(i, n) local j = D26.Kisi(PALANTIRLI[n]); if (D26.W.p[j].pl == 1) then PalantirKes(j); else D26.W.p[j].pl = 1; end D26.GucBina(); D26.OlayEkle(O.PALANTIR, j, D26.W.p[j].pl); end };
K.IMAM = { olur = function(i) return D26.kod[i] == "TUR" and D26.S.p[i].iktidar == 1 and (D26.W.im == 0 or D26.W.im == 1 or D26.W.im == 3); end,
	yap = function(i)
		if (D26.W.im == 1) then D26.W.im = 0; Siyasi(i, "m", -5); Siyasi(i, "d", 4); Siyasi(i, "kriz", 4); D26.OlayEkle(O.IMAM, i, 4);
		else D26.W.im = 1; Siyasi(i, "m", 5); Siyasi(i, "d", 3); D26.OlayEkle(O.IMAM, i, 3); end
	end };

---------------------------------------------------------------------
-- Yapay zeka: ayni kararlar, ayni bedel
---------------------------------------------------------------------
function D26.GucYapayZeka(i)
	local W, w, u, e, k, tur = D26.W, D26.W.p[i], D26.S.p[i], D26.E.p[i], D26.kod[i], D26.S.tur;
	local altin = Players[i]:GetGold();
	if (k == "TUR" and W.im == 0 and u.iktidar == 1 and u.m < 30 and Zar(10, "D26 tahliye karari")) then D26.DunyaYap(i, "IMAM"); end
	if (w.ks >= 55 and altin > 200 and tur % 3 == 0) then D26.DunyaYap(i, "OZERK", 2);
	elseif ((k == "TUR" or k == "SAU" or k == "FRA" or k == "ARE" or k == "DEU") and (tur + i) % 12 == 0 and w.ks < 40 and altin > 500 and Zar(35, "D26 ozerklik")) then D26.DunyaYap(i, "OZERK", 1); end
	if (D26.CinOlur(i) and w.cs == 0 and D26.PiyasaKapali(i) and altin < 150) then D26.DunyaYap(i, "CIN", 1);
	elseif ((k == "IRN" or k == "EGY" or k == "SYR") and altin > 450 and (tur + i) % 24 == 5) then D26.DunyaYap(i, "CIN", 2); end
	if ((tur + i) % 4 ~= 0) then return; end
	-- Orgutler: evindekini vurur, rakibin evindekine destek verir
	for n, o in ipairs(D26.ORGUT) do
		local h, g = Ev(n), W.org[n];
		if (h == i and g.v == 0 and g.g >= 30 and altin > 350) then D26.DunyaYap(i, "OVUR", n); return;
		elseif (h and h ~= i and altin > 450 and (D26_GUC[k] or 0) >= 4 and D26.IliskiPuani(i, h) >= 60 and (g.d[i] or 0) < 30 and Zar(12, "D26 orgut destegi")) then D26.DunyaYap(i, "ODESTEK", n); return; end
	end
	-- Moskova Avrupa'da, Trump'in Washington'u da kendine benzeyenlere arka cikar
	if (altin > 450 and (k == "RUS" or (k == "USA" and u.iktidar == 1)) and Zar(30, "D26 sag destegi")) then
		local en, hedef = 0, nil;
		for j = 0, BUYUK - 1 do
			if (D26.SagHedef(i, j) and AVRUPA[D26.kod[j]] and not D26.SagIktidar(j) and (k == "USA" or D26.SagRusyaci(j)) and D26.S.p[j].secim > 0 and D26.S.p[j].secim <= 18 and W.p[j].as > en) then en, hedef = W.p[j].as, j; end
		end
		if (hedef) then D26.DunyaYap(i, "SAG", hedef + 1); return; end
	end
	-- Ukrayna'ya yardim: hukumetin rengine gore
	if (BAGISCI[k] and D26.Kisi("UKR") and D26.Kisi("RUS") and (tur + i) % 8 == 0) then
		if (D26.SagIktidar(i) and (D26.SagRusyaci(i) or k == "USA")) then if (W.ua > 40 and Zar(30, "D26 yardim azalt")) then D26.DunyaYap(i, "UKR", 2); end
		elseif (W.ua < 110 and W.don ~= 3 and altin > 400) then D26.DunyaYap(i, "UKR", 1); end
	end
	if (k == "USA") then
		if (W.tw >= 65 and W.pc < 3 and altin > 400) then D26.DunyaYap(i, "PASIFIK", 1); elseif (W.pc == 3 and W.tw < 35) then D26.DunyaYap(i, "PASIFIK", 2); elseif (W.pc == 2 and altin < 100 and Zar(20, "D26 pasifik")) then D26.DunyaYap(i, "PASIFIK", 2); end
	end
	-- Otokraside baskin odak rakibini tasfiye eder
	if (w.fd == 0 and not (D26_SIYASET[k] and D26_SIYASET[k].serbest) and Zar(5, "D26 saray tasfiyesi")) then
		local b, r = D26.Baskin(i), nil;
		for n = 1, 4 do if (n ~= b and (r == nil or w["f" .. n] > w["f" .. r])) then r = n; end end
		w["f" .. r] = Bol(w["f" .. r], 2); Siyasi(i, "o", -2); D26.OlayEkle(D26.OLAY.TASFIYE, i, r, 1);
	end
end

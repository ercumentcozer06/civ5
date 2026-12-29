-- Dunya 2026: FON (George Soros: kirilgan ekonomiye karsi oynar, para birimi sarsilinca duzeltmenin sartlarini one surer)
-- D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla. Durum D26.E icinde saklanir.
-- Saldiri ancak gercekten zayif bir ekonomide tutar: rezervi ve reel faizi duzelten ulkede fon zararla cekilir.
-- sd: 0 yok 1 saldiri 2 teklif masada 3 program 4 reddedildi, baski suruyor. sm: kalan ay. sb: yeniden hedef olmadan gececek ay. E.fon: iki saldiri arasindaki bekleme.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local ESIK, BIRAK = 28, 22;
D26.FON_BIRAK = BIRAK;
D26.FON_AY = { 3, 3, 18, 6 };
D26.FON_KODU = { KABUL = 86, RED = 87, BOZ = 88 };

local function Sinirla(x, alt, ust) if (x < alt) then return alt; elseif (x > ust) then return ust; end return x; end
local function Bol(a, b) return math.floor(a / b); end
local function Ayakta(i) return Players[i]:IsAlive() and Players[i]:GetNumCities() > 0; end
local function Itibar(i, n) local u = D26.S.p[i]; u.m = Sinirla(u.m + n, 0, 100); end

---------------------------------------------------------------------
-- Kirilganlik (0..100) ve nedenleri: fonun gordugu tablo. Neden: { agirlik, ad }
---------------------------------------------------------------------
function D26.Kirilganlik(i)
	local e, v, u = D26.E.p[i], D26_V.eko[D26.kod[i]], D26.S.p[i];
	-- Euro'nun tek ulkelik kuru yok, dolar dunyanin parasi, yaptirim altindaki piyasaya fon giremez, yardimla yasayan devletin kurunu ortaklari tutar, cok kucuk piyasada pozisyon kurulmaz
	if (e.kr == 3 or v[1] < 60 or e.tem > 0 or D26.kod[i] == "USA" or D26.YaptirimYuku(i) >= 3 or D26.YardimPayi(i) >= 50) then return 0, {}; end
	local r, gelismis = D26.RezervAyi(i), v[11] >= 75;
	local l = {
		{ Bol(Sinirla(40 - r, 0, 40), (e.kr ~= 0) and 1 or gelismis and 40 or 2), "rez" },			-- dalgali kurun savunacak bir sozu yok, rezerv yari onemli
		{ (e.kr == 2 and r < 40) and 15 or 0, "kur" },
		{ Sinirla(Bol(e.cap - e.pf, 30), 0, 20), "faiz" },
		{ Sinirla(Bol(e.en - 800, 100), 0, 20), "enf" },
		{ Sinirla(Bol(D26.BorcOrani(i) - v[11], 2), 0, 20), "borc" },
		{ Sinirla(50 - u.m, 0, 15), "huk" },
	};
	local top = Sinirla(Bol(e.sp - 300, 40), 0, 10) - (e.sk == 1 and 30 or 0) - (e.imf > 0 and 20 or 0) - (gelismis and 10 or 0);
	for _, x in ipairs(l) do top = top + x[1]; end
	table.sort(l, function(a, b) if (a[1] == b[1]) then return a[2] < b[2]; end return a[1] > b[1]; end);
	return Sinirla(top, 0, 100), l;
end

-- Aylik kur baskisi (baz puan) ve eriyen rezerv (GSYH yuzdesi x10)
function D26.FonBaski(i) local s = D26.E.p[i].sd; return s == 1 and 250 or s == 2 and 100 or s == 4 and 150 or 0; end
function D26.FonErit(i)
	local e = D26.E.p[i];
	if (e.kr ~= 1 and e.kr ~= 2) then return 0; end
	return Bol((e.sd == 1 and 90 or e.sd == 4 and 45 or 0) * (e.sk == 1 and 1 or 2), 2);
end
function D26.FonRisk(i) local s = D26.E.p[i].sd; return s == 1 and 150 or s == 2 and 200 or s == 3 and -250 or s == 4 and 250 or 0; end
function D26.FonTutari(i) return 2 * D26.Uretim(i); end

---------------------------------------------------------------------
-- Asamalar
---------------------------------------------------------------------
local function Gec(i, s) local e = D26.E.p[i]; e.sd, e.sm = s, D26.FON_AY[s] or 0; end
local function Ayril(i, bekle, olay) local e = D26.E.p[i]; e.sd, e.sm, e.sb = 0, 0, bekle; D26.E.fon = 12; D26.OlayEkle(olay, i); end
function D26.FonTeklif(i, ek) Gec(i, 2); D26.E.p[i].sm = D26.E.p[i].sm + (ek or 0); D26.OlayEkle(D26.OLAY.FON_SART, i); end

-- Sartlar: dalgali kur, kemer sikma, acik sermaye hesabi, bagimsiz ve seffaf kurumlar. Karsiligi hemen gelen para.
local function Kabul(i)
	local e, u = D26.E.p[i], D26.S.p[i];
	D26.Borclan(i, D26.FonTutari(i));
	e.rez = e.rez + D26.Uretim(i);
	e.kr, e.sk, e.du, e.oto, e.af = 0, 0, 0, 1, 0;
	u.d, u.td = Sinirla(u.d + 8, 0, 100), Sinirla(u.td + 4, 0, 90);			-- acik kapidan baskalari da girer
	Itibar(i, -6); Gec(i, 3); D26.OlayEkle(D26.OLAY.FON_KABUL, i);
end
local function Red(i) Itibar(i, 3); Gec(i, 4); D26.OlayEkle(D26.OLAY.FON_RED, i); end

-- Program surerken fonun baglayan maddeleri: faiz, kur rejimi, sermaye, butce, para basma. true: karar burada bitti
function D26.FonUygula(i, x)
	local e, K = D26.E.p[i], D26.FON_KODU;
	if (x == K.KABUL or x == K.RED) then
		if (e.sd == 2) then if (x == K.KABUL) then Kabul(i); else Red(i); end end
		return true;
	elseif (x == K.BOZ) then
		if (e.sd == 3) then e.du = (e.imf > 0) and 0 or 1; Itibar(i, 4); Gec(i, 4); D26.OlayEkle(D26.OLAY.FON_BOZDU, i); end
		return true;
	end
	return e.sd == 3 and D26.FonKilit(x);
end
function D26.FonKilit(x) return x <= 13; end

local function Ilerle(i)
	local e, u = D26.E.p[i], D26.S.p[i];
	e.sm = e.sm - 1;
	if (e.sd == 1) then
		if (e.tem > 0) then D26.FonTeklif(i); return; end
		local k = D26.Kirilganlik(i);
		if (k < BIRAK) then Itibar(i, 4); Ayril(i, 36, D26.OLAY.FON_YENILDI);
		elseif (e.sm <= 0) then D26.FonTeklif(i); end
	elseif (e.sd == 2) then if (e.sm <= 0) then Red(i); end				-- cevapsiz kalan teklif reddedilmis sayilir
	elseif (e.sd == 3) then
		u.d = Sinirla(u.d + 2, 0, 85);
		if (e.sm % 6 == 0) then u.k, u.tk = Sinirla(u.k + 1, 0, 95), Sinirla(u.tk + 1, 0, 95); end	-- acilan kurumlar devleti kalici olarak guclendirir
		if (e.sm <= 0) then if (e.imf == 0) then e.du = 1; end Ayril(i, 60, D26.OLAY.FON_BITTI); end
	elseif (e.sm <= 0) then Ayril(i, 36, D26.OLAY.FON_GITTI); end
end

function D26.FonAy()
	local E, hedef, enk, mesgul = D26.E, -1, 0, false;
	if (E.fon > 0) then E.fon = E.fon - 1; end
	for i = 0, BUYUK - 1 do
		local e = E.p[i];
		if (e and D26.S.p[i]) then
			if (not Ayakta(i)) then e.sd, e.sm = 0, 0;
			elseif (e.sd > 0) then if (e.sd ~= 3) then mesgul = true; end Ilerle(i);
			elseif (e.sb > 0) then e.sb = e.sb - 1;
			else local k = D26.Kirilganlik(i); if (k > enk) then hedef, enk = i, k; end end
		end
	end
	if (not mesgul and E.fon == 0 and enk >= ESIK and Game.Rand(100, "D26 fon") < enk - 20) then Gec(hedef, 1); D26.OlayEkle(D26.OLAY.FON, hedef); end
end

-- Yapay zeka: saldirida faiz artirir, sikisirsa sermaye kontrolu koyar; teklifi ihtiyacina gore kabul eder
function D26.FonYapayZeka(i)
	local e, v = D26.E.p[i], D26_V.eko[D26.kod[i]];
	if (e.sd == 1) then
		e.pf = Sinirla(e.pf + 2 * D26.FaizAdimi(e.pf), 0, math.max(e.pf, e.cap + 1200));
		if (e.sk == 0 and v[11] < 75 and e.imf == 0 and D26.RezervAyi(i) < 20 and Game.Rand(100, "D26 kontrol") < 30) then e.sk = 1; e.cap = e.cap + 100; end
	elseif (e.sd == 2) then
		local ister = 25 + Bol(e.sp, 20) + math.max(0, 30 - D26.RezervAyi(i)) + (D26.PiyasaKapali(i) and 30 or 0) - (D26.S.p[i].m < 35 and 20 or 0);
		D26.FonUygula(i, Game.Rand(100, "D26 fon cevabi") < ister and D26.FON_KODU.KABUL or D26.FON_KODU.RED);
	elseif (e.sd == 0 and e.sk == 1 and v[10] == 0 and e.sp < 300 and D26.RezervAyi(i) >= 30) then e.sk = 0; end
end

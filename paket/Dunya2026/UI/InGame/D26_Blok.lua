-- Dunya 2026: ITTIFAKLAR (NATO, Avrupa Birligi, OPEC+ ve Hurmuz)
-- Uyelik D26.W.uye icindedir ve degisir: girmek butun uyelerin onayina baglidir, cikmak tek ulkenin kararidir ama suresi vardir.
-- Onergeler iki ay acik kalir. NATO'da susmak onaydir (sessizlik usulu), AB Konseyi'nde susmak cekimserliktir; ret veren tek uye oybirligini bozar.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local Sinirla, Bol, Zar, Ayakta, Savasta, Siyasi, Yuru = D26.Sinirla, D26.Bol, D26.Zar, D26.Ayakta, D26.Savasta, D26.Siyasi, D26.Yuru;
local BUYUK_UYE = { AB = { "DEU", "FRA", "ITA", "ESP", "POL", "AUT", "GRC" }, OPEC = { "SAU", "IRQ", "IRN", "LBY", "RUS", "AZE" } };
local KUCUK_UYE = { NATO = { "CAN", "PRT", "BEL", "NLD", "NOR", "DNK", "SWE", "BLT", "CZE", "ROU", "BGR", "HRV" },
	AB = { "BEL", "NLD", "PRT", "DNK", "SWE", "BLT", "CZE", "ROU", "BGR", "HRV", "IRL", "CYP" }, OPEC = { "KWT", "KAZ", "DZA", "OMN" } };
D26.ADAY = { NATO = { "UKR", "GEO", "AUT", "IRL", "CHE", "CYP", "SRB", "AZE" }, AB = { "UKR", "SRB", "GEO", "TUR", "GBR", "ARM" } };
D26.CIKIS_AY = { NATO = 12, AB = 24, OPEC = 1 };		-- NATO Antlasmasi 13. madde, AB Antlasmasi 50. madde
-- AB Konseyi'nde nitelikli cogunluk: uyelerin yuzde 55'i ve nufusun yuzde 65'i (milyon kisi)
local NUFUS = { DEU = 84, FRA = 68, ITA = 59, ESP = 49, POL = 37, ROU = 22, NLD = 18, BEL = 12, CZE = 26, SWE = 11, PRT = 11, GRC = 10, AUT = 9, HRV = 4, DNK = 6, BLT = 6, IRL = 5, BGR = 6, CYP = 1, TUR = 86, UKR = 33, GBR = 69, SRB = 7, GEO = 4, ARM = 3 };
D26.SANDALYE = 720;
local MECLIS_SECIM, MECLIS_ARA = 29, 60;			-- Haziran 2029
local OPEC_AGIRLIK = { SAU = 3, RUS = 3 };
local YOLU = { SRB = 55, GEO = 25, ARM = 15 };			-- kucuk adaylarin AB yolunda aldigi mesafe
local TERS = { TUR = { GRC = 40, AUT = 30, FRA = 20, DEU = 15 }, AZE = { FRA = 45, GRC = 40 } };	-- adaya kalici cekince
D26.TIP = { NATO = { KABUL = 1, HARCAMA = 2, UKRAYNA = 3 }, AB = { YAPTIRIM = 1, SAVUNMA = 2, BORC = 3, KABUL = 4, YENILEME = 5 } };
local BLOKNO = { NATO = 1, AB = 2, OPEC = 3 };

function D26.Uye(b, i) return i ~= nil and D26.W ~= nil and D26.W.uye[b][i] == true; end
function D26.UyeListesi(b) local l = {}; for _, i in ipairs(D26.Anahtarlar(D26.W.uye[b])) do if (Players[i]:IsAlive()) then l[#l + 1] = i; end end return l; end
local function Kod(k) return D26.no[k]; end

function D26.BlokKur()
	local W = D26.W;
	for _, b in ipairs(D26.BLOKLAR) do
		for _, k in ipairs(b == "NATO" and D26_V.nato or BUYUK_UYE[b]) do if (Kod(k)) then W.uye[b][Kod(k)] = true; end end
		for _, k in ipairs(KUCUK_UYE[b]) do if (Kod(k)) then W.uye[b][Kod(k)] = true; end end
	end
	for k, x in pairs({ UKR = { 30, 1 }, TUR = { 35, 1 } }) do if (Kod(k) and W.p[Kod(k)]) then W.p[Kod(k)].ab, W.p[Kod(k)].ai = x[1], x[2]; end end
	if (Kod("IRQ") and W.p[Kod("IRQ")]) then W.p[Kod("IRQ")].oh = 1; end
end

---------------------------------------------------------------------
-- Onergeler
---------------------------------------------------------------------
function D26.OnergeAc(b, tip, hedef, oneren)
	local W = D26.W;
	if (W.on[b]) then return false; end
	W.on[b] = { tip = tip, hedef = hedef or -1, ay = 2, oneren = oneren or -1, oy = {} };
	if (oneren and oneren >= 0 and D26.Uye(b, oneren)) then W.on[b].oy[oneren] = 1; end
	local insan = false;									-- alti ayda bir gelen rutin uzatma ancak oy verecek bir insan varsa haber olur
	for i = 0, BUYUK - 1 do if (W.uye[b][i] and Players[i]:IsHuman()) then insan = true; end end
	if (insan or not (b == "AB" and tip == D26.TIP.AB.YENILEME)) then D26.OlayEkle(D26.OLAY.ONERGE, BLOKNO[b] * 10 + tip, hedef or -1, oneren or -1); end
	return true;
end
-- Birligin h'ye yaptirimi var mi (buyuk uyelerin cogu ambargo uyguluyor)
function D26.BirlikYaptirimi(h)
	local n, var = 0, 0;
	for _, i in ipairs(D26.UyeListesi("AB")) do if (i < BUYUK) then n = n + 1; if (D26.E.amb[i * 100 + h]) then var = var + 1; end end end
	return n > 0 and 2 * var >= n;
end
local function Agi(i, k) local j = Kod(k); return j and D26.S.p[i] and D26.S.p[i].ag[j] or 0; end
local function Savasan(h) return Teams[Players[h]:GetTeam()]:GetAtWarCount(true) > 0; end

-- Bir uyenin egilimi: 1 evet, 0 cekimser, -1 hayir. Ekran da bunu gosterir; oylama gunu ayni hesap sonucu belirler.
function D26.Egilim(b, o, i)
	local W, k, h = D26.W, D26.kod[i], o.hedef;
	local hk, T = D26.kod[h], D26.TIP[b];
	if (i >= BUYUK) then										-- kucuk uyeler: hamisi oneren ulkeyse onunla oy verir
		local dost = o.oneren >= 0 and o.oneren < BUYUK and Players[i]:IsAllies(o.oneren);
		if (hk == "CYP" or (hk == "TUR" and k == "CYP")) then return (k == "CYP" and hk == "TUR" and W.im ~= 2) and -1 or 1; end
		if (k == "CZE" and (hk == "UKR" or (b == "NATO" and o.tip == T.UKRAYNA) or (b == "AB" and (o.tip == T.YENILEME or (o.tip == T.YAPTIRIM and hk == "RUS")) and W.tir < 40))) then
			local rus = Kod("RUS"); if (dost or o.tip == T.YENILEME) then return (rus and Players[i]:IsAllies(rus)) and -1 or 0; end return -1;	-- Bratislava ve Budapeste'nin cekinceleri
		end
		if (b == "AB" and o.tip == T.BORC and (k == "NLD" or k == "DNK" or k == "SWE")) then return (W.tir >= 70 or W.ct > 0) and 0 or -1; end
		if (b == "AB" and o.tip == T.SAVUNMA and k == "IRL") then return -1; end
		return 1;
	end
	local u, sag = D26.S.p[i], D26.SagIktidar(i);
	local p = h >= 0 and D26.IliskiPuani(i, h) or 0;
	if (h >= 0 and h < BUYUK and (u.ag[h] or 0) >= 50 and not (o.tip == T.KABUL)) then return -1; end		-- hedefin icerideki agi
	if (b == "NATO") then
		if (o.tip == T.KABUL) then
			if (Savasan(h) and k ~= "POL" and k ~= "GBR") then return -1; end			-- savastaki ulkeyi almak savasa girmektir
			if (hk == "CYP" and k == "TUR") then return -1; end
			if ((hk == "UKR" or hk == "GEO") and (Agi(i, "RUS") >= 40 or (sag and D26.SagRusyaci(i)) or (k == "USA" and u.iktidar == 1))) then return -1; end
			p = p + (TERS[hk] and TERS[hk][k] or 0);
			return p >= 20 and -1 or p <= 0 and 1 or 0;
		elseif (o.tip == T.HARCAMA) then return u.kriz >= 60 and -1 or (D26.E.p[i].sp >= 300 or k == "ESP") and 0 or 1;
		end
		if (Agi(i, "RUS") >= 40 or (sag and D26.SagRusyaci(i))) then return -1; end
		return (k == "TUR" or (k == "USA" and u.iktidar == 1)) and 0 or 1;
	end
	if (o.tip == T.YAPTIRIM) then
		if (sag and hk == "RUS" and D26.SagRusyaci(i)) then return D26.BirlikYaptirimi(h) and 1 or -1; end
		if (D26.BirlikYaptirimi(h)) then return p >= 60 and -1 or p <= 0 and 1 or 0; end						-- kaldirma onergesi
		return p <= -40 and -1 or (p >= 20 or i == o.oneren) and 1 or 0;
	elseif (o.tip == T.YENILEME) then return ((sag and D26.SagRusyaci(i) and u.kriz >= 25) or Agi(i, "RUS") >= 45) and -1 or 1;
	elseif (o.tip == T.SAVUNMA) then return (k == "AUT" or (sag and D26.SagRusyaci(i))) and -1 or (W.tir >= 35 or not D26.Uye("NATO", Kod("USA"))) and 1 or 0;
	elseif (o.tip == T.BORC) then
		if (sag) then return D26.BorcOrani(i) >= 100 and 0 or -1; end
		return D26.BorcOrani(i) >= 90 and 1 or (k == "POL" or W.tir >= 70 or W.ct > 0) and 1 or (k == "DEU" and W.tir >= 55) and 0 or -1;
	end
	if (sag) then return -1; end								-- genisleme
	p = p + (TERS[hk] and TERS[hk][k] or 0);
	return p >= 10 and -1 or (Savasan(h) and k ~= "POL") and 0 or 1;
end

-- Avrupa Parlamentosu'nda evet sayisi: merkez neredeyse butun, asiri sag onergeye gore, geri kalanin yarisi
function D26.MeclisOyu(tip)
	local W, T = D26.W, D26.TIP.AB;
	local sag = tip == T.SAVUNMA and 25 or tip == T.KABUL and 10 or 0;
	return Bol(W.pm * 92, 100) + Bol(W.ps * sag, 100) + Bol((D26.SANDALYE - W.pm - W.ps) * 45, 100);
end
-- Sayim: { evet, hayir, cekimser, ret verenler, evet nufusu, toplam nufus }
function D26.Sayim(b, o)
	local r = { evet = 0, hayir = 0, cek = 0, ret = {}, nufus = 0, top = 0, n = 0 };
	for _, i in ipairs(D26.UyeListesi(b)) do
		local v = o.oy[i];
		if (v == nil) then if (Players[i]:IsHuman()) then v = b == "NATO" and 1 or 0; else v = D26.Egilim(b, o, i); end end
		local w = NUFUS[D26.kod[i]] or 5;
		r.n, r.top = r.n + 1, r.top + w;
		if (v == 1) then r.evet = r.evet + 1; r.nufus = r.nufus + w; elseif (v == -1) then r.hayir = r.hayir + 1; r.ret[#r.ret + 1] = i; else r.cek = r.cek + 1; end
	end
	return r;
end
function D26.OybirligiMi(b, tip) return b == "NATO" or not (tip == D26.TIP.AB.SAVUNMA or tip == D26.TIP.AB.BORC); end
-- Sonuc: 500 kabul, 600 cogunluk yok, 700 meclis reddetti, yoksa ret veren ilk uyenin numarasi
function D26.OnergeSonucu(b, o)
	local r = D26.Sayim(b, o);
	if (D26.OybirligiMi(b, o.tip)) then if (#r.ret > 0) then return r.ret[1], r; end
	elseif (r.evet * 100 < r.n * 55 or r.nufus * 100 < r.top * 65) then return 600, r; end
	if (b == "AB" and o.tip >= 2 and o.tip <= 4 and 2 * D26.MeclisOyu(o.tip) <= D26.SANDALYE) then return 700, r; end
	return 500, r;
end

local function Gir(b, i)
	local W = D26.W;
	W.uye[b][i] = true; W.ayr[b][i] = nil;
	if (b == "AB" and W.p[i]) then W.p[i].ab, W.p[i].ai = 0, 0; end
	if (b == "NATO") then
		local k = D26.kod[i];
		W.nb = Sinirla(W.nb + 4, 0, 100); W.tir = Sinirla(W.tir + (k == "UKR" and 35 or k == "GEO" and 25 or 5), 0, 100);
		D26.NatoKur();
	end
	D26.OlayEkle(D26.OLAY.BLOK_GIRDI, BLOKNO[b], i);
end
local function Cik(b, i)
	local W, k = D26.W, D26.kod[i];
	W.uye[b][i] = nil; W.ayr[b][i] = nil;
	if (W.on[b]) then W.on[b].oy[i] = nil; end
	if (b == "NATO") then W.nb = Sinirla(W.nb - (k == "USA" and 35 or 10), 0, 100); D26.NatoKur();
	elseif (b == "AB" and W.p[i]) then
		local e = D26.E.p[i];
		W.p[i].ab = -36;										-- uc yillik gecis sancisi
		if (e.kr == 3) then e.kr = 0; e.kur = Bol(e.kur, 10) * 12; e.en = e.en + 300; Siyasi(i, "kriz", 10); end	-- euro'dan da cikar
		for j = 0, BUYUK - 1 do if (D26.Uye("AB", j) and D26.S.p[j]) then Siyasi(j, "kriz", 2); end end
	elseif (b == "OPEC") then W.p[i].oh = 0; end
	D26.OlayEkle(D26.OLAY.BLOK_CIKTI, BLOKNO[b], i);
end
D26.BlokCik = Cik;

local function Uygula(b, o)
	local W, T, h = D26.W, D26.TIP[b], o.hedef;
	if (o.tip == T.KABUL) then if (Players[h]:IsAlive()) then Gir(b, h); end
	elseif (o.tip == T.HARCAMA) then W.nh = 24; W.nb = Sinirla(W.nb + 4, 0, 100);
	elseif (o.tip == T.UKRAYNA) then W.ua = Sinirla(W.ua + 30, 0, 200); W.tir = Sinirla(W.tir + 10, 0, 100); D26.UkraynayaBirlik(2);
	elseif (o.tip == T.YAPTIRIM) then
		local var = D26.BirlikYaptirimi(h);
		for _, i in ipairs(D26.UyeListesi(b)) do if (i < BUYUK and i ~= h) then D26.E.amb[i * 100 + h] = (not var) or nil; end end
	elseif (o.tip == T.SAVUNMA) then W.es = 24;
	elseif (o.tip == T.BORC) then W.eb = 24; end
end
local function Sonuclandir(b)
	local W = D26.W;
	local o = W.on[b];
	W.on[b] = nil;
	if (o.hedef >= 0 and not Players[o.hedef]:IsAlive()) then return; end
	local s = D26.OnergeSonucu(b, o);
	if (s ~= 500 or not (b == "AB" and o.tip == D26.TIP.AB.YENILEME)) then D26.OlayEkle(D26.OLAY.ONERGE_SONUC, BLOKNO[b] * 10 + o.tip, o.hedef, s); end
	if (s == 500) then if (o.tip ~= D26.TIP.AB.YENILEME or b ~= "AB") then Uygula(b, o); end
	elseif (b == "AB" and o.tip == D26.TIP.AB.YENILEME) then
		for _, i in ipairs(D26.UyeListesi(b)) do if (i < BUYUK) then D26.E.amb[i * 100 + o.hedef] = nil; end end
	elseif (b == "NATO") then W.nb = Sinirla(W.nb - 3, 0, 100); end
end

---------------------------------------------------------------------
-- NATO: birlik (cohesion) ve 5. madde
---------------------------------------------------------------------
-- Bir uyenin 5. maddeye katilma ihtimali. Baskentlerin hukumeti ve ittifakin birligi belirler; Washington'un agirligi ayridir.
function D26.Madde5Katilim(c)
	local W, u = D26.W, D26.S.p[c];
	if (D26.kod[c] == "USA") then return Sinirla((u.iktidar == 1 and 55 or 85) + Bol(W.nb - 50, 2) + (W.pc - 2) * -5, 10, 98); end
	return Sinirla(92 + Bol(W.nb - 50, 3) - (D26.SagIktidar(c) and D26.SagRusyaci(c) and 40 or 0), 10, 98);
end
local function BirlikHedefi()
	local W, n = D26.W, 62;
	if (not D26.Uye("NATO", Kod("USA"))) then n = n - 30; elseif (D26.S.p[Kod("USA")].iktidar == 1) then n = n - 10; else n = n + 8; end
	for i = 0, BUYUK - 1 do if (D26.Uye("NATO", i) and Ayakta(i)) then
		if (D26.SagIktidar(i) and D26.SagRusyaci(i)) then n = n - 8; end
		if (W.ayr.NATO[i]) then n = n - 6; end
		if (W.p[i].ks >= 60) then n = n - 4; end
	end end
	return Sinirla(n + Bol(W.tir, 8) + (W.nh > 0 and 4 or 0), 5, 95);
end
-- Aday ittifaka girmek istiyor mu (insan oyuncu kendi dugmesinden basvurur)
function D26.NatoIster(h)
	if (h == nil or not Players[h]:IsAlive() or Players[h]:IsHuman() or D26.Uye("NATO", h)) then return false; end
	local k = D26.kod[h];
	return k == "UKR" or k == "CYP" or (k == "GEO" and D26.W.tir >= 30) or ((k == "AUT" or k == "IRL") and D26.W.tir >= 70) or (k == "CHE" and D26.W.tir >= 85) or false;
end

---------------------------------------------------------------------
-- AB: katilim yolu
---------------------------------------------------------------------
function D26.AbYolu(h)
	local w = D26.W.p[h];
	if (w) then return math.max(0, w.ab); end
	return Sinirla((YOLU[D26.kod[h]] or 0) + Bol(D26.S.tur, 2), 0, 100);
end
function D26.AbHizi(i)										-- muzakere fasillari: hukuk, kurumlar, komsularla baris
	local u, k = D26.S.p[i], D26.kod[i];
	if (k == "GBR") then return 4; end
	local n = (u.k >= 60 and 1 or 0) + (u.m >= 50 and 1 or 0) + (D26.W.p[i].cn < 30 and 0 or -1);
	if (k == "TUR") then return D26.W.im == 2 and n + 2 or D26.W.im == 0 and -1 or n - 1; end	-- hapisteki rakip dosyayi dondurur
	if (k == "UKR") then return n + (D26.W.don == 3 and 2 or 1); end
	return n;
end

---------------------------------------------------------------------
-- OPEC+: kota, delme, fiyat savasi; Hurmuz'de mayin, navlun, stratejik rezerv
---------------------------------------------------------------------
function D26.KotaEgilimi(i)									-- 1 kis, 2 tut, 3 ac
	local w, f = D26.W.p[i], D26.E.petrol;
	if (Players[i]:IsHuman() and w.op > 0) then return w.op; end
	local alt, ust = 930, 1300;
	if (D26.kod[i] == "RUS") then alt, ust = 1040, 1500; elseif (D26.kod[i] == "SAU" and D26.Hami(i) and D26.W.pc >= 2) then alt, ust = 900, 1220; end
	return f < alt and 1 or f > ust and 3 or 2;
end
-- Bir petrol akisinin arz carpani (yuzde): kota, delme, OPEC disi uretim, Ukrayna'ya giden yardimda destek duzeyi
function D26.AkisCarpani(f)
	local W = D26.W;
	if (not W) then return 100; end
	if (f[3] == "AID") then return f[2] == "UKR" and W.ua or 100; end
	if (f[3] ~= "OIL") then return 100; end
	local a = Kod(f[1]);
	if (a and W.uye.OPEC[a]) then return D26.kod[a] == "IRN" and 100 or 100 + W.ok + (W.p[a] and W.p[a].oh == 1 and 10 or 0); end		-- Iran kotadan muaf
	return (f[1] == "ARE") and 104 or W.sh;
end
function D26.ArzEki() local W = D26.W; return W and (W.rs > 0 and 45 or 0) - (W.os > 0 and 55 or 0) or 0; end
function D26.TahilEki() local W = D26.W; return W and (W.gs > 0 and -90 or 0) or 0; end

local function OpecToplanti()
	local W, n, agir = D26.W, 0, 0;
	for _, i in ipairs(D26.UyeListesi("OPEC")) do
		if (i < BUYUK and D26.kod[i] ~= "IRN") then local w = OPEC_AGIRLIK[D26.kod[i]] or 1; agir = agir + w; n = n + w * (D26.KotaEgilimi(i) - 2); end
	end
	if (agir == 0) then W.ok = 0; return; end
	local once = W.ok;
	if (W.fs == 0) then if (2 * n >= agir) then W.ok = math.min(15, W.ok + 3); elseif (-2 * n >= agir) then W.ok = math.max(-20, W.ok - 4); end end
	if (W.ok ~= once) then D26.OlayEkle(D26.OLAY.OPEC_KARAR, W.ok, once); end
end
local function PetrolAy()
	local W, E, tur = D26.W, D26.E, D26.S.tur;
	for _, a in ipairs({ "os", "gs", "rs", "fs", "nh", "es", "eb", "gc", "ct", "dt" }) do if (W[a] > 0) then W[a] = W[a] - 1; end end
	if (W.fs == 0 and W.ok > 5 and tur % 3 == 0) then W.ok = W.ok - 3; end
	if (W.st < 100 and W.rs == 0 and E.petrol < 1080) then W.st = W.st + 1; end
	W.sh = Yuru(W.sh, Sinirla(100 + Bol(E.petrol - 1000, 40), 88, 115), 1);			-- kaya petrolu fiyati yavas izler
	W.mn = math.max(0, W.mn - 4);
	local hur, bab = D26.BogazAcikligi("HUR"), D26.BogazAcikligi("BAB");
	W.nv = W.nv + Bol(Sinirla(1000 + (75 - math.min(75, hur)) * 16 + (60 - math.min(60, bab)) * 6 + (W.ct > 0 and 500 or 0) + (W.mn > 0 and 200 or 0), 1000, 3000) - W.nv, 3);
	if (tur % 3 == 2) then OpecToplanti(); end
	-- Kotayi delenler: yakalanan uyari alir, delenler cogalirsa Riyad musluklari acar
	local delen, sau = 0, Kod("SAU");
	for _, i in ipairs(D26.UyeListesi("OPEC")) do
		if (i < BUYUK and W.p[i].oh == 1) then delen = delen + 1; if (tur % 3 == 1 and W.ok < 0 and Zar(20, "D26 kota delme")) then D26.OlayEkle(D26.OLAY.OPEC_HILE, i); end end
	end
	if (sau and D26.Uye("OPEC", sau) and W.fs == 0 and delen >= 3 and E.petrol < 1150 and Zar(20, "D26 fiyat savasi")) then W.fs, W.ok = 6, 15; D26.OlayEkle(D26.OLAY.OPEC_SAVAS, sau); end
	-- Dunya enflasyonu: ekonomilerin buyuklugune gore ortalama; tek ulkenin cokusu olcuyu bozmasin diye yuzde 40'ta kesilir
	local top, w = 0, 0;
	for i = 0, BUYUK - 1 do local e = E.p[i]; if (e and Ayakta(i)) then local g = math.max(1, Bol(D26_V.eko[D26.kod[i]][1], 100)); w = w + g; top = top + g * math.min(4000, e.en); end end
	if (w > 0) then W.en = Bol(top, w); end
end

---------------------------------------------------------------------
-- Ay basi
---------------------------------------------------------------------
function D26.BlokAy()
	local W, tur = D26.W, D26.S.tur;
	for _, b in ipairs(D26.BLOKLAR) do
		for _, i in ipairs(D26.Anahtarlar(W.uye[b])) do if (not Players[i]:IsAlive()) then W.uye[b][i] = nil; if (b == "NATO") then D26.NatoKur(); end end end
		for _, i in ipairs(D26.Anahtarlar(W.ayr[b])) do W.ayr[b][i] = W.ayr[b][i] - 1; if (W.ayr[b][i] <= 0) then Cik(b, i); end end
		if (W.on[b]) then W.on[b].ay = W.on[b].ay - 1; if (W.on[b].ay <= 0) then Sonuclandir(b); end end
	end
	-- Avrupa Birligi
	for i = 0, BUYUK - 1 do
		local w = W.p[i];
		if (w and Ayakta(i)) then
			if (w.ab < 0) then w.ab = w.ab + 1;
			elseif (w.ai == 1 and not D26.Uye("AB", i) and tur % 3 == 0) then w.ab = Sinirla(w.ab + D26.AbHizi(i), 0, 100); end
		end
	end
	local rus = D26.Kisi("RUS");
	if (tur > 0 and tur % 6 == 0 and rus and D26.BirlikYaptirimi(rus)) then
		if (W.on.AB) then Sonuclandir("AB"); end					-- masadaki onerge zirvede hemen oylanir
		D26.OnergeAc("AB", D26.TIP.AB.YENILEME, rus, -1);				-- yaptirimlar alti ayda bir oybirligiyle uzatilir
	elseif (tur % 6 == 4 and not W.on.AB) then								-- haziran ve aralik zirveleri
		for _, k in ipairs(D26.ADAY.AB) do
			local h = Kod(k);
			if (h and Players[h]:IsAlive() and not D26.Uye("AB", h) and D26.AbYolu(h) >= 100 and (h >= BUYUK or W.p[h].ai == 1)) then D26.OnergeAc("AB", D26.TIP.AB.KABUL, h, -1); break; end
		end
	end
	if (tur >= MECLIS_SECIM and (tur - MECLIS_SECIM) % MECLIS_ARA == 0) then
		local n, top = 0, 0;
		for i = 0, BUYUK - 1 do if (D26.Uye("AB", i) and Ayakta(i)) then local f = NUFUS[D26.kod[i]]; n = n + f; top = top + f * W.p[i].as; end end
		if (n > 0) then
			local eski = W.ps;
			W.ps = Sinirla(60 + Bol(5 * top, n), 90, 380); W.pm = Sinirla(D26.SANDALYE - 75 - W.ps, 200, 600);
			D26.OlayEkle(D26.OLAY.AB_SECIM, W.ps, eski);
		end
	end
	-- NATO: her temmuz zirve
	W.nb = Yuru(W.nb, BirlikHedefi(), 1);
	for i = 0, BUYUK - 1 do
		local w = W.p[i];
		if (w and w.m5 > 0) then
			w.m5 = w.m5 - 1;
			if (not Ayakta(i) or w.mb < 0 or not Players[w.mb]:IsAlive() or Savasta(i, w.mb)) then w.m5, w.mb = 0, -1;
			elseif (w.m5 == 0) then W.nb = Sinirla(W.nb - (D26.kod[i] == "USA" and 30 or 10), 0, 100); D26.OlayEkle(D26.OLAY.MADDE5_SESSIZ, i, w.mb); w.mb = -1; end
		end
	end
	if (tur % 12 == 6) then
		D26.OlayEkle(D26.OLAY.NATO_ZIRVE, W.nb);
		if (not W.on.NATO) then
			local ukr = D26.Kisi("UKR");
			if (ukr and D26.NatoIster(ukr) and not Savasan(ukr)) then D26.OnergeAc("NATO", 1, ukr, Kod("POL"));
			elseif (W.nh == 0 and W.tir >= 30) then D26.OnergeAc("NATO", 2, -1, D26.Uye("NATO", Kod("USA")) and Kod("USA") or -1); end
		end
	end
	PetrolAy();
end

function D26.BlokPuani(a, b)
	local W, s = D26.W, 0;
	local eskiA, eskiB = D26.EskiNato(a), D26.EskiNato(b);
	local simdi = W.uye.NATO[a] and W.uye.NATO[b];
	if (simdi and not (eskiA and eskiB)) then s = s - 25; elseif (eskiA and eskiB and not simdi) then s = s + 25; end
	if (W.uye.AB[a] and W.uye.AB[b]) then s = s - 10; end
	if (W.uye.OPEC[a] and W.uye.OPEC[b]) then s = s - 5; end
	return s;
end
local ESKI = nil;
function D26.EskiNato(i) if (not ESKI) then ESKI = {}; for _, k in ipairs(D26_V.nato) do ESKI[k] = true; end end return ESKI[D26.kod[i] or ""] == true; end

-- Ekonomiye yansima: buyume (yillik baz puan), risk primi, ithal fiyat baskisi (baz puan)
local EURO = { DEU = true, FRA = true, ITA = true, ESP = true, AUT = true, GRC = true, POL = true };
local function Ithalci(i) local l = D26_V.ithal[D26.kod[i]]; return l ~= nil and l.OIL ~= nil and D26.kod[i] ~= "USA"; end
function D26.BlokBuyume(i)
	local W, w = D26.W, D26.W.p[i];
	local ab, n = D26.Uye("AB", i), 0;
	if (w.ab < 0) then n = n - 160; elseif (EURO[D26.kod[i]] and not ab) then n = n - 40; elseif (ab and not EURO[D26.kod[i]]) then n = n + 60; end
	if (ab and W.eb > 0) then n = n + 30; end
	if (ab and W.es > 0) then n = n - 10; end
	if (W.nh > 0 and D26.Uye("NATO", i)) then n = n - 15; end
	if (Ithalci(i)) then n = n - Bol(D26.E.petrol - 1000, 12); end
	return n - Bol(W.nv - 1000, 25);
end
function D26.BlokRisk(i)
	local W, w, n = D26.W, D26.W.p[i], 0;
	if (w.ab < 0) then n = n + 180; end
	if (W.eb > 0 and D26.Uye("AB", i)) then n = n - 80; end
	if (D26.EskiNato(i) and D26.kod[i] ~= "USA" and not (D26.Uye("NATO", i) and D26.Uye("NATO", Kod("USA")))) then n = n + 50; end
	return n;
end
function D26.DunyaFiyat(i) if (not D26.W) then return 0; end return Bol((D26.W.nv - 1000) * (Ithalci(i) and 2 or 1), 12); end
function D26.DunyaBuyume(i) if (not D26.W) then return 0; end return D26.BlokBuyume(i) + D26.GucBuyume(i); end
function D26.DunyaRisk(i) if (not D26.W) then return 0; end return D26.BlokRisk(i) + D26.GucRisk(i); end

---------------------------------------------------------------------
-- Kararlar
---------------------------------------------------------------------
local K = D26.KARARLAR;
local O = D26.OLAY;
local function Ayril(b, i)
	local W = D26.W;
	if (W.ayr[b][i]) then W.ayr[b][i] = nil; D26.OlayEkle(O.BLOK_VAZGEC, BLOKNO[b], i);
	else W.ayr[b][i] = D26.CIKIS_AY[b]; D26.OlayEkle(O.BLOK_HABER, BLOKNO[b], i); if (b == "NATO") then W.nb = Sinirla(W.nb - 5, 0, 100); end end
end
local function Adayda(b, i) for _, k in ipairs(D26.ADAY[b]) do if (D26.kod[i] == k) then return true; end end return false; end
K.NUYE = { olur = function(i) return D26.Uye("NATO", i) or (D26.W.on.NATO == nil and (D26.EskiNato(i) or Adayda("NATO", i))); end,
	yap = function(i) if (D26.Uye("NATO", i)) then Ayril("NATO", i); else D26.OnergeAc("NATO", 1, i, i); end end };
K.NONERGE = { olur = function(i, n) return D26.Uye("NATO", i) and D26.W.on.NATO == nil and (n == 1 and D26.W.nh == 0 or n == 2 and D26.Kisi("UKR") ~= nil); end,
	yap = function(i, n) D26.OnergeAc("NATO", n + 1, n == 2 and D26.Kisi("UKR") or -1, i); end };
local function Oy(b) return { olur = function(i, n) local o = D26.W.on[b]; return o ~= nil and D26.Uye(b, i) and o.oy[i] ~= (n == 1 and 1 or -1); end,
	yap = function(i, n) D26.W.on[b].oy[i] = n == 1 and 1 or -1; end }; end
K.NOY, K.AOY = Oy("NATO"), Oy("AB");
K.NDAVET = { olur = function(i, n) local h = Kod(D26.ADAY.NATO[n] or ""); return D26.Uye("NATO", i) and D26.W.on.NATO == nil and D26.NatoIster(h); end,
	yap = function(i, n) D26.OnergeAc("NATO", 1, Kod(D26.ADAY.NATO[n]), i); end };
K.AUYE = { olur = function(i) return D26.Uye("AB", i) or EURO[D26.kod[i]] == true or Adayda("AB", i); end,
	yap = function(i) if (D26.Uye("AB", i)) then Ayril("AB", i); else local w = D26.W.p[i]; w.ai = 1 - w.ai; D26.OlayEkle(O.AB_BASVURU, i, w.ai); end end };
K.AONERGE = { olur = function(i, n) return D26.Uye("AB", i) and D26.W.on.AB == nil and (n == 1 and D26.W.es == 0 or n == 2 and D26.W.eb == 0); end,
	yap = function(i, n) D26.OnergeAc("AB", n + 1, -1, i); end };
K.AKABUL = { olur = function(i, n) local h = Kod(D26.ADAY.AB[n] or ""); return h ~= nil and Players[h]:IsAlive() and D26.Uye("AB", i) and not D26.Uye("AB", h) and D26.W.on.AB == nil and D26.AbYolu(h) >= 100 and (h >= BUYUK or D26.W.p[h].ai == 1); end,
	yap = function(i, n) D26.OnergeAc("AB", 4, Kod(D26.ADAY.AB[n]), i); end };
K.KOTA = { olur = function(i, n) return D26.Uye("OPEC", i) and D26.W.p[i].op ~= n; end, yap = function(i, n) D26.W.p[i].op = n; end };
K.OHILE = { olur = function(i) return D26.Uye("OPEC", i); end, yap = function(i) local w = D26.W.p[i]; w.oh = 1 - w.oh; end };
local URETICI = { SAU = true, IRQ = true, IRN = true, LBY = true, RUS = true, AZE = true, ARE = true, QAT = true };
K.OUYE = { olur = function(i) return URETICI[D26.kod[i]] == true and D26.kod[i] ~= "QAT"; end,
	yap = function(i) if (D26.Uye("OPEC", i)) then Cik("OPEC", i); else D26.W.uye.OPEC[i] = true; D26.OlayEkle(O.BLOK_GIRDI, 3, i); end end };
K.MAYIN = { olur = function(i) return D26.kod[i] == "IRN" and D26.W.mn < 60; end, bedel = function() return 60; end,
	yap = function(i)
		D26.W.mn = Sinirla(D26.W.mn + 45, 0, 90); D26.OlayEkle(O.MAYIN, i, D26.W.mn);
		Siyasi(i, "m", 2);
		for _, k in ipairs({ "SAU", "ARE", "QAT", "IRQ", "USA" }) do local j = D26.Kisi(k); if (j) then Siyasi(j, "kriz", 4); end end
	end };
K.TARAMA = { olur = function(i) return D26.W.mn > 0 and D26_GUC[D26.kod[i]] ~= nil and D26.kod[i] ~= "IRN" and D26.kod[i] ~= "RUS"; end, bedel = function() return 90; end,
	yap = function(i) D26.W.mn = math.max(0, D26.W.mn - 25); D26.OlayEkle(O.TARAMA, i, D26.W.mn); end };
K.MADDE5 = { olur = function(i) local w = D26.W.p[i]; return w.m5 > 0 and w.mb >= 0 and Players[w.mb]:IsAlive() and not Savasta(i, w.mb); end,
	yap = function(i) local w = D26.W.p[i]; local h = w.mb; w.m5, w.mb = 0, -1; D26.SavasAc(i, h); D26.S.savas[i * 100 + h] = true; D26.W.nb = Sinirla(D26.W.nb + 3, 0, 100); D26.OlayEkle(O.MADDE5_SESSIZ, i, h, 1); end };
local UEA = { USA = true, DEU = true, FRA = true, GBR = true, ITA = true, ESP = true, POL = true, AUT = true, GRC = true, TUR = true };
K.REZERV = { olur = function(i) return UEA[D26.kod[i]] == true and D26.W.rs == 0 and D26.W.st >= 25 and D26.E.petrol >= 1100; end, bedel = function(i) return Bol(D26.Uretim(i), 20); end,
	yap = function(i) D26.W.rs, D26.W.st = 3, D26.W.st - 20; D26.OlayEkle(O.REZERV, i, D26.W.st); end };

---------------------------------------------------------------------
-- Yapay zeka
---------------------------------------------------------------------
function D26.BlokYapayZeka(i)
	local W, w, u, e, k, tur = D26.W, D26.W.p[i], D26.S.p[i], D26.E.p[i], D26.kod[i], D26.S.tur;
	local sag, altin = D26.SagIktidar(i), Players[i]:GetGold();
	local rusci = sag and D26.SagRusyaci(i);
	if (D26.Uye("NATO", i)) then
		local ister = (k == "USA" and u.iktidar == 1 and W.nb < 34) or (k == "FRA" and rusci and W.nb < 45) or (k == "TUR" and w.ks >= 85 and w.oz >= 75);
		if (W.ayr.NATO[i]) then if (not ister and Zar(25, "D26 nato vazgec")) then D26.DunyaYap(i, "NUYE"); end
		elseif (ister and Zar(2, "D26 nato cikis")) then D26.DunyaYap(i, "NUYE"); end
	elseif (D26.EskiNato(i) and not sag and w.ks < 50 and Zar(3, "D26 nato donus")) then D26.DunyaYap(i, "NUYE"); end
	if (D26.Uye("AB", i)) then
		local ister = rusci and w.sy >= 10 and w.as >= 38 and (e.by < 50 or W.gc > 0 or W.eb > 0);
		if (W.ayr.AB[i]) then if (not sag) then D26.DunyaYap(i, "AUYE"); end
		elseif (ister and Zar(3, "D26 ab cikis")) then D26.DunyaYap(i, "AUYE"); end
		if (tur % 6 == 2 and not W.on.AB) then
			if ((k == "FRA" or k == "POL" or k == "DEU") and W.es == 0 and not sag and (W.tir >= 50 or not D26.Uye("NATO", Kod("USA")))) then D26.DunyaYap(i, "AONERGE", 1);
			elseif ((k == "ITA" or k == "ESP" or k == "FRA") and W.eb == 0 and e.sp >= 220 and Zar(30, "D26 ortak borc")) then D26.DunyaYap(i, "AONERGE", 2); end
		end
	elseif (EURO[k] and not sag and w.ai == 0 and Zar(3, "D26 ab donus")) then D26.DunyaYap(i, "AUYE");
	elseif (k == "GBR" and w.ai == 0 and u.iktidar == 1 and w.as < 22 and tur > 24 and Zar(2, "D26 ingiltere ab")) then D26.DunyaYap(i, "AUYE"); end
	if (D26.Uye("OPEC", i)) then
		local dar = altin < 250 or u.kriz >= 55;
		if (k ~= "SAU" and k ~= "IRN") then
			if (w.oh == 0 and W.ok < 0 and dar and Zar(8, "D26 kota delmeye basla")) then w.oh = 1; elseif (w.oh == 1 and D26.E.petrol < 850 and Zar(20, "D26 kotaya don")) then w.oh = 0; end
		end
	end
	if (k == "IRN" and W.mn == 0 and altin > 120 and (Savasta(i, D26.no.USA) or Savasta(i, D26.no.ISR)) and Zar(u.m < 35 and 3 or 1, "D26 mayin")) then D26.DunyaYap(i, "MAYIN"); end
	if (W.mn > 0 and altin > 400 and (k == "USA" or k == "GBR" or k == "SAU")) then D26.DunyaYap(i, "TARAMA"); end
	if (k == "USA" and D26.E.petrol >= 1350 and W.st >= 45) then D26.DunyaYap(i, "REZERV"); end
end

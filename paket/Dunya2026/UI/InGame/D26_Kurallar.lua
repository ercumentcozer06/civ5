-- Dunya 2026: ORTAK KURALLAR (ic siyaset, istihbarat, darbe sureci, NATO)
-- Bu dosyadaki her sey iki bilgisayarda ayni sirada, ayni sonucla calismak zorundadir:
--   * rastgelelik yalniz Game.Rand ile, yalniz PlayerDoTurn icinde,
--   * yalniz tam sayi (carpimlar 16 milyonu asmaz),
--   * ekran dili, aktif oyuncu gibi bilgisayara ozel bilgi hesaba girmez.
include("D26_Siyaset");
include("D26_Ekonomi");
include("D26_Program");
include("D26_Gelecek");
include("D26_Fon");

D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;		-- 22
local SEHIR_DEVLETI_SONU = GameDefines.MAX_CIV_PLAYERS - 1;
local EYLEM = 4;
local KARAR = BUYUK * EYLEM;				-- 88
local EN_BUYUK_KOD = KARAR * 4;				-- 4 sira numarasi: siyaset 1..352
local EKO_KARAR = 88;					-- ekonomi ve programlar 353..704 (ayni 10 bit)
local EKO_SON = EN_BUYUK_KOD + 4 * EKO_KARAR;		-- 704
local UC_KARAR = 159;					-- dunya siyaseti 705..1022, 2 sira numarasi
D26.EN_BUYUK_SIYASET = EN_BUYUK_KOD;
local BOSLUK, SERT = " ", "\194\160";			-- normal ve bolunmez bosluk
local DARBE_ARASI = 12;					-- darbe girisiminden sonra ay
D26.EN_AZ_AG = 25;					-- darbe icin en az ag gucu

-- Eylemler. Baska ulkede: 1 hukumeti destekle, 2 muhalefeti destekle, 3 ag kur, 4 darbeyi baslat.
-- Kendi ulkende: 1 halka in, 2 kurumlari guclendir, 3 karsi istihbarat, 4 ordu reformu.
D26.OLAY = { SECIM = 1, DESTEK = 2, IZ = 3, DARBE_OLDU = 4, DARBE_OLMADI = 5, PARA_YOK = 6, DARBE_BEKLE = 7, AG = 8, IC = 9, AG_COKTU = 10, IC_DARBE = 11, ISYAN = 12, MADDE5 = 13, ARABULUCU = 14, SECIM_AYNI = 15,
	AMBARGO = 16, IFLAS = 17, IMF = 18, KUR = 19, HURMUZ = 20, EKO = 21, PIYASA = 22, TAHVIL = 23, KITLIK = 24,
	F35_BASVURU = 25, F35_ALINDI = 26, F35_ASKI = 27, F35_ONAY = 28, F35_BLOK = 29, KAAN = 30, TURAN_BASLA = 31, TURAN_DUR = 32, TURAN_KUR = 33,
	TEKNO_ILK = 34, CIP = 35, ISSIZLIK = 36, AGI = 37,
	FON = 38, FON_SART = 39, FON_KABUL = 40, FON_RED = 41, FON_YENILDI = 42, FON_GITTI = 43, FON_BITTI = 44, FON_BOZDU = 45,
	NUKE = 46, OLU_EL = 47, KARSILIK = 48, SUSTU = 49, SON_CARE = 50, PROGRAM_IFSA = 51, PROGRAM_GIZLI = 52, PROGRAM_DURDU = 53, BOMBA = 54, OLU_EL_KURULDU = 55, SABOTAJ = 56,
	ONERGE = 57, ONERGE_SONUC = 58, BLOK_HABER = 59, BLOK_GIRDI = 60, BLOK_CIKTI = 61, BLOK_VAZGEC = 62, NATO_ZIRVE = 63, AB_SECIM = 64, AB_BASVURU = 65, MADDE5_SOR = 66, MADDE5_SESSIZ = 67,
	OPEC_KARAR = 68, OPEC_SAVAS = 69, OPEC_HILE = 70, MAYIN = 71, TARAMA = 72, REZERV = 73,
	ODAK_DESTEK = 74, TASFIYE = 75, MUHTIRA = 76, SECIM_BUTCE = 77, ORGUT_DESTEK = 78, ORGUT_VURUS = 79, ORGUT_SALDIRI = 80, ORGUT_AYAKLANMA = 81, SUREC = 82, SAG_DESTEK = 83, SAG_IKTIDAR = 84, IMAM = 85, KLIK = 86,
	OZERK = 87, CAATSA = 88, CIN = 89, PALANTIR = 90, PASIFIK = 91, TAYVAN = 92, UKR_YARDIM = 93, UKR_ASKER = 94, UKR_DONMA = 95, HIBRIT = 96, DUNYA = 97,
	BOGAZ = 98, BOGAZRICA = 99, GEMI = 100, EKMEK = 101, KUPA = 102, TAKIM = 103, EVSAHIBI = 104, SOSYAL = 105, HUZUR = 106, SIPARIS = 107, TESLIM = 108, IHRACAT = 109, HAT = 110, LAB = 111, LABKAZA = 112 };
include("D26_Dunya");
include("D26_Nukleer");
include("D26_Blok");
include("D26_Guc");
include("D26_Deniz");
include("D26_Toplum");
include("D26_Sanayi");
D26.S = nil;
D26.durumKaynagi = "new";
D26.kanal = { ad = 0, toplanma = 0 };			-- hangi kanaldan kac karar geldi (olcum)
D26.olayGeldi = nil;					-- ekran kendini buraya baglar

---------------------------------------------------------------------
-- Durum: olusturma, yaziya cevirme, geri okuma
---------------------------------------------------------------------
-- tm, tk, to, td, tkr: gostergenin kendi haline birakilinca dondugu duzey. d1, d2: secim oncesi dis destek, k1, k2: kimden.
-- hami: iktidari getiren yabanci, dusman: darbe girisimi ortaya cikan ulke, rd: rejim zorla degisti (eski dostluk ve dusmanliklar buyuk olcude silinir). sv: baslangictaki savas sayisi. kar: kargasa ayi.
local ALANLAR = { "iktidar", "m", "k", "o", "d", "kriz", "tm", "tk", "to", "td", "tkr", "secim", "d1", "d2", "k1", "k2", "hami", "dusman", "rd", "sv", "kar", "bekle", "sira", "son", "sehir" };

local function YeniUlke(kod)
	local b = D26_SIYASET[kod] or { m = 50, k = 50, o = 70, d = 40, kriz = 20, secim = 0 };
	return { iktidar = 1, m = b.m, k = b.k, o = b.o, d = b.d, kriz = b.kriz, tm = b.m, tk = b.k, to = b.o, td = b.d, tkr = b.kriz, secim = b.secim,
		d1 = 0, d2 = 0, k1 = -1, k2 = -1, hami = -1, dusman = -1, rd = 0, sv = 0, kar = 0, bekle = 0, sira = 0, son = 0, sehir = -1, ad = "", ag = {} };
end

function D26.YeniDurum()
	local S = { tur = -1, oyun = 0, p = {}, kodlar = {}, olaylar = {}, savas = {} };
	for i = 0, BUYUK - 1 do
		if (Players[i]:IsEverAlive()) then
			local u = YeniUlke(D26.kod[i]);
			for kuran, l in pairs(D26_AG) do
				if (D26.no[kuran] and l[D26.kod[i]]) then u.ag[D26.no[kuran]] = l[D26.kod[i]]; end
			end
			u.sv = Teams[Players[i]:GetTeam()]:GetAtWarCount(true);
			S.p[i] = u;
		end
	end
	return S;
end

function D26.Yaz(S)
	local t = { "D26v2", S.tur, S.oyun };
	for i = 0, BUYUK - 1 do
		local u = S.p[i];
		if (u) then
			local s = "P" .. i;
			for _, a in ipairs(ALANLAR) do s = s .. "," .. u[a]; end
			t[#t + 1] = s .. "," .. (string.gsub(u.ad, "[|,]", " "));
			local g = {};
			for j = 0, BUYUK - 1 do if ((u.ag[j] or 0) > 0) then g[#g + 1] = j .. "," .. u.ag[j]; end end
			if (#g > 0) then t[#t + 1] = "A" .. i .. "," .. table.concat(g, ","); end
		end
	end
	for _, k in ipairs(S.kodlar) do t[#t + 1] = "K," .. k[1] .. "," .. k[2]; end
	for _, o in ipairs(S.olaylar) do t[#t + 1] = "O," .. table.concat(o, ","); end
	local w = {};
	for a in pairs(S.savas) do w[#w + 1] = a; end
	table.sort(w);
	if (#w > 0) then t[#t + 1] = "W," .. table.concat(w, ","); end
	return table.concat(t, "|");
end

function D26.Oku(yazi)
	if (type(yazi) ~= "string" or string.sub(yazi, 1, 6) ~= "D26v2|") then return nil; end
	local S = { p = {}, kodlar = {}, olaylar = {}, savas = {} };
	local n = 0;
	for parca in string.gmatch(yazi, "[^|]+") do
		n = n + 1;
		if (n == 2) then S.tur = tonumber(parca);
		elseif (n == 3) then S.oyun = tonumber(parca);
		elseif (n > 3) then
			local tur = string.sub(parca, 1, 1);
			local d = {};
			for x in string.gmatch(parca .. ",", "([^,]*),") do d[#d + 1] = x; end
			if (tur == "P") then
				local u = YeniUlke();
				for j, a in ipairs(ALANLAR) do u[a] = tonumber(d[j + 1]); end
				u.ad = d[#ALANLAR + 2] or "";
				S.p[tonumber(string.sub(d[1], 2))] = u;
			elseif (tur == "A") then
				local u = S.p[tonumber(string.sub(d[1], 2))];
				for j = 2, #d - 1, 2 do u.ag[tonumber(d[j])] = tonumber(d[j + 1]); end
			elseif (tur == "K") then
				S.kodlar[#S.kodlar + 1] = { tonumber(d[2]), d[3] };
			elseif (tur == "W") then
				for j = 2, #d do S.savas[tonumber(d[j])] = true; end
			elseif (tur == "O") then
				local o = {};
				for j = 2, #d do o[#o + 1] = tonumber(d[j]); end
				S.olaylar[#S.olaylar + 1] = o;
			end
		end
	end
	return S;
end

local function Kaydet()
	pcall(function() Modding.OpenSaveData().SetValue("D26_DURUM", D26.Yaz(D26.S)); end);
end

function D26.Yukle()
	local ok, yazi = pcall(function() return Modding.OpenSaveData().GetValue("D26_DURUM"); end);
	local S = ok and D26.Oku(yazi) or nil;
	if (S) then
		D26.durumKaynagi = "save";
	else
		S = D26.YeniDurum();
		D26.durumKaynagi = ok and "new" or "no save access";
	end
	D26.S = S;
end

---------------------------------------------------------------------
-- Karar kodu: ulke + eylem + sira numarasi tek sayiya sigar (1..352)
---------------------------------------------------------------------
function D26.Paketle(eylem, hedef, sira)
	return sira * KARAR + hedef * EYLEM + eylem;		-- eylem 1..4
end

function D26.EkoPaketle(eylem, sira) return EN_BUYUK_KOD + sira * EKO_KARAR + eylem; end
function D26.EkoCoz(kod)
	if (kod == nil or kod <= EN_BUYUK_KOD or kod > EN_BUYUK_KOD + 4 * EKO_KARAR) then return nil; end
	local k = kod - EN_BUYUK_KOD - 1;
	local sira = math.floor(k / EKO_KARAR);
	return k - sira * EKO_KARAR + 1, sira;
end

function D26.UcPaketle(eylem, sira) return EKO_SON + sira * UC_KARAR + eylem; end
function D26.UcCoz(kod)
	if (kod == nil or kod <= EKO_SON or kod > EKO_SON + 2 * UC_KARAR) then return nil; end
	local k = kod - EKO_SON - 1;
	local sira = math.floor(k / UC_KARAR);
	return k - sira * UC_KARAR + 1, sira;
end

function D26.Coz(kod)
	if (kod == nil or kod < 1 or kod > EN_BUYUK_KOD) then return nil; end
	local k = kod - 1;
	local sira = math.floor(k / KARAR);
	k = k - sira * KARAR;
	local hedef = math.floor(k / EYLEM);
	return k - hedef * EYLEM + 1, hedef, sira;
end

-- Kanal A: baskentin adinin sonuna gorunmeyen 12 bosluk (bas isareti, 10 bit, son isareti)
function D26.AdaGom(ad, kod)
	local s = ad .. SERT;
	for b = 9, 0, -1 do
		local bit = math.floor(kod / 2 ^ b) % 2;
		s = s .. (bit == 1 and SERT or BOSLUK);
	end
	return s .. SERT;
end

function D26.AddanOku(ad)
	local bitler, son = {}, #ad;
	while (#bitler < 12 and son > 0) do
		if (son > 1 and string.sub(ad, son - 1, son) == SERT) then
			table.insert(bitler, 1, 1); son = son - 2;
		elseif (string.sub(ad, son, son) == BOSLUK) then
			table.insert(bitler, 1, 0); son = son - 1;
		else
			break;
		end
	end
	if (#bitler ~= 12 or bitler[1] ~= 1 or bitler[12] ~= 1) then return nil, ad; end
	local kod = 0;
	for i = 2, 11 do kod = kod * 2 + bitler[i]; end
	return kod, string.sub(ad, 1, son);
end

-- Bir ad uc karar tasiyabilir (siyaset, ekonomi, dunya); hepsini ve yalin adi doner.
function D26.AddanHepsi(ad)
	local l = {};
	while (true) do
		local kod, kalan = D26.AddanOku(ad);
		if (kod == nil) then return l, ad; end
		l[#l + 1] = kod; ad = kalan;
	end
end

-- Kanal B: baskentin (ekonomide ikinci, dunya siyasetinde ucuncu sehrin) toplanma noktasi (hucre numarasi = kod)
function D26.IkinciSehir(id)
	local p = Players[id];
	local b, en = p:GetCapitalCity(), nil;
	for c in p:Cities() do if (b and c:GetID() ~= b:GetID() and (en == nil or c:GetID() < en:GetID())) then en = c; end end
	return en;
end
function D26.UcuncuSehir(id)
	local p, i = Players[id], D26.IkinciSehir(id);
	local b, en = p:GetCapitalCity(), nil;
	for c in p:Cities() do if (b and i and c:GetID() ~= b:GetID() and c:GetID() ~= i:GetID() and (en == nil or c:GetID() < en:GetID())) then en = c; end end
	return en;
end
function D26.KodunHucresi(kod)
	local en = Map.GetGridSize();
	return kod % en, math.floor(kod / en);
end

function D26.ToplanmadanOku(sehir)
	local ok, hucre = pcall(function() return sehir:GetRallyPlot(); end);
	if (not ok or hucre == nil) then return nil; end
	local en = Map.GetGridSize();
	local kod = hucre:GetY() * en + hucre:GetX();
	if (kod < 1 or kod > EKO_SON + 2 * UC_KARAR) then return nil; end
	return kod;
end

---------------------------------------------------------------------
-- Olaylar: yalniz sayi tutulur, cumleyi her bilgisayar kendisi kurar
---------------------------------------------------------------------
local function Olay(tur, a, b, c)
	local S = D26.S;
	local o = { S.tur, tur, a or -1, b or -1, c or -1 };
	table.insert(S.olaylar, 1, o);
	while (#S.olaylar > 36) do table.remove(S.olaylar); end
	if (D26.olayGeldi) then pcall(D26.olayGeldi, o); end
end

D26.OlayEkle = Olay;

local function Sinirla(x, alt, ust)
	if (x < alt) then return alt; elseif (x > ust) then return ust; end
	return x;
end
local function Ekle(u, alan, n) u[alan] = Sinirla(u[alan] + n, 0, 100); end
local function Zar(yuzde, ad) return Game.Rand(100, ad) < yuzde; end
local function Bol(a, b) return math.floor(a / b); end

---------------------------------------------------------------------
-- Bedeller ve olasiliklar: hepsi o anki kosullardan hesaplanir
---------------------------------------------------------------------
function D26.Bedel(yapan, eylem, hedef)
	local o = D26.S.p[hedef];
	if (yapan == hedef) then return ({ 150, 200, 120, 180 })[eylem]; end
	return ({ 60 + o.k, 60 + o.k, 60 + 2 * o.k, 250 + 4 * o.k })[eylem];
end

-- Darbe ihtimali: mesruiyet ile ordu sadakati ne kadar dusukse taban o kadar yuksek; kriz, muhalefet ve ag bunu buyutur,
-- devlet kapasitesi kucultur. Saglam bir Rusya'da yuzde 3-5, cokmus bir devlette yuzde 50'nin ustu.
function D26.DarbeSansi(hedef, ag)
	local u = D26.S.p[hedef];
	local a = Bol((100 - u.m) * (100 - u.o), 10);
	local b = Bol(a * (30 + u.kriz + Bol(u.d, 2) + ag), 100);
	return Sinirla(Bol(b * (130 - u.k), 1000), 0, 85);
end
-- Agin o tur yakalanma ihtimali (yuzde)
function D26.YakalanmaSansi(hedef, ag) return Bol(Bol(ag, 2) + D26.S.p[hedef].k, 12) + D26.SiberGuc(hedef); end
function D26.AgArtisi(yapan, hedef)
	local u = D26.S.p[hedef];
	return 6 + (D26_GUC[D26.kod[yapan]] or 1) + Bol(u.d, 10) + Bol(100 - u.k, 10) + D26.SiberGuc(yapan);
end
function D26.SecimSansi(id)					-- iktidarin secimi kazanma ihtimali
	local u = D26.S.p[id];
	return Sinirla(50 + (u.m - 45) - Bol(u.d - 45, 2) - Bol(u.kriz - u.tkr, 2) + u.d1 - u.d2 + D26.SecimEki(id), 5, 95);
end

---------------------------------------------------------------------
-- Iz: "su ulkeyi gosteriyor, guven yuzde N". Guven sayisi durusttur: yuzde 60 yazan iz yuzde 60 dogrudur.
---------------------------------------------------------------------
local function IzBirak(yapan, hedef, ek)
	local guven = Sinirla(35 + Game.Rand(45, "D26 iz guveni") + (ek or 0), 35, 92);
	local supheli = yapan;
	if (not Zar(guven, "D26 iz dogru mu")) then
		local adaylar = {};
		for i = 0, BUYUK - 1 do
			if (D26.S.p[i] and i ~= hedef and i ~= yapan and Players[i]:IsAlive() and D26_GUC[D26.kod[i]]) then adaylar[#adaylar + 1] = i; end
		end
		if (#adaylar > 0) then supheli = adaylar[Game.Rand(#adaylar, "D26 yanlis iz") + 1]; end
	end
	Olay(D26.OLAY.IZ, hedef, supheli, guven);
	return supheli, guven;
end
D26.IzBirak = IzBirak;

-- Yabanci eli ortaya cikinca halk iktidarin arkasinda toplanir, suclanan ulkeyle iliski bozulur.
local function Infial(hedef, supheli, guven, siddet)
	if (guven < 60) then return; end
	local o, s = D26.S.p[hedef], D26.S.p[supheli];
	Ekle(o, "m", siddet); Ekle(o, "d", -Bol(siddet, 2));
	o.dusman = supheli;
	Ekle(s, "kriz", Bol(siddet, 3));			-- yaptirimin bedeli
	Ekle(o, "kriz", Bol(siddet, 6));
end
D26.Infial = Infial;

local function Kargasa(id, ay)
	local u, c = D26.S.p[id], Players[id]:GetCapitalCity();
	if (c and u.kar == 0) then c:SetNumRealBuilding(GameInfoTypes.BUILDING_D26_KRIZ, c:GetNumRealBuilding(GameInfoTypes.BUILDING_D26_KRIZ) + 6); end
	u.kar = ay;
end

local function IktidarDegis(id, hami, zorla)
	local u, p = D26.S.p[id], Players[id];
	u.iktidar = 3 - u.iktidar;
	u.d1, u.d2, u.k1, u.k2 = 0, 0, -1, -1;
	u.hami, u.dusman = hami, -1;				-- dis iliskiler yeni iktidarla sifirlanir
	if (zorla) then
		u.m, u.o, u.d = 34, 46, 40;
		u.tm, u.to, u.td = 44, Sinirla(u.to - 12, 30, 100), 42;
		Ekle(u, "k", -8); Ekle(u, "kriz", 12);
		u.rd = 1;
		p:SetAnarchyNumTurns(2);
		Kargasa(id, 8);
		-- Yeni rejim savaslardan cekilir: hamisi ve ona dost olanlarla hemen, digerleriyle yazi tura.
		local t = Teams[p:GetTeam()];
		for j = 0, BUYUK - 1 do
			if (D26.S.p[j] and j ~= id and Players[j]:IsAlive() and t:IsAtWar(Players[j]:GetTeam())) then
				local dost = hami >= 0 and (j == hami or D26.IliskiPuani(j, hami) < 0);
				if (dost or Zar(50, "D26 rejim barisi")) then t:MakePeace(Players[j]:GetTeam()); end
			end
		end
	else
		u.m, u.tm = 58, 50; u.d, u.td = 42, 46;
	end
end
D26.IktidarDegis = IktidarDegis;

---------------------------------------------------------------------
-- Kararin uygulanmasi (yalniz PlayerDoTurn icinden)
---------------------------------------------------------------------
local function DarbeYap(yapan, hedef)
	local S, E = D26.S, D26.OLAY;
	local ben, o = S.p[yapan], S.p[hedef];
	local sans = D26.DarbeSansi(hedef, o.ag[yapan] or 0);
	ben.bekle = DARBE_ARASI;
	if (Zar(sans, "D26 darbe")) then
		IktidarDegis(hedef, yapan, true);
		o.ag[yapan] = Bol(o.ag[yapan] or 0, 2);
		Olay(E.DARBE_OLDU, hedef, o.iktidar);
		if (Zar(50, "D26 darbe izi")) then IzBirak(yapan, hedef); end
	else
		o.ag[yapan] = 0;
		Ekle(o, "m", 6); Ekle(o, "o", 8); Ekle(o, "to", 4);	-- tasfiye
		Olay(E.DARBE_OLMADI, hedef);
		local s, g = IzBirak(yapan, hedef, 15);
		Infial(hedef, s, g, 14);
	end
end

local function Uygula(yapan, eylem, hedef)
	local S, E = D26.S, D26.OLAY;
	local ben, o = S.p[yapan], S.p[hedef];
	if (ben == nil or o == nil or not Players[hedef]:IsAlive()) then return; end
	local bedel = D26.Bedel(yapan, eylem, hedef);
	if (yapan ~= hedef and eylem == 4) then
		if (ben.bekle > 0) then Olay(E.DARBE_BEKLE, yapan, ben.bekle); return; end
		if ((o.ag[yapan] or 0) < D26.EN_AZ_AG) then return; end
	end
	if (Players[yapan]:GetGold() < bedel) then Olay(E.PARA_YOK, yapan, eylem); return; end
	Players[yapan]:ChangeGold(-bedel);

	if (yapan == hedef) then
		if (eylem == 1) then Ekle(o, "m", 7); Ekle(o, "tm", 1); Ekle(o, "d", -3);
		elseif (eylem == 2) then Ekle(o, "k", 4); Ekle(o, "tk", 2);
		elseif (eylem == 4) then Ekle(o, "o", 7); Ekle(o, "to", 2); Ekle(o, "m", -2);
		else
			local bulunan = 0;
			for j = 0, BUYUK - 1 do
				local a = o.ag[j] or 0;
				if (a >= 10 and Zar(20 + Bol(o.k, 2), "D26 karsi istihbarat")) then
					o.ag[j] = Bol(a * 2, 5); bulunan = bulunan + 1;
					local s, g = IzBirak(j, hedef, 20);
					if (a >= 40) then Infial(hedef, s, g, 6); end
				end
			end
			Olay(E.AG_COKTU, hedef, bulunan); return;
		end
		Olay(E.IC, yapan, eylem);
	elseif (eylem == 1 or eylem == 2) then
		o["d" .. eylem] = Sinirla(o["d" .. eylem] + 8, 0, 40);
		o["k" .. eylem] = yapan;
		if (eylem == 1) then Ekle(o, "m", 2); else Ekle(o, "d", 3); end
		Olay(E.DESTEK, yapan, hedef, eylem);
		if (Zar(Bol(o.k, 3), "D26 destek izi")) then
			local s, g = IzBirak(yapan, hedef);
			-- Ortaya cikan dis destek ters teper.
			if (g >= 60) then o["d" .. eylem] = o["d" .. eylem] - 14; Infial(hedef, s, g, (eylem == 2) and 6 or 0); end
		end
	elseif (eylem == 3) then
		o.ag[yapan] = Sinirla((o.ag[yapan] or 0) + D26.AgArtisi(yapan, hedef), 0, 100);
		Olay(E.AG, yapan, hedef, o.ag[yapan]);
	else
		DarbeYap(yapan, hedef);
	end
end

-- Uc karar ailesi, ayni iki kanal: { alt sinir, ust sinir, sakladigi kayit, kanal B sehri, cozup uygulayan }
local function Aileler(id)
	local u, e, w = D26.S.p[id], D26.E.p[id], D26.W.p[id];
	return {
		{ 0, EN_BUYUK_KOD, u, Players[id]:GetCapitalCity(), function(kod) local eylem, hedef, sira = D26.Coz(kod); if (eylem) then u.son, u.sira = kod, sira; Uygula(id, eylem, hedef); end end },
		{ EN_BUYUK_KOD, EKO_SON, e, D26.IkinciSehir(id), function(kod) local eylem, sira = D26.EkoCoz(kod); if (eylem) then e.son, e.sira = kod, sira; D26.EkoUygula(id, eylem); end end },
		{ EKO_SON, EKO_SON + 2 * UC_KARAR, w, D26.UcuncuSehir(id), function(kod) local eylem, sira = D26.UcCoz(kod); if (eylem) then w.son, w.sira = kod, sira; D26.DunyaUygula(id, eylem); end end },
	};
end
local function KarariAl(id)
	local u, baskent = D26.S.p[id], Players[id]:GetCapitalCity();
	if (u == nil or baskent == nil) then return; end
	local l, yalin = D26.AddanHepsi(baskent:GetNameKey());
	if (#l > 0) then
		D26.kanal.ad = D26.kanal.ad + #l;
		-- Adi eski haline getir (saklanan anahtar ayni sehre aitse anahtari, degilse yaziyi).
		if (u.sehir == baskent:GetID() and u.ad ~= "") then yalin = u.ad; end
		baskent:SetName(yalin);
	end
	local is = {};
	for n, a in ipairs(Aileler(id)) do
		if (a[3]) then
			local kod;
			for _, k in ipairs(l) do if (k > a[1] and k <= a[2]) then kod = k; end end
			local b = a[4] and D26.ToplanmadanOku(a[4]);
			if (b and b > a[1] and b <= a[2] and b ~= a[3].son) then D26.kanal.toplanma = D26.kanal.toplanma + 1; kod = kod or b; end	-- son: islenmis, henuz temizlenmemis
			if (kod and kod ~= a[3].son) then is[#is + 1] = { a[5], kod }; end
		end
	end
	for _, x in ipairs(is) do x[1](x[2]); end
end

---------------------------------------------------------------------
-- Ay basi: gostergeler, secimler, aglar, yapay zekanin kararlari
---------------------------------------------------------------------
local DENGE = { demokrasi = 14, otokrasi = 10, melez = 7, gecis = 2, teokrasi = 3, monarsi = 16 };
local function Yanas(u, alan, hedef, adim)
	hedef = Sinirla(hedef, 0, 100);
	if (u[alan] < hedef) then u[alan] = math.min(hedef, u[alan] + adim); elseif (u[alan] > hedef) then u[alan] = math.max(hedef, u[alan] - adim); end
end

local function Gostergeler(id)
	local u, p = D26.S.p[id], Players[id];
	local bilgi = D26_V.ulke[D26_V.tip[D26.kod[id]]];
	local altin, gelir = p:GetGold(), p:CalculateGoldRate();
	local kriz = u.tkr;
	if (altin <= 0) then kriz = kriz + 40; elseif (gelir < 0 and altin < -10 * gelir) then kriz = kriz + 20; elseif (gelir > 0 and altin > 1500) then kriz = kriz - 8; end
	local savas = Teams[p:GetTeam()]:GetAtWarCount(true) - u.sv;
	if (savas > 0) then kriz = kriz + math.min(24, savas * 8); elseif (savas < 0) then kriz = kriz - 12; end
	Yanas(u, "kriz", kriz + D26.EkoKriz(id), 2);
	local huzur = Sinirla(p:GetExcessHappiness() - D26.HuzurEko(id) - (DENGE[bilgi and bilgi.rejim] or 5), -20, 20);		-- ekonominin payi krizden ayrica gelir, iki kez sayilmaz
	Yanas(u, "m", u.tm - Bol(u.kriz - u.tkr, 2) + Bol(huzur, 2) + D26.EkoHalk(id) + D26.ToplumHalk(id), 1);
	Yanas(u, "o", u.to + Bol(u.m - u.tm, 4), 1);
	Yanas(u, "d", u.td + Bol(u.tm - u.m, 2) + D26.ToplumMuhalefet(id), 1);
	if (D26.S.tur % 4 == 0) then Yanas(u, "k", u.tk, 1); end
	if (u.kar > 0) then
		u.kar = u.kar - 1;
		local c = p:GetCapitalCity();
		if (u.kar == 0 and c) then c:SetNumRealBuilding(GameInfoTypes.BUILDING_D26_KRIZ, math.max(0, c:GetNumRealBuilding(GameInfoTypes.BUILDING_D26_KRIZ) - 6)); end
	end
end

local function Secim(id)
	local u, E = D26.S.p[id], D26.OLAY;
	local bilgi = D26_SIYASET[D26.kod[id]];
	u.secim = bilgi and bilgi.ara or 48;
	if (bilgi and bilgi.serbest and not Zar(D26.SecimSansi(id), "D26 secim")) then
		IktidarDegis(id, (u.d2 >= 16) and u.k2 or -1, false);
		Olay(E.SECIM, id, u.iktidar);
	else
		-- Sandik kontrol altindaysa sonuc degismez; zayif iktidar secimi kazansa da itibar kaybeder.
		if (bilgi and bilgi.serbest) then Ekle(u, "m", 6); elseif (u.m < 45) then Ekle(u, "m", -4); Ekle(u, "d", 6); else Ekle(u, "m", 3); end
		u.d1, u.d2, u.k1, u.k2 = 0, 0, -1, -1;
		Olay(E.SECIM_AYNI, id, u.iktidar);
	end
end

local function Aglar(id)
	local u = D26.S.p[id];
	for j = 0, BUYUK - 1 do
		local a = u.ag[j] or 0;
		if (a > 0) then
			local taban = D26_AG[D26.kod[j]] and D26_AG[D26.kod[j]][D26.kod[id]] or 0;
			if (a > taban) then
				if (Zar(D26.YakalanmaSansi(id, a), "D26 ag yakalandi")) then
					u.ag[j] = Bol(a, 2);
					local s, g = IzBirak(j, id);
					Infial(id, s, g, 4);
				else
					u.ag[j] = a - D26.AgErir(id, j);
				end
			end
		end
	end
end

-- Sehrin cevresine silahli isyancilar; donus: yer bulundu mu
function D26.IsyanciKoy(id, c, adet, ad)					-- ad: birligin ustunde gorunen orgut adi
	local k = 0;
	for yon = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
		local q = Map.PlotDirection(c:GetX(), c:GetY(), yon);
		if (k < adet and q and not q:IsWater() and not q:IsMountain() and q:GetNumUnits() == 0 and not q:IsCity()) then
			local b = Players[GameDefines.MAX_CIV_PLAYERS]:InitUnit(GameInfoTypes.UNIT_INFANTRY, q:GetX(), q:GetY()); k = k + 1;
			if (b) then b:SetName(ad or "Rebels"); end
		end
	end
	return k > 0;
end
-- Devletin tutunamadigi yerde silahli isyan
local function Isyan(id)
	local u, p = D26.S.p[id], Players[id];
	local ihtimal = Bol((45 - u.m) + (45 - u.k), 5);		-- Libya bugun ayda yuzde 8, Suriye 2, Irak 1
	if (ihtimal <= 0 or not Zar(ihtimal, "D26 isyan")) then return; end
	local n = p:GetNumCities();
	if (n == 0) then return; end
	local sira, k = Game.Rand(n, "D26 isyan sehri"), 0;
	for c in p:Cities() do
		if (k == sira) then if (D26.IsyanciKoy(id, c, 1)) then Olay(D26.OLAY.ISYAN, id, c:GetID()); end return; end
		k = k + 1;
	end
end

-- Kendi ordusunun darbesi: yabanci el olmadan, yalniz iki dayanak birden zayifken
local function IcDarbe(id)
	local u = D26.S.p[id];
	if (u.m >= 35 or u.o >= 50 or u.kar > 0) then return; end
	if (Game.Rand(1000, "D26 ic darbe") < Bol(D26.DarbeSansi(id, 0), 2)) then
		IktidarDegis(id, -1, true);
		Olay(D26.OLAY.IC_DARBE, id, u.iktidar);
	end
end

local function YapayZeka(id)
	local S = D26.S;
	local u, p = S.p[id], Players[id];
	if ((S.tur + id) % 3 ~= 0) then return; end
	local altin = p:GetGold();
	if (altin < 400) then return; end
	if (u.m < 32 and u.m < u.tm) then Uygula(id, 1, id); return; end
	if (u.o < 45) then Uygula(id, 4, id); return; end
	if (u.k < 45 and altin > 700) then Uygula(id, 2, id); return; end
	if ((D26_GUC[D26.kod[id]] or 0) < 3) then return; end
	-- Rakipler arasinda en kirilgan olani sec
	local hedef, en = nil, 0;
	for j = 0, BUYUK - 1 do
		if (j ~= id and S.p[j] and Players[j]:IsAlive() and D26.IliskiPuani(id, j) >= 60) then
			local s = 1 + D26.DarbeSansi(j, 50);
			if (s > en) then hedef, en = j, s; end
		end
	end
	if (hedef == nil) then return; end
	local o = S.p[hedef];
	local ag = o.ag[id] or 0;
	local bilgi = D26_SIYASET[D26.kod[hedef]];
	if (ag >= 50 and u.bekle == 0 and D26.DarbeSansi(hedef, ag) >= 28) then Uygula(id, 4, hedef); u.bekle = 2 * DARBE_ARASI;
	elseif (bilgi and bilgi.serbest and o.secim > 0 and o.secim <= 6) then Uygula(id, 2, hedef);
	elseif (en >= 15 and ag < 70) then Uygula(id, 3, hedef); end
end

---------------------------------------------------------------------
-- NATO: uyeler birbirine savas acamaz (Turkiye-Yunanistan disinda), uyeye saldiran butun ittifakla savasa girer
---------------------------------------------------------------------
local UYE, UYELER, DIGER = {}, {}, {};			-- D26.W.uye.NATO'dan kurulur, uyelik degisince yenilenir
function D26.NatoKur()
	for i in pairs(UYE) do UYE[i] = nil; end
	while (#UYELER > 0) do table.remove(UYELER); end
	while (#DIGER > 0) do table.remove(DIGER); end
	for i, kod in D26.Sirali() do
		if (D26.W and D26.W.uye.NATO[i]) then UYE[i] = true; UYELER[#UYELER + 1] = i; else DIGER[#DIGER + 1] = i; end
	end
end
local function TurYun(a, b) return (a == D26.no.TUR and b == D26.no.GRC) or (a == D26.no.GRC and b == D26.no.TUR); end

-- Yapay zekanin savas acmasi icin gercek dunyadaki kosullar. Oyunun kendi yapay zekasi komsuya firsat bulunca saldiriyor
-- (olculdu: 2. ayda Libya-NATO, Rusya-Israil, Azerbaycan-Suriye). Insan oyuncu serbesttir, bedelini diplomaside oder.
local NUKLEER, BASTA = {}, {};
for _, k in ipairs(D26_V.nukleer) do NUKLEER[k] = true; end
for _, d in ipairs(D26_V.savas) do BASTA[d[1] .. d[2]] = true; BASTA[d[2] .. d[1]] = true; end
local DUSMANLIK = 60;
function D26.SavasMakul(a, b)
	local x, y = D26.kod[a], D26.kod[b];
	if (D26.W and D26.W.don == 3 and ((x == "RUS" and y == "UKR") or (x == "UKR" and y == "RUS"))) then return false; end	-- cephe donduruldu
	if (BASTA[(x or "") .. (y or "")]) then return true; end			-- bugun suren savas ateskesten sonra yeniden baslayabilir
	if (b >= BUYUK or NUKLEER[y] or UYE[b] or D26.NukleerMi(b)) then return false; end		-- kucuk ulkeler ilhak edilmez; nukleer guce ve NATO'ya saldirilmaz
	if (UYE[a] and x ~= "USA") then return false; end					-- Avrupa tek basina savas baslatmaz
	if (Players[a]:GetMilitaryMight() * 5 < Players[b]:GetMilitaryMight() * 4) then return false; end
	if (D26.IliskiPuani(a, b) >= DUSMANLIK) then return true; end
	for c = 0, BUYUK - 1 do												-- yakin dostuna yeni acilan savasa karsi taraf olur
		if (c ~= a and c ~= b and not BASTA[(D26.kod[c] or "") .. (y or "")] and D26.IliskiPuani(a, c) <= -DUSMANLIK
			and Players[c]:IsAlive() and Teams[Players[c]:GetTeam()]:IsAtWar(Players[b]:GetTeam())) then return true; end
	end
	return false;
end

function D26.SavasAcabilir(takim1, takim2)
	local a, b = Teams[takim1]:GetLeaderID(), Teams[takim2]:GetLeaderID();
	if (UYE[a] and UYE[b] and not TurYun(a, b)) then return false; end
	if (a >= BUYUK or b >= SEHIR_DEVLETI_SONU + 1 or Players[a]:IsHuman()) then return true; end
	return D26.SavasMakul(a, b);
end
GameEvents.CanDeclareWar.Add(D26.SavasAcabilir);

-- Olculdu: oyunun cekirdegi yol ve hedef ararken bu soruyu ayda milyonlarca kez soruyor; Iran'in sirasinin yuzde 40'i, kucuk ulkelerin yuzde 17'si buna gidiyordu.
-- Ay basinda, savas acmasi zaten mumkun olmayan her cift oyunun kendi "kalici baris" isaretiyle kilitlenir; cekirdek Lua'ya hic sormaz.
-- Kilit yalniz yapay zekalar ve NATO uyeleri arasindadir (insan serbesttir) ve savas suren cifte konmaz, yoksa baris yapilamaz.
local function Kilit(a, b, v)
	local ta, tb = Players[a]:GetTeam(), Players[b]:GetTeam();
	if (Teams[ta]:IsPermanentWarPeace(tb) ~= v) then Teams[ta]:SetPermanentWarPeace(tb, v); end
	if (Teams[tb]:IsPermanentWarPeace(ta) ~= v) then Teams[tb]:SetPermanentWarPeace(ta, v); end
end
function D26.BarisKilidi()
	local l = {};
	for i = 0, SEHIR_DEVLETI_SONU - 1 do if (D26.kod[i] and Players[i]:IsAlive()) then l[#l + 1] = i; end end
	for x = 1, #l - 1 do
		local a = l[x];
		local ta, insanA = Teams[Players[a]:GetTeam()], Players[a]:IsHuman();
		for y = x + 1, #l do
			local b, v = l[y], false;
			if (not ta:IsAtWar(Players[b]:GetTeam())) then
				if (UYE[a] and UYE[b] and not TurYun(a, b)) then v = true;
				elseif (not insanA and not Players[b]:IsHuman()) then v = a >= BUYUK or not (D26.SavasMakul(a, b) or D26.SavasMakul(b, a)); end
			end
			Kilit(a, b, v);
		end
	end
end
-- Kurallarin kendi actigi savas (5. madde, ittifak): once kilit acilir
function D26.SavasAc(a, b) Kilit(a, b, false); Teams[Players[a]:GetTeam()]:DeclareWar(Players[b]:GetTeam()); end

-- Savasi kimin actigini oyun soyler: DeclareWar olayi (ilan eden takim, hedef takim) iki bilgisayarda benzetimin ayni aninda calisir.
-- Durumla birlikte saklanir, cunku ilan ile denetim arasinda oyun kaydedilebilir.
local ILAN = 200000;
local function Ilan(a, b) return D26.S.savas[ILAN + a * 100 + b]; end
GameEvents.DeclareWar.Add(function(t1, t2)
	if (D26.S == nil) then return; end
	local a, b = Teams[t1]:GetLeaderID(), Teams[t2]:GetLeaderID();
	if (a < 0 or b < 0 or a > SEHIR_DEVLETI_SONU or b > SEHIR_DEVLETI_SONU) then return; end
	D26.S.savas[ILAN + b * 100 + a] = nil; D26.S.savas[ILAN + a * 100 + b] = true;
	print("D26|ilan|" .. a .. ">" .. b);
	Kaydet();
end);
local function Savasta(a, b) return Teams[Players[a]:GetTeam()]:IsAtWar(Players[b]:GetTeam()); end
-- x, h ile savasa bir ucuncuyu savunmak icin mi girdi? h'nin saldirdigi c, x'in yakin dostu ya da (paktla = true ise) pakt ortagi olmali.
local function Savunma(x, h, paktla)
	for c = 0, BUYUK - 1 do
		if (c ~= x and c ~= h and Players[c]:IsAlive() and Ilan(h, c) and Savasta(h, c)
			and (D26.IliskiPuani(x, c) <= -DUSMANLIK or (paktla and Teams[Players[x]:GetTeam()]:IsDefensivePact(Players[c]:GetTeam())))) then return true; end
	end
	return false;
end

local function SavasDenetle()
	local S, yeni = D26.S, {};
	for _, a in ipairs(UYELER) do
		local ta = Teams[Players[a]:GetTeam()];
		for _, b in ipairs(DIGER) do
			if (b < BUYUK) then
				local anahtar = a * 100 + b;
				local savasta = ta:IsAtWar(Players[b]:GetTeam()) and Players[a]:IsAlive() and Players[b]:IsAlive();
				if (savasta and not S.savas[anahtar]) then S.savas[anahtar] = true; yeni[#yeni + 1] = { a, b };
				elseif (not savasta and S.savas[anahtar]) then S.savas[anahtar] = nil; end
			end
		end
	end
	for _, y in ipairs(yeni) do
		local a, b = y[1], y[2];
		-- 5. madde yalniz ittifaka acikca saldirana isler. Yapay zeka NATO'ya saldiramaz (SavasMakul); onun ilani ortak savas ya da pakt
		-- zinciriyle gelmistir ve asagida geri alinir. Yani saldiran hep insandir, o da kendi pakt ortagini savunuyorsa saldirgan sayilmaz.
		if (S.tur >= 0 and Ilan(b, a) and Players[b]:IsHuman() and not Savunma(b, a, true) and not S.savas[-1 - b]) then
			S.savas[-1 - b] = true;				-- ayni saldirgana karsi bir kez
			Olay(D26.OLAY.MADDE5, a, b);
			for _, c in ipairs(UYELER) do
				local tc = Teams[Players[c]:GetTeam()];
				-- Madde 5 her baskentin kendi karari: yapay zekada hukumete ve ittifakin birligine gore, insanda oyuncunun kendisi (iki ay suresi var)
				if (c < BUYUK and Players[c]:IsAlive() and not tc:IsAtWar(Players[b]:GetTeam())) then
					if (Players[c]:IsHuman()) then D26.W.p[c].m5, D26.W.p[c].mb = 3, b; Olay(D26.OLAY.MADDE5_SOR, c, b);
					elseif (Zar(D26.Madde5Katilim(c), "D26 madde 5")) then D26.SavasAc(c, b); S.savas[c * 100 + b] = true;
					else D26.W.nb = Sinirla(D26.W.nb - (D26.kod[c] == "USA" and 25 or 5), 0, 100); Olay(D26.OLAY.MADDE5_SESSIZ, c, b); end
				end
			end
		end
	end
	-- Emniyet: ortak saldiri ve pakt zincirleri izin sorusuna ugramadan savas acabiliyor. Makul olmayani hemen kapanir.
	for a = 0, BUYUK - 2 do
		for b = a + 1, BUYUK - 1 do
			local k = 100000 + a * 100 + b;
			local ta = Teams[Players[a]:GetTeam()];
			if (Players[a]:IsAlive() and Players[b]:IsAlive() and ta:IsAtWar(Players[b]:GetTeam())) then
				if (not S.savas[k]) then
					local madde5 = (UYE[a] and S.savas[-1 - b]) or (UYE[b] and S.savas[-1 - a]);
					local izin = S.tur < 0 or madde5 or D26.SavasMakul(a, b) or D26.SavasMakul(b, a);
					for y = 1, 2 do									-- insanin actigi savas durur; yapay zekanin insana actigi, ancak yakin dostunu savunuyorsa
						local h, x = (y == 1) and a or b, (y == 1) and b or a;
						if (Players[h]:IsHuman() and (not Ilan(x, h) or Savunma(x, h))) then izin = true; end
					end
					if (izin) then S.savas[k] = true;
					else ta:MakePeace(Players[b]:GetTeam()); print("D26|savas geri alindi|" .. a .. "-" .. b); end
				end
			else S.savas[k] = nil; end
		end
	end
	for _, b in ipairs(DIGER) do				-- baris gelince madde 5 yeniden kurulur
		if (b < BUYUK and S.savas[-1 - b]) then
			local suruyor = false;
			for _, a in ipairs(UYELER) do if (S.savas[a * 100 + b]) then suruyor = true; end end
			if (not suruyor) then S.savas[-1 - b] = nil; end
		end
	end
	for k in pairs(S.savas) do				-- biten savasin ilani silinir
		if (k >= ILAN) then
			local a = Bol(k - ILAN, 100); local b = k - ILAN - a * 100;
			if (not Players[a]:IsAlive() or not Players[b]:IsAlive() or not Savasta(a, b)) then S.savas[k] = nil; end
		end
	end
end

-- Ic savas: ulkenin rakip yarisi (Libya'da Hafter'in ordusu) hukumete savas acar. Anahtar savas kumesinde saklanir, zar bitirene kadar kapanmaz.
local function IcAnahtar(id, m) return -(10000 + id * 100 + m); end
function D26.IcSavasta(id, m) return D26.S.savas[IcAnahtar(id, m)] == true and Savasta(id, m); end
function D26.IcSavasAc(id, m) D26.S.savas[IcAnahtar(id, m)] = true; if (not Savasta(id, m)) then D26.SavasAc(m, id); end end
function D26.IcSavasBitir(id, m) D26.S.savas[IcAnahtar(id, m)] = nil; if (Savasta(id, m)) then Teams[Players[id]:GetTeam()]:MakePeace(Players[m]:GetTeam()); end end
-- Kucuk ulke buyuk muttefikinin savasina oyunun ittifak kuraliyla kendiliginden giriyordu (olculdu: Rusya'nin dostu Kazakistan ve Kuba Ukrayna'yla
-- savasta sayildi, Ukrayna Belarus'un Gomel'ini aldi). Gercekte girmezler: yalniz bugun suren savaslar ve insanin kendi actigi savas kalir.
local function KucukSavaslar(id)
	for m = BUYUK, SEHIR_DEVLETI_SONU - 1 do
		if (D26.kod[m] and Players[m]:IsAlive() and Savasta(id, m) and not D26.IcSavasta(id, m) and not BASTA[(D26.kod[id] or "") .. D26.kod[m]] and not (Players[id]:IsHuman() and Ilan(id, m))) then
			Teams[Players[id]:GetTeam()]:MakePeace(Players[m]:GetTeam()); D26.S.savas[ILAN + id * 100 + m] = nil; D26.S.savas[ILAN + m * 100 + id] = nil;
			print("D26|kucuk savas kapandi|" .. id .. "-" .. m);
		end
	end
end

-- Turkiye-Yunanistan savasi iki ay sonra ABD arabuluculuguyla durur.
local function Arabulucu()
	local t, y, S = D26.no.TUR, D26.no.GRC, D26.S;
	if (not (t and y and Players[t]:IsAlive() and Players[y]:IsAlive())) then return; end
	local tt, ty = Teams[Players[t]:GetTeam()], Players[y]:GetTeam();
	if (not tt:IsAtWar(ty)) then S.savas[-201] = nil; S.savas[-202] = nil; return; end
	if (S.savas[-202]) then
		tt:MakePeace(ty); S.savas[-201] = nil; S.savas[-202] = nil; Olay(D26.OLAY.ARABULUCU, t, y);
		for m = BUYUK, SEHIR_DEVLETI_SONU - 1 do		-- savasa onlarin pesinden giren sehir devletleri (Kibris gibi) de durur
			if (D26.kod[m] and Players[m]:IsAlive()) then
				if (Savasta(m, t) and not Savasta(m, y)) then tt:MakePeace(Players[m]:GetTeam()); end
				if (Savasta(m, y) and not Savasta(m, t)) then Teams[ty]:MakePeace(Players[m]:GetTeam()); end
			end
		end
	elseif (S.savas[-201]) then S.savas[-202] = true; else S.savas[-201] = true; end
end

-- Yapay zekanin tutumu: kalici iliski + kendi iktidarini getiren ulkeye yakinlik + darbecisine dusmanlik
local KaliciPuan = D26.IliskiPuani;
function D26.IliskiPuani(a, b)
	local p = KaliciPuan(a, b) + D26.TuranPuani(a, b) + D26.DunyaPuani(a, b);
	local S = D26.S;
	local u, v = S and S.p[a], S and S.p[b];
	if ((u and u.rd == 1) or (v and v.rd == 1)) then p = Bol(p, 4); end
	if (u) then
		if (u.hami == b) then p = math.min(p, 0) - 70; end
		if (u.dusman == b) then p = p + 70; end
	end
	if (v and v.hami == a) then p = math.min(p, 0) - 70; end
	return p;
end
GameEvents.GetScenarioDiploModifier1.Add(function(a, b) return D26.IliskiPuani(a, b); end);

---------------------------------------------------------------------
-- Tur basi isleri: oyun turunun ilk PlayerDoTurn cagrisinda bir kez
---------------------------------------------------------------------
-- Iki bilgisayarin ayni dunyada olup olmadigini gosteren 4 haneli kod
local function UyumKodu()
	local h = 7;
	local function Kat(v) h = (h * 31 + (v % 65521)) % 65521; end
	Kat(D26.S.tur); Kat(D26.S.oyun);
	for i = 0, SEHIR_DEVLETI_SONU do
		local p = Players[i];
		if (p and p:IsAlive()) then
			Kat(i); Kat(p:GetGold()); Kat(p:GetNumCities()); Kat(p:GetNumUnits()); Kat(p:GetTotalPopulation());
			local u = D26.S.p[i];
			if (u) then
				for _, a in ipairs(ALANLAR) do Kat(u[a] + 1); end
				for j = 0, BUYUK - 1 do Kat(u.ag[j] or 0); end
			end
		end
	end
	D26.EkoKat(Kat);
	D26.DunyaKat(Kat);
	Kat(Game.Rand(10000, "D26 uyum"));
	return string.format("%04X", h);
end

local function Gunluk(anahtar, yazi)
	pcall(function() Modding.OpenUserData("Dunya2026", 1).SetValue(anahtar, yazi); end);
end

local function TurBasi(tur)
	local S = D26.S;
	S.tur = tur;
	if (S.oyun == 0) then S.oyun = 1 + Game.Rand(60000, "D26 oyun no"); end
	for i = 0, BUYUK - 1 do
		local u, p = S.p[i], Players[i];
		if (u and p:IsAlive()) then
			if (u.bekle > 0) then u.bekle = u.bekle - 1; end
			if (tur > 0) then
				Gostergeler(i);
				Aglar(i);
				if (u.secim > 0) then u.secim = u.secim - 1; if (u.secim == 0) then Secim(i); end end
				IcDarbe(i);
				Isyan(i);
			end
			if (p:IsHuman()) then
				local baskent = p:GetCapitalCity();
				if (baskent and D26.AddanOku(baskent:GetNameKey()) == nil) then
					u.sehir, u.ad = baskent:GetID(), baskent:GetNameKey();
				end
			elseif (tur > 0) then
				YapayZeka(i);				-- yapay zeka da ayni kurallarla, ayni bedelle oynar
			end
		end
	end
	Arabulucu();
	if (tur <= 0) then D26.BarisKilidi(); end
	if (tur > 0) then D26.DunyaAy(); D26.EkoAy(); D26.ToplumAy(); D26.BarisKilidi(); D26.EkoKaydet(); D26.DunyaKaydet(); end
	local kod = UyumKodu();
	table.insert(S.kodlar, 1, { tur, kod });
	while (#S.kodlar > 5) do table.remove(S.kodlar); end
	Gunluk(string.format("G%05d_T%04d", S.oyun, tur),
		string.format("D26|G%05d|T%04d|%s|ad=%d|top=%d|%s", S.oyun, tur, kod, D26.kanal.ad, D26.kanal.toplanma, D26.durumKaynagi));
end

function D26.OyuncuTuru(id)
	local tur = Game.GetGameTurn();
	D26.KareOnar();
	local degisti = false;
	if (tur ~= D26.S.tur) then
		if (tur == 1 and D26.TanismaTamamla) then D26.TanismaTamamla(); end
		if (D26.S.tur < 0 and id >= 0) then SavasDenetle(); end	-- oyun baslarken zaten suren savaslar (ABD-Iran, Rusya-Ukrayna) yeni saldiri sayilmaz
		TurBasi(tur); degisti = true;
	end
	if (id >= 0 and id < BUYUK) then SavasDenetle(); KucukSavaslar(id); D26.NukleerIsle(); D26.EmirleriAt(id); end
	if (id >= 0 and id < BUYUK and D26.S.p[id] and Players[id]:IsHuman()) then
		KarariAl(id); degisti = true; D26.EkoKaydet(); D26.DunyaKaydet();
	end
	if (degisti) then Kaydet(); end
end

-- Dunya 2026: DUNYA SIYASETI, ortak zemin (durum, karar kapisi, ay sirasi)
-- Nukleer (D26_Nukleer), ittifaklar ve OPEC (D26_Blok), guc odaklari, orgutler, buyuk guc oyunu ve dunya olaylari (D26_Guc), deniz ve Bogaz (D26_Deniz), toplumsal huzur (D26_Toplum), silah ve yapay zeka sirketleri (D26_Sanayi) bunun ustunde durur.
-- D26_Kurallar ile ayni ilke: yalniz ay basinda ya da PlayerDoTurn icinde, sabit sirayla, tam sayiyla; rastgelelik yalniz Game.Rand.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local SON = GameDefines.MAX_CIV_PLAYERS - 2;			-- son sehir devleti
D26.W = nil;

function D26.Sinirla(x, alt, ust) if (x < alt) then return alt; elseif (x > ust) then return ust; end return x; end
function D26.Bol(a, b) return math.floor(a / b); end
local Sinirla, Bol = D26.Sinirla, D26.Bol;
function D26.Zar(yuzde, ad) return Game.Rand(100, ad) < yuzde; end
function D26.Ayakta(i) return i ~= nil and Players[i] ~= nil and Players[i]:IsAlive() and Players[i]:GetNumCities() > 0; end
function D26.Savasta(a, b) return a ~= nil and b ~= nil and a ~= b and Teams[Players[a]:GetTeam()]:IsAtWar(Players[b]:GetTeam()); end
function D26.Kisi(kod) local i = D26.no[kod]; return D26.Ayakta(i) and i or nil; end		-- ayaktaki ulkenin numarasi
function D26.Siyasi(i, alan, n) local u = D26.S.p[i]; if (u) then u[alan] = Sinirla(u[alan] + n, 0, 100); end end
function D26.Kat(i, alan, n, alt, ust) local w = D26.W.p[i]; w[alan] = Sinirla(w[alan] + n, alt or 0, ust or 100); end
function D26.Yuru(x, hedef, adim) if (x < hedef) then return math.min(hedef, x + adim); end return math.max(hedef, x - adim); end
local Ayakta = D26.Ayakta;

---------------------------------------------------------------------
-- Durum
---------------------------------------------------------------------
-- ua: Ukrayna'ya yardim (100 = bugun), tir: tirmanma, don: 0 savas 1 Rusya'nin teklifi masada 2 Ukrayna'ninki 3 cephe donduruldu, dt: teklifin kalan ayi
-- mn: Hurmuz'de mayin, nv: navlun ve sigorta (1000 = bugun), en: dunya enflasyonu (baz puan), rs: acilan stratejik rezerv (ay), st: kalan rezerv, os, gs: petrol ve tahil soku
-- ok: OPEC kotasi (yuzde), sh: OPEC disi uretim (100 = bugun), fs: fiyat savasi (ay), nb: NATO'nun birligi, tw: Tayvan gerginligi, pc: ABD'nin Pasifik'teki agirligi 0..3, ct: Tayvan krizi (ay)
-- ps, pm: AB meclisinde asiri sag ve merkez sandalyeleri, im: Imamoglu 0 tutuklu 1 serbest 2 iktidarda 3 darbeyle devrildi, ol: son buyuk olaydan beri ay, gc: goc dalgasi (ay)
-- nh: NATO'da artan savunma butcesi (ay), es: AB savunma fonu (ay), eb: AB ortak borcu (ay)
-- bg: Bogaz'da gecerli kural (D26_Deniz), bb: kural degismeden gececek ay, bt: istek sayaci, bi: isteyen ulke + 1, br: antlasma bozuldugu icin Rusya'nin koydugu ambargo, bk: Karadeniz'deki misafir savas gemisi, km: kupa sayaci (D26_Toplum)
local BASLIK = { "ua", "tir", "don", "dt", "mn", "nv", "en", "rs", "st", "os", "gs", "ok", "sh", "fs", "nb", "tw", "pc", "ct", "ps", "pm", "im", "ol", "gc", "nh", "es", "eb",
	"bg", "bb", "bt", "bi", "br", "bk", "km" };
local ILK = { ua = 100, tir = 40, don = 0, dt = 0, mn = 0, nv = 1000, en = 300, rs = 0, st = 100, os = 0, gs = 0, ok = 0, sh = 100, fs = 0, nb = 58, tw = 45, pc = 2, ct = 0, ps = 191, pm = 454, im = 0, ol = 0, gc = 0, nh = 0, es = 0, eb = 0,
	bg = 2, bb = 0, bt = 6, bi = 0, br = 0, bk = 0, km = -1 };
-- nk: bomba yolunda ilerleme (100 = bomba var), np: program suruyor, ny: ortaya cikti, nd: ikinci vurus (100 = Olu El kurulu), nt: yeni baslik sayaci, il, io, ik: depodaki uzun, orta, kisa menzilli baslik (yapay zeka),
-- nv: vuran ulke, nm: cevap icin kalan ay, ns: vurulan sehir, nc: baskent vuruldu, bk: baskentin karesi, sh: ilk sehir sayisi
-- oz: ozerklik, ks: haminin kirginligi, kc: yaptirimin kalan ayi, f1..f4: guc odaklari, fd: desteklenen odak, fl: onun bagliligi, ft: tasfiye bekleyisi, as: asiri sag, sy: asiri sagin iktidardaki ayi
-- pl: Palantir, cn: Cin'e borc, cs: Cin beklemesi, op: OPEC tercihi, oh: kota deliyor, ab: AB'ye katilim yolu (eksi: cikistan sonraki gecis aylari), ai: katilmak istiyor, m5: 5. madde cevabi icin kalan ay, mb: saldirgan, son, sira: son karar
-- hb: toplumsal huzurun baslangictaki ekonomik duzeyi, hp: bugunku ekonomik payi, iz: issizlik (binde), yo: savas yorgunlugu, ek, ea, eu: ekmek (puan, kalan ay, bikkinlik), tg: milli takima yatirim, tm, ta: kupa morali ve kalan ayi, te, ty: ev sahipligi (kalan ay, bekleme), sm: sosyal medya 0 acik 1 kuralli 2 yasak, kt: kutuplasma
-- ih: kendi sirketinin satis kurali, tb: silah aldigi sirket, tn: ona bagimlilik, ky: yedek parcasi kesildi, ht: kendi dron hatti (1..11 kuruluyor, 100 calisiyor), lb: yapay zeka ogretisi, lk: ogreti degismeden gececek ay
local ALANLAR = { "nk", "np", "ny", "nd", "nt", "il", "io", "ik", "nv", "nm", "ns", "nc", "bk", "sh", "oz", "ks", "kc", "f1", "f2", "f3", "f4", "fd", "fl", "ft", "as", "sy", "pl", "cn", "cs", "op", "oh", "ab", "ai", "m5", "mb", "son", "sira",
	"hb", "hp", "iz", "yo", "ek", "ea", "eu", "tg", "tm", "ta", "te", "ty", "sm", "kt", "ih", "tb", "tn", "ky", "ht", "lb", "lk" };
local BLOKLAR = { "NATO", "AB", "OPEC" };
D26.BLOKLAR = BLOKLAR;
local EKSI = { nv = true, bk = true, mb = true };			-- bos degeri -1 olanlar

function D26.DunyaYeni()
	local W = { p = {}, uye = {}, ayr = {}, org = {}, on = {}, vur = {}, emir = {}, dz = {}, sp = {} };
	for _, a in ipairs(BASLIK) do W[a] = ILK[a]; end
	for _, b in ipairs(BLOKLAR) do W.uye[b], W.ayr[b] = {}, {}; end
	D26.W = W;
	for i = 0, BUYUK - 1 do
		if (D26.kod[i] and D26.S.p[i]) then
			local w = {};
			for _, a in ipairs(ALANLAR) do w[a] = EKSI[a] and -1 or 0; end
			w.sh = Players[i]:GetNumCities();
			W.p[i] = w;
		end
	end
	D26.NukleerKur(); D26.BlokKur(); D26.GucKur(); D26.ToplumKur(); D26.SanayiKur();
	return W;
end

local function Sirali(t) local l = {}; for k in pairs(t) do l[#l + 1] = k; end table.sort(l); return l; end
D26.Anahtarlar = Sirali;

function D26.DunyaYaz()
	local W, t, h = D26.W, { "D26w1" }, {};
	for n, a in ipairs(BASLIK) do h[n] = W[a]; end
	t[2] = "H," .. table.concat(h, ",");
	for i = 0, BUYUK - 1 do
		local w = W.p[i];
		if (w) then local s = "P" .. i; for _, a in ipairs(ALANLAR) do s = s .. "," .. w[a]; end t[#t + 1] = s; end
	end
	for n, b in ipairs(BLOKLAR) do
		t[#t + 1] = "U" .. n .. "," .. table.concat(Sirali(W.uye[b]), ",");
		local s = "L" .. n;
		for _, i in ipairs(Sirali(W.ayr[b])) do s = s .. "," .. i .. "," .. W.ayr[b][i]; end
		t[#t + 1] = s;
		local o = W.on[b];
		if (o) then
			s = "M" .. n .. "," .. o.tip .. "," .. o.hedef .. "," .. o.ay .. "," .. o.oneren;
			for _, i in ipairs(Sirali(o.oy)) do s = s .. "," .. i .. "," .. o.oy[i]; end
			t[#t + 1] = s;
		end
	end
	for n, g in ipairs(W.org) do
		local s = "G" .. n .. "," .. g.g .. "," .. g.s .. "," .. g.v;
		for _, i in ipairs(Sirali(g.d)) do s = s .. "," .. i .. "," .. g.d[i]; end
		t[#t + 1] = s;
	end
	for _, v in ipairs(W.vur) do t[#t + 1] = "V," .. table.concat(v, ","); end
	for _, v in ipairs(W.emir) do t[#t + 1] = "K," .. table.concat(v, ","); end
	for _, v in ipairs(W.sp) do t[#t + 1] = "S," .. table.concat(v, ","); end
	local s = "D"; for _, v in ipairs(W.dz) do s = s .. "," .. v[1] .. "," .. v[2] .. "," .. v[3]; end t[#t + 1] = s;
	return table.concat(t, "|");
end

function D26.DunyaOku(yazi)
	if (type(yazi) ~= "string" or string.sub(yazi, 1, 6) ~= "D26w1|") then return nil; end
	local W = { p = {}, uye = {}, ayr = {}, org = {}, on = {}, vur = {}, emir = {}, dz = {}, sp = {} };
	for _, b in ipairs(BLOKLAR) do W.uye[b], W.ayr[b] = {}, {}; end
	for parca in string.gmatch(string.sub(yazi, 7), "[^|]+") do
		local tur, d = string.sub(parca, 1, 1), {};
		for x in string.gmatch(parca .. ",", "([^,]*),") do d[#d + 1] = x; end
		local no = tonumber(string.sub(d[1], 2));
		local function Ikili(bas) local l = {}; for j = bas, #d - 1, 2 do l[tonumber(d[j])] = tonumber(d[j + 1]); end return l; end
		if (tur == "H") then for n, a in ipairs(BASLIK) do W[a] = tonumber(d[n + 1]) or ILK[a]; end
		elseif (tur == "P") then local w = {}; for n, a in ipairs(ALANLAR) do w[a] = tonumber(d[n + 1]) or 0; end W.p[no] = w;
		elseif (tur == "U") then for j = 2, #d do if (d[j] ~= "") then W.uye[BLOKLAR[no]][tonumber(d[j])] = true; end end
		elseif (tur == "L") then W.ayr[BLOKLAR[no]] = Ikili(2);
		elseif (tur == "M") then W.on[BLOKLAR[no]] = { tip = tonumber(d[2]), hedef = tonumber(d[3]), ay = tonumber(d[4]), oneren = tonumber(d[5]), oy = Ikili(6) };
		elseif (tur == "G") then W.org[no] = { g = tonumber(d[2]), s = tonumber(d[3]), v = tonumber(d[4]), d = Ikili(5) };
		elseif (tur == "V") then W.vur[#W.vur + 1] = { tonumber(d[2]), tonumber(d[3]), tonumber(d[4]) };
		elseif (tur == "S") then W.sp[#W.sp + 1] = { tonumber(d[2]), tonumber(d[3]), tonumber(d[4]) };
		elseif (tur == "D") then for j = 2, #d - 2, 3 do W.dz[#W.dz + 1] = { tonumber(d[j]), tonumber(d[j + 1]), tonumber(d[j + 2]) }; end
		elseif (tur == "K") then W.emir[#W.emir + 1] = { tonumber(d[2]), tonumber(d[3]), tonumber(d[4]), tonumber(d[5]) }; end
	end
	return W;
end

function D26.DunyaKaydet() D26.Koy("D26_DUNYA", D26.DunyaYaz()); end
function D26.DunyaYukle()
	D26.W = D26.DunyaOku(D26.Al("D26_DUNYA"));
	if (not D26.W) then D26.DunyaYeni(); end
	D26.NatoKur();
	if (D26.E) then D26.Akislar(true); end
	D26.GucBina(); D26.ToplumBina(); D26.SanayiBina();
end
function D26.DunyaKat(Kat)						-- uyum kodu
	local W = D26.W;
	for _, a in ipairs(BASLIK) do Kat(W[a] + 5000); end
	for i = 0, BUYUK - 1 do local w = W.p[i]; if (w) then for _, a in ipairs(ALANLAR) do Kat(w[a] + 5000); end end end
	for _, b in ipairs(BLOKLAR) do for _, i in ipairs(Sirali(W.uye[b])) do Kat(i); end Kat(W.on[b] and 1000 + W.on[b].ay * 100 + W.on[b].hedef or 0); end
	for _, g in ipairs(W.org) do Kat(g.g); Kat(g.s); for _, i in ipairs(Sirali(g.d)) do Kat(i * 200 + g.d[i]); end end
	for _, v in ipairs(W.dz) do Kat(v[1] * 200 + v[3]); Kat(v[2]); end
	for _, v in ipairs(W.sp) do Kat(v[1] * 100 + v[2] * 10 + v[3]); end
end

---------------------------------------------------------------------
-- Karar kapisi: aileler sirayla numaralanir (1..159). Kosul ve bedel tek yerdedir; ekran da yapay zeka da ayni yere sorar.
---------------------------------------------------------------------
local AILE = { { "NPROG", 1 }, { "NKARSI", 1 }, { "CEVAP", 3 }, { "OZERK", 2 }, { "CIN", 3 }, { "UKR", 4 }, { "PASIFIK", 2 }, { "PALANTIR", 2 }, { "IMAM", 1 }, { "KOTA", 3 }, { "OHILE", 1 }, { "OUYE", 1 }, { "MAYIN", 1 }, { "TARAMA", 1 },
	{ "REZERV", 1 }, { "NUYE", 1 }, { "NONERGE", 2 }, { "NOY", 2 }, { "NDAVET", 8 }, { "AUYE", 1 }, { "AONERGE", 2 }, { "AOY", 2 }, { "AKABUL", 8 }, { "HDESTEK", 4 }, { "HTASFIYE", 4 }, { "MUHTIRA", 1 }, { "ODESTEK", 8 }, { "OVUR", 8 }, { "SUREC", 1 },
	{ "SABOTAJ", 22 }, { "SAG", 22 }, { "MADDE5", 1 },
	{ "BOGAZ", 4 }, { "BOGAZRICA", 1 }, { "EKMEK", 1 }, { "FUTBOL", 2 }, { "SOSYAL", 3 }, { "SIPARIS", 6 }, { "IHRACAT", 3 }, { "LAB", 3 } };
local ILKNO, KARSI = {}, {};
do local n = 0; for _, a in ipairs(AILE) do ILKNO[a[1]] = n; for k = 1, a[2] do KARSI[n + k] = { a[1], k }; end n = n + a[2]; end end
D26.KARARLAR = {};							-- aile -> { olur = f(i, n), bedel = f(i, n), yap = f(i, n) }
function D26.DKod(aile, n) return ILKNO[aile] + (n or 1); end
function D26.DunyaBedel(i, aile, n)
	local k = D26.KARARLAR[aile];
	local b = k.bedel and k.bedel(i, n or 1) or 0;
	return D26.Ayakbagi(i) and b > 0 and Bol(b * 5, 4) or b;		-- iktidardaki odak bizden degilse her sey daha pahali
end
function D26.DunyaOlur(i, aile, n) local k = D26.KARARLAR[aile]; return D26.W.p[i] ~= nil and (not k.olur or k.olur(i, n or 1) == true); end
function D26.DunyaYap(i, aile, n)
	if (not D26.DunyaOlur(i, aile, n)) then return false; end
	local b = D26.DunyaBedel(i, aile, n);
	if (Players[i]:GetGold() < b) then D26.OlayEkle(D26.OLAY.PARA_YOK, i, 0); return false; end
	if (b > 0) then Players[i]:ChangeGold(-b); end
	D26.KARARLAR[aile].yap(i, n or 1);
	return true;
end
function D26.DunyaUygula(i, eylem) local k = KARSI[eylem]; if (k) then D26.DunyaYap(i, k[1], k[2]); end end

---------------------------------------------------------------------
-- Ay basi: ekonomiden once cagrilir ki kota, mayin ve yardim ayni ayin akislarina islesin
---------------------------------------------------------------------
function D26.DunyaAy()
	D26.NukleerAy();
	D26.BlokAy();
	D26.GucAy();
	D26.DenizAy();
	D26.SanayiAy();
	for i = 0, BUYUK - 1 do
		if (D26.W.p[i] and Ayakta(i) and not Players[i]:IsHuman()) then D26.NukleerYapayZeka(i); D26.BlokYapayZeka(i); D26.GucYapayZeka(i); D26.ToplumYapayZeka(i); D26.SanayiYapayZeka(i); end
	end
	for i = 0, BUYUK - 1 do local w = D26.W.p[i]; if (w and Ayakta(i)) then local c = Players[i]:GetCapitalCity(); w.bk = c and c:GetY() * Map.GetGridSize() + c:GetX() or -1; end end
end
-- Ulkeler arasi yakinliga dunya siyasetinin katkisi (eksi = yakin)
function D26.DunyaPuani(a, b) if (not D26.W) then return 0; end return D26.BlokPuani(a, b) + D26.GucPuani(a, b) + D26.DenizPuani(a, b) + D26.SanayiPuani(a, b); end

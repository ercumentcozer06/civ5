-- Dunya 2026: TOPLUM (toplumsal huzur, ekmek, futbol, sosyal medya)
-- Oyunun mutluluk sayisi kalir, ama artik ekonomiye baglidir: enflasyon, issizlik, buyume, savas yorgunlugu ve kitlik onu ayda bir puan oynatir.
-- Ekmek ve sirk yalniz zaman kazandirir: hepsi birden en cok 4 puan, birkac ay surer, tekrarlandikca etkisi azalir.
-- Baslangictaki duzey sifir sayilir; ulkelerin acilistaki dengesi degismez. D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local Sinirla, Bol, Zar, Ayakta, Siyasi, Kat, Yuru = D26.Sinirla, D26.Bol, D26.Zar, D26.Ayakta, D26.Siyasi, D26.Kat, D26.Yuru;
-- Issizlik, binde (2026 sonu; ABD ve Turkiye son aciklanan, otekiler yaklasik)
local ISSIZ = { USA = 40, RUS = 22, TUR = 83, GBR = 52, FRA = 77, DEU = 40, ITA = 60, ESP = 103, POL = 32, AUT = 57, GRC = 82, UKR = 110, AZE = 53, ISR = 30, EGY = 63, SYR = 140, IRQ = 155, IRN = 76, SAU = 35, ARE = 20, QAT = 2, LBY = 185 };
local YORGUN = { UKR = 45, RUS = 30, SYR = 35, ISR = 30, IRN = 25 };			-- savas yorgunlugu
local KUTUP = { USA = 72, ISR = 68, TUR = 66, POL = 64, FRA = 62, GBR = 60, ESP = 60, IRN = 60, LBY = 60, DEU = 56, ITA = 56, IRQ = 56, SYR = 56, AUT = 54, GRC = 54 };	-- kutuplasma (tasarim tahmini)
local PLATFORM = { RUS = 2, IRN = 2, GBR = 1, TUR = 1, DEU = 1, FRA = 1, ITA = 1, ESP = 1, POL = 1, AUT = 1, GRC = 1, AZE = 1, EGY = 1, IRQ = 1, ARE = 1 };	-- 0 acik, 1 kuralli (AB'nin Dijital Hizmetler Yasasi, Turkiye'nin 2026 yasasi), 2 yasak
local KUTUP_HEDEF = { [0] = 78, [1] = 58, [2] = 40 };
-- Milli takimlar: guc (Kasim 2026 siralamasindan yaklasik) ve kita
local TAKIM = { ESP = 96, FRA = 92, GBR = 90, DEU = 86, ITA = 80, USA = 78, IRN = 75, TUR = 75, EGY = 74, AUT = 74, GRC = 72, RUS = 72, UKR = 71, POL = 71, SAU = 64, QAT = 64, IRQ = 64, ARE = 62, ISR = 62, SYR = 56, LBY = 50, AZE = 48 };
local KITA = { USA = "K", IRN = "ASYA", SAU = "ASYA", QAT = "ASYA", IRQ = "ASYA", ARE = "ASYA", SYR = "ASYA", EGY = "AFRIKA", LBY = "AFRIKA" };		-- otekiler Avrupa
D26.RAKIP = { "Argentina", "Brazil", "Portugal", "Netherlands", "Morocco", "Belgium", "Croatia", "Colombia", "Japan", "Mexico", "Senegal", "Switzerland", "Denmark", "South Korea", "Australia", "Uzbekistan", "Jordan", "Nigeria", "Algeria", "Ivory Coast" };
local RGUC = { 94, 88, 88, 86, 86, 82, 80, 80, 79, 79, 78, 78, 76, 77, 76, 68, 64, 76, 76, 75 };
D26.KUPA = { "World Cup", "European Championship", "Asian Cup", "Africa Cup of Nations" };
local KATILAN = { { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15 }, { 3, 4, 6, 7, 12, 13 }, { 9, 14, 15, 16, 17 }, { 5, 11, 18, 19, 20 } };
-- Final ayi (0 = Ocak 2027), kupa, ev sahipleri. Asya Kupasi Kasim 2026'da Ocak 2028'e alindi.
local TAKVIM = { { 6, 4 }, { 12, 3, "SAU" }, { 18, 2, "GBR" }, { 42, 1, "ESP" }, { 48, 3 }, { 66, 2, "TUR", "ITA" }, { 84, 1, "SAU" }, { 96, 3 } };
local ETKINLIK = { "a Formula 1 Grand Prix", "a continental cup final", "a world title fight week" };
D26.ETKINLIK = ETKINLIK;
local KRIZDE = 60;								-- bu duzeyin ustunde sirk ters teper

function D26.EkmekPuani(i) return math.max(1, 3 - Bol(D26.W.p[i].eu, 30)); end
local function Savasan(i) return Teams[Players[i]:GetTeam()]:GetAtWarCount(true); end

---------------------------------------------------------------------
-- Sayilar
---------------------------------------------------------------------
local ENF = { { 6000, -8 }, { 4000, -6 }, { 2500, -4 }, { 1500, -3 }, { 1000, -2 }, { 600, -1 }, { 350, 0 } };
local function EnfPuan(en) for _, x in ipairs(ENF) do if (en >= x[1]) then return x[2]; end end return 1; end
-- Ekonominin huzura katkisi. Baslangictaki deger W.hb'de durur; fark oyunun mutluluk sayisina islenir.
local function EkoPuan(i)
	local e, w = D26.E.p[i], D26.W.p[i];
	return EnfPuan(e.en) - Bol(w.iz, 25) + Sinirla(Bol(e.by, 150), -4, 3) - Bol(w.yo, 10) + (e.du - 1) - (e.imf > 0 and 2 or 0) - (e.tem > 0 and 3 or 0) - Bol(e.ta, 10) - Bol(e.sok, 10);
end
function D26.HuzurHedef(i) return Sinirla(EkoPuan(i) - D26.W.p[i].hb, -12, 8); end
function D26.SosyalMoral(i)						-- acik platform oyalar, yasak kizdirir; baslangictaki duruma gore fark
	local w, k = D26.W.p[i], D26.kod[i];
	local function M(s) return s == 0 and 1 or s == 2 and -1 or 0; end
	return M(w.sm) - M(PLATFORM[k] or 0);
end
function D26.Moral(i)
	local w = D26.W.p[i];
	return Sinirla((w.ea > 0 and w.ek or 0) + (w.ta > 0 and w.tm or 0) + D26.SosyalMoral(i), -3, 4);
end
function D26.HuzurEko(i) local w = D26.W and D26.W.p[i]; return w and w.hp or 0; end
-- Kutuplasma mesruiyeti yer, muhalefeti buyutur (baslangica gore)
local function KutupFark(i) return D26.W.p[i].kt - (KUTUP[D26.kod[i]] or 50); end
function D26.ToplumHalk(i) local w = D26.W and D26.W.p[i]; return w and Sinirla(-Bol(KutupFark(i), 6), -6, 4) + D26.SanayiHalk(i) or 0; end
function D26.ToplumMuhalefet(i) local w = D26.W and D26.W.p[i]; return w and Sinirla(Bol(KutupFark(i), 5), -4, 8) or 0; end
-- Instagram, X ve YouTube Amerikan yasasina bagli: acik platformda Washington'un aglari yarisi kadar asinir
function D26.AgErir(id, j)
	local w = D26.W and D26.W.p[id];
	if (w and w.sm == 0 and D26.kod[j] == "USA" and D26.S.tur % 2 == 0) then return 0; end
	return 1;
end

function D26.ToplumKur()
	for i = 0, BUYUK - 1 do
		local w, k = D26.W.p[i], D26.kod[i];
		if (w) then
			w.iz, w.yo, w.kt, w.sm = ISSIZ[k] or 70, YORGUN[k] or 0, KUTUP[k] or 50, PLATFORM[k] or 0;
			w.hb = D26.E and D26.E.p[i] and EkoPuan(i) or 0;
		end
	end
end
function D26.ToplumBina()
	local G = GameInfoTypes;
	for i = 0, BUYUK - 1 do
		local c = D26.W.p[i] and Ayakta(i) and Players[i]:GetCapitalCity();
		if (c) then
			local h, m = D26.W.p[i].hp, D26.Moral(i);
			local arti, eksi = math.max(0, h) + math.max(0, m), math.max(0, -h) + math.max(0, -m);
			for _, x in ipairs({ { G.BUILDING_D26_REFAH, arti }, { G.BUILDING_D26_SIKINTI, eksi } }) do if (x[1] and c:GetNumRealBuilding(x[1]) ~= x[2]) then c:SetNumRealBuilding(x[1], x[2]); end end
		end
	end
end

---------------------------------------------------------------------
-- Kupalar
---------------------------------------------------------------------
function D26.SiradakiKupa(tur)					-- donus: ay, kupa, ev sahipleri
	for _, x in ipairs(TAKVIM) do if (x[1] >= tur) then return x; end end
	local en;
	for _, x in ipairs({ { 114, 2, 48 }, { 138, 1, 48 }, { 144, 3, 48 } }) do
		local t = x[1]; while (t < tur) do t = t + x[3]; end
		if (en == nil or t < en[1]) then en = { t, x[2] }; end
	end
	return en;
end
function D26.TakimGucu(i) return (TAKIM[D26.kod[i]] or 50) + Bol(D26.W.p[i].tg, 5); end
function D26.KupayaGider(i, kupa)
	local k = D26.kod[i];
	if (not TAKIM[k] or not Ayakta(i)) then return false; end
	local kita = KITA[k] or "AVRUPA";
	if ((kupa == 2 and kita ~= "AVRUPA") or (kupa == 3 and kita ~= "ASYA") or (kupa == 4 and kita ~= "AFRIKA")) then return false; end
	if (k == "RUS" and D26.Savasta(i, D26.Kisi("UKR"))) then return false; end		-- FIFA ve UEFA'nin 2022 karari
	return D26.TakimGucu(i) >= (kupa == 1 and 64 or kupa == 2 and 60 or 40);
end
local function KupaOyna(x)
	local W, l = D26.W, {};
	local ev = {}; for n = 3, #x do local h = D26.Kisi(x[n]); if (h and Savasan(h) == 0) then ev[h] = true; end end	-- savastaki ulkeden kupa alinir
	for i = 0, BUYUK - 1 do
		if (W.p[i] and (ev[i] or D26.KupayaGider(i, x[2]))) then l[#l + 1] = { D26.TakimGucu(i) * 2 + (ev[i] and 14 or 0) + Game.Rand(60, "D26 kupa"), i }; end
	end
	for _, n in ipairs(KATILAN[x[2]]) do l[#l + 1] = { RGUC[n] * 2 + 6 + Game.Rand(60, "D26 kupa"), 100 + n }; end
	table.sort(l, function(a, b) if (a[1] ~= b[1]) then return a[1] > b[1]; end return a[2] < b[2]; end);
	for s, t in ipairs(l) do
		local i = t[2];
		if (i < BUYUK) then
			local w, u = W.p[i], D26.S.p[i];
			local m, ay = 0, 0;
			if (s == 1) then m, ay = 4, 8; elseif (s == 2) then m, ay = 3, 6; elseif (s <= 4) then m, ay = 2, 5; elseif (s <= 8) then m, ay = 1, 3; elseif ((TAKIM[D26.kod[i]] or 0) >= 78) then m, ay = -1, 3; end
			if (m > 1 and u.kriz >= KRIZDE) then m = Bol(m, 2); end			-- karni ac olana kupa yetmez
			if (m ~= 0) then w.tm, w.ta = m, ay; end
			if (s == 1) then Siyasi(i, "m", 5); Siyasi(i, "d", -3); end
			if (ev[i]) then
				if (u.kriz >= KRIZDE) then Siyasi(i, "d", 6); Siyasi(i, "m", -3); else Siyasi(i, "m", 3); D26.Kirginlik(i, -3); end
			end
			D26.OlayEkle(D26.OLAY.TAKIM, i, x[2], s);
		end
	end
	D26.OlayEkle(D26.OLAY.KUPA, x[2], l[1][2], l[2][2]);
end

---------------------------------------------------------------------
-- Ay basi (ekonomiden sonra)
---------------------------------------------------------------------
function D26.ToplumAy()
	local W, tur = D26.W, D26.S.tur;
	local x = D26.SiradakiKupa(tur);
	if (x and x[1] == tur and W.km ~= tur) then W.km = tur; KupaOyna(x); end
	for i = 0, BUYUK - 1 do
		local w, e, u = W.p[i], D26.E.p[i], D26.S.p[i];
		if (w and e and u and Ayakta(i)) then
			local k = D26.kod[i];
			local is = (ISSIZ[k] or 70) + Sinirla(Bol(D26_V.eko[k][13] - e.by, 15), -20, 120) + e.is + (1 - e.du) * 8;
			w.iz = Sinirla(Yuru(w.iz, is, 2), 1, 400);
			local sv = Savasan(i);
			if (sv > 0) then w.yo = Yuru(w.yo, math.min(90, 35 + 15 * sv), 1); else w.yo = Yuru(w.yo, 0, 2); end
			w.kt = Yuru(w.kt, KUTUP_HEDEF[w.sm] + (w.lb == 3 and 4 or 0), D26.S.tur % 2);
			if (w.kt >= 70 and tur % 6 == 0 and D26.Asiri(i)) then Kat(i, "as", 1); end
			if (w.ea > 0) then w.ea = w.ea - 1; if (w.ea == 0) then w.ek = 0; end end
			if (w.ta > 0) then w.ta = w.ta - 1; if (w.ta == 0) then w.tm = 0; end end
			w.eu = math.max(0, w.eu - 1);
			if (tur % 2 == 0) then w.tg = math.max(0, w.tg - 1); end
			if (w.ty > 0) then w.ty = w.ty - 1; end
			if (w.te > 0) then
				w.te = w.te - 1;
				if (w.te == 0) then
					if (sv > 0) then D26.OlayEkle(D26.OLAY.EVSAHIBI, i, 3, tur % 3 + 1);
					elseif (u.kriz >= KRIZDE) then Siyasi(i, "d", 6); Siyasi(i, "m", -3); D26.OlayEkle(D26.OLAY.EVSAHIBI, i, 2, tur % 3 + 1);
					else if (w.ta == 0 or w.tm < 2) then w.tm, w.ta = 2, 4; end Siyasi(i, "m", 2); D26.Kirginlik(i, -4); Players[i]:ChangeGold(Bol(D26.Uretim(i), 8)); D26.OlayEkle(D26.OLAY.EVSAHIBI, i, 1, tur % 3 + 1); end
				end
			end
			local once, hedef = w.hp, D26.HuzurHedef(i);
			w.hp = Yuru(w.hp, hedef, hedef <= w.hp - 6 and 2 or 1);
			if (once > -5 and w.hp <= -5) then D26.OlayEkle(D26.OLAY.HUZUR, i, 0); elseif (once <= -5 and w.hp > -5) then D26.OlayEkle(D26.OLAY.HUZUR, i, 1); end
		end
	end
	D26.ToplumBina();
end

---------------------------------------------------------------------
-- Kararlar
---------------------------------------------------------------------
local K, O = D26.KARARLAR, D26.OLAY;
K.EKMEK = { olur = function(i) return D26.W.p[i].ea == 0 and D26.E.p[i].imf == 0; end, bedel = function(i) return math.max(50, Bol(D26.Uretim(i), 3)); end,		-- IMF varken zam yok
	yap = function(i)
		local w, e, u = D26.W.p[i], D26.E.p[i], D26.S.p[i];
		w.ek, w.ea = D26.EkmekPuani(i), 6; w.eu = math.min(100, w.eu + 36);
		e.bas = Sinirla(e.bas + 25, 0, 400); e.cap = Sinirla(e.cap + 60, 50, 30000);		-- fatura: birkac ay sonra gelen enflasyon
		if (u.secim > 0 and u.secim <= 6) then Siyasi(i, "m", 3); end
		D26.OlayEkle(O.EKMEK, i, w.ek);
	end };
K.FUTBOL = { olur = function(i, n) local w = D26.W.p[i]; if (n == 1) then return TAKIM[D26.kod[i]] ~= nil and w.tg <= 90; end return w.te == 0 and w.ty == 0 and Savasan(i) == 0; end,
	bedel = function(i, n) return n == 1 and math.max(40, Bol(D26.Uretim(i), 8)) or math.max(80, Bol(D26.Uretim(i), 3)); end,
	yap = function(i, n)
		local w = D26.W.p[i];
		if (n == 1) then w.tg = math.min(100, w.tg + 20); D26.OlayEkle(O.EVSAHIBI, i, 4, 0); return; end
		w.te, w.ty = 6, 24; D26.OlayEkle(O.EVSAHIBI, i, 0, 0);
	end };
K.SOSYAL = { olur = function(i, n) return D26.W.p[i].sm ~= n - 1; end, bedel = function(i, n) return n == 1 and 0 or 40; end,
	yap = function(i, n)
		local w, b = D26.W.p[i], D26_SIYASET[D26.kod[i]];
		local once = w.sm;
		w.sm = n - 1;
		if (n == 3) then Siyasi(i, "d", 7); Siyasi(i, "m", (b and b.serbest) and -7 or -3); D26.Kirginlik(i, 6);
		elseif (once == 2) then Siyasi(i, "d", -3); Siyasi(i, "m", 2); D26.Kirginlik(i, -4);
		elseif (n == 2) then D26.Kirginlik(i, 3);
		else D26.Kirginlik(i, -3); end
		D26.OlayEkle(O.SOSYAL, i, n - 1, once);
	end };

function D26.ToplumYapayZeka(i)
	local w, u, k, altin = D26.W.p[i], D26.S.p[i], D26.kod[i], Players[i]:GetGold();
	local b = D26_SIYASET[k];
	local serbest = b and b.serbest;
	if (w.ea == 0 and w.eu < 40 and ((serbest and u.secim > 1 and u.secim <= 4) or w.hp <= -5 or u.m < 30) and altin > 3 * D26.DunyaBedel(i, "EKMEK") and Zar(35, "D26 ekmek")) then D26.DunyaYap(i, "EKMEK"); return; end
	if ((D26.S.tur + i) % 6 ~= 0) then return; end
	if ((k == "SAU" or k == "QAT" or k == "ARE" or k == "AZE" or k == "TUR" or k == "ESP") and w.te == 0 and w.ty == 0 and u.kriz < KRIZDE - 5 and altin > 4 * D26.DunyaBedel(i, "FUTBOL", 2) and Zar(25, "D26 ev sahipligi")) then D26.DunyaYap(i, "FUTBOL", 2); return; end
	if (not serbest and w.sm < 2 and u.d >= 50 and altin > 200 and Zar(20, "D26 platform yasagi")) then D26.DunyaYap(i, "SOSYAL", 3);
	elseif (serbest and w.sm == 2 and altin > 100 and Zar(30, "D26 platform acilisi")) then D26.DunyaYap(i, "SOSYAL", 2); end
end

-- Dunya 2026: NUKLEER (uzun, orta, kisa menzil; gizli program ve yayilma zinciri; Olu El ve karsilik)
-- Patlamanin kendisi, grafigi ve hasari tamamen oyunundur (MISSION_NUKE). Burada yalniz kimin neyi, nereye kadar atabildigi ve vurulanin ne yaptigi belirlenir.
-- Yapay zekanin basliklari haritada birlik olarak durmaz (oyunun kendi yapay zekasi onlari sebepsiz atabiliyor), depoda sayilir ve ancak bu kurallarla atilir.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local Sinirla, Bol, Zar, Ayakta, Savasta, Siyasi = D26.Sinirla, D26.Bol, D26.Zar, D26.Ayakta, D26.Savasta, D26.Siyasi;
local SINIF = { "uzun", "orta", "kisa" };
local DEPO = { uzun = "il", orta = "io", kisa = "ik" };
D26.SINIF = SINIF;

-- Programa sifirdan baslamayanlar: 2026 sonunda bilinen altyapi (tasarim tahmini). Istek yalniz buyuk guc olmak isteyenlerde vardir.
local BASLA = { IRN = 58, DEU = 35, UKR = 25, ITA = 25, ESP = 20, SAU = 12, TUR = 10, POL = 10, ARE = 8, EGY = 6, AUT = 5, GRC = 4, IRQ = 2 };
local ISTEK = { IRN = 60, TUR = 30, SAU = 30, EGY = 15, UKR = 20, POL = 10, GRC = 5, DEU = 5 };
local RAKIP = { SAU = { "IRN", "TUR" }, TUR = { "IRN", "GRC", "SAU", "EGY" }, EGY = { "SAU", "TUR", "IRN" }, GRC = { "TUR" }, POL = {}, DEU = {}, UKR = {}, IRN = {} };
local STOK = { USA = { 0, 3 }, RUS = { 2, 4 }, FRA = { 0, 1 } };			-- acilista haritaya konmayan orta ve kisa menzilli basliklar
local ESKI = {}; for _, k in ipairs(D26_V.nukleer) do ESKI[k] = true; end
D26.BASLIK_SINIRI = 5;						-- yeni nukleer devletin yapabilecegi baslik
D26.BASLIK_ARASI = 8;						-- iki baslik arasi ay

function D26.Fuze(i, s) return (D26_V.fuze[D26.kod[i]] or D26_V.fuze.GENEL)[s]; end		-- { birlik tipi, menzil (kare), km, ad }
function D26.NukleerMi(i) local w = D26.W and D26.W.p[i]; return w ~= nil and w.nk >= 100; end
local TIP;
local function TipSinifi(t)
	if (not TIP) then TIP = {}; for _, f in pairs(D26_V.fuze) do for s, x in pairs(f) do if (GameInfoTypes[x[1]]) then TIP[GameInfoTypes[x[1]]] = s; end end end end
	return TIP[t];
end
-- Patlayan fuze oyunda hemen silinmez, "olmek uzere" isaretiyle bir sure listede kalir; sayilirsa ayni fuze yeniden atilir
local function Fuzesi(u) if (u:IsDelayedDeath()) then return nil; end return TipSinifi(u:GetUnitType()); end
-- Bir ulkenin basliklari: depodakiler ve haritadaki birlikler
function D26.Cephane(i)
	local w = D26.W.p[i];
	local n = { uzun = w.il, orta = w.io, kisa = w.ik };
	for u in Players[i]:Units() do local s = Fuzesi(u); if (s) then n[s] = n[s] + 1; end end
	return n, n.uzun + n.orta + n.kisa;
end
-- i'nin s sinifi fuzesi j'nin baskentine (ya da verilen kareye) yetisir mi: en yakin kendi sehrinden olculur
function D26.Ulasir(i, s, x, y)
	local f = D26.Fuze(i, s);
	if (not f) then return false; end
	for c in Players[i]:Cities() do if (Map.PlotDistance(c:GetX(), c:GetY(), x, y) <= f[2]) then return true; end end
	return false;
end
-- i'nin h'ye gercekten yetisen basliklari: haritadaki fuze durdugu yerden (denizalti dahil), depodaki en yakin sehirden olculur
function D26.UlasanBaslik(i, h)
	local w, t, hedef = D26.W.p[i], 0, {};
	for c in Players[h]:Cities() do hedef[#hedef + 1] = { c:GetX(), c:GetY() }; end
	for u in Players[i]:Units() do
		local s = Fuzesi(u); local f = s and D26.Fuze(i, s);
		if (f) then for _, z in ipairs(hedef) do if (Map.PlotDistance(u:GetX(), u:GetY(), z[1], z[2]) <= f[2]) then t = t + 1; break; end end end
	end
	for _, s in ipairs(SINIF) do
		if (w[DEPO[s]] > 0) then for _, z in ipairs(hedef) do if (D26.Ulasir(i, s, z[1], z[2])) then t = t + w[DEPO[s]]; break; end end end
	end
	return t;
end
-- Karsilikli yok olus: iki tarafin da fuzesi otekine yetisir ve ikisinin de ikinci vurusu tamamdir. 3 karsilikli, 2 yalniz i vurabilir, 1 yalniz h vurabilir, 0 hicbiri
function D26.Denge(i, h)
	local a, b = D26.UlasanBaslik(i, h) > 0, D26.UlasanBaslik(h, i) > 0;
	return a and b and 3 or a and 2 or b and 1 or 0;
end

function D26.NukleerKur()
	for i = 0, BUYUK - 1 do
		local w, k = D26.W.p[i], D26.kod[i];
		if (w) then
			w.nk = ESKI[k] and 100 or BASLA[k] or 0;
			w.nd = ESKI[k] and 100 or 0;
			local x = STOK[k]; if (x) then w.io, w.ik = x[1], x[2]; end
			if (k == "IRN") then w.np, w.ny = 1, 1; end			-- denetciler iceri alinmiyor, herkes suphelenmis durumda
		end
	end
end

---------------------------------------------------------------------
-- Atis
---------------------------------------------------------------------
-- Patlama iki kare yayilir; ucuncu bir ulkeye degecekse oyun atisa izin vermez. Sehri yine vuran en yakin uygun kare aranir.
local function HedefKare(u, x, y)
	if (u:CanNukeAt(x, y)) then return x, y; end
	for r = 1, 2 do
		for dx = -r, r do for dy = -r, r do
			local q = Map.PlotXYWithRangeCheck(x, y, dx, dy, r);
			if (q and u:CanNukeAt(q:GetX(), q:GetY())) then return q:GetX(), q:GetY(); end
		end end
	end
end
function D26.Firlat(i, s, x, y)
	local f, w, p = D26.Fuze(i, s), D26.W.p[i], Players[i];
	if (not f) then return false; end
	local tip, u, depodan = GameInfoTypes[f[1]], nil, false;
	for b in p:Units() do if (u == nil and b:GetUnitType() == tip and not b:IsDelayedDeath() and Map.PlotDistance(b:GetX(), b:GetY(), x, y) <= f[2]) then u = b; end end
	if (u == nil and w[DEPO[s]] > 0) then
		local en, yer = 999, nil;
		for c in p:Cities() do local d = Map.PlotDistance(c:GetX(), c:GetY(), x, y); if (d > 0 and d <= f[2] and d < en) then en, yer = d, c; end end
		if (yer) then u = p:InitUnit(tip, yer:GetX(), yer:GetY()); depodan = u ~= nil; end
	end
	if (u == nil) then return false; end
	local hedef, takim = Map.GetPlot(x, y), p:GetTeam();
	hedef:ChangeVisibilityCount(takim, 1, -1, true, true);				-- uydu goruntusu: hedef atis aninda gorulur
	local hx, hy = HedefKare(u, x, y);
	if (hx) then
		if (depodan) then w[DEPO[s]] = w[DEPO[s]] - 1; end
		print("D26|atis|" .. i .. "|" .. s .. "|" .. u:GetX() .. "," .. u:GetY() .. ">" .. hx .. "," .. hy);
		u:PushMission(MissionTypes.MISSION_NUKE, hx, hy);
	elseif (depodan) then u:Kill(true, -1); end
	hedef:ChangeVisibilityCount(takim, -1, -1, true, true);
	return hx ~= nil;
end

-- Oyun fuzeyi yalniz sahibinin sirasi acikken atesler (olculdu: baska ulkenin sirasinda verilen atis emri sessizce dusuyor).
-- Bu yuzden karsilik once emir olarak yazilir, o ulkenin kendi PlayerDoTurn'unde atilir.
function D26.Karsilik(i, h, tam, adet) local l = D26.W.emir; l[#l + 1] = { i, h, tam and 1 or 0, adet }; end
-- "tam" hepsi, once baskent; "olculu" vurulan sehir sayisinin bir fazlasi, baskent haric
local function Ates(i, h, tam, adet)
	local l = {};
	for c in Players[h]:Cities() do
		local bas = c:IsCapital();
		if (tam or not bas) then l[#l + 1] = { x = c:GetX(), y = c:GetY(), n = (bas and 1000 or 0) + c:GetPopulation(), no = c:GetID() }; end
	end
	table.sort(l, function(a, b) if (a.n == b.n) then return a.no < b.no; end return a.n > b.n; end);
	local n = 0;
	for tur = 1, tam and 2 or 1 do
		for _, h2 in ipairs(l) do
			if (n >= adet) then break; end
			local c = Map.GetPlot(h2.x, h2.y):GetPlotCity();
			if (c and c:GetOwner() == h) then
				for k = 3, 1, -1 do if (D26.Firlat(i, SINIF[k], h2.x, h2.y)) then n = n + 1; break; end end		-- yakin hedefe kisa menzilli gider, uzun menzil uzaga kalir
			end
		end
	end
	return n;
end

function D26.EmirleriAt(id)							-- sirasi gelen ulkenin bekleyen atislari
	local W, kalan, l = D26.W, {}, {};
	if (not W or #W.emir == 0) then return; end
	for _, e in ipairs(W.emir) do if (e[1] == id) then l[#l + 1] = e; else kalan[#kalan + 1] = e; end end
	if (#l == 0) then return; end
	W.emir = kalan;
	for _, e in ipairs(l) do
		if (Players[id]:IsAlive() and Players[e[2]]:IsAlive()) then
			if (not Savasta(id, e[2])) then D26.SavasAc(id, e[2]); end
			local function Stok() local n, w = D26.Cephane(id), W.p[id]; return n.uzun .. "/" .. n.orta .. "/" .. n.kisa .. " depo " .. w.il .. "/" .. w.io .. "/" .. w.ik; end
			local once = Stok(); print("D26|emir|" .. id .. ">" .. e[2] .. "|" .. Ates(id, e[2], e[3] == 1, e[4]) .. " fuze|" .. once .. " > " .. Stok());
		end
	end
	D26.DunyaKaydet();
end

-- Oyunun olayi iki bilgisayarda benzetimin ayni aninda calisir; burada yalniz not alinir, sonucu siradaki PlayerDoTurn isler.
if (GameEvents.NuclearDetonation) then
	GameEvents.NuclearDetonation.Add(function(a, x, y)
		if (D26.W and a >= 0 and x and y) then D26.W.vur[#D26.W.vur + 1] = { a, x, y }; print("D26|patlama|" .. a .. "|" .. x .. "," .. y); D26.DunyaKaydet(); end
	end);
end

local function DunyaTepkisi(a)						-- nukleer silah kullanan yalniz kalir
	for j = 0, BUYUK - 1 do
		if (j ~= a and D26.E.p[j] and Ayakta(j) and not Players[j]:IsHuman() and not Savasta(a, j) and D26.IliskiPuani(j, a) > -60) then D26.E.amb[j * 100 + a] = true; end
	end
	Siyasi(a, "m", -12); Siyasi(a, "kriz", 18); Siyasi(a, "d", 8);
	D26.W.tir = Sinirla(D26.W.tir + 25, 0, 100);
end

function D26.NukleerIsle()
	local W = D26.W;
	if (not W or #W.vur == 0) then return; end
	local l, en, vuran, haber, hk = W.vur, Map.GetGridSize(), {}, {}, {};
	W.vur = {};
	for _, v in ipairs(l) do
		local a, x, y = v[1], v[2], v[3];
		local kare = Map.GetPlot(x, y);
		if (a < BUYUK and W.p[a]) then vuran[a] = true; end
		for i = 0, BUYUK - 1 do
			local w = W.p[i];
			if (w and i ~= a and Players[i]:IsAlive()) then
				local n, bas = 0, w.bk >= 0 and Map.PlotDistance(w.bk % en, Bol(w.bk, en), x, y) <= 2;
				for c in Players[i]:Cities() do if (Map.PlotDistance(c:GetX(), c:GetY(), x, y) <= 2) then n = n + 1; end end
				if (n == 0 and (bas or (kare and kare:GetOwner() == i))) then n = 1; end
				if (n > 0) then
					w.ns, w.nv, w.nm = w.ns + n, a, 3;		-- insan oyuncunun cevap verebilecegi iki ay
					if (bas) then w.nc = 1; end
					local z = hk[a * 100 + i];			-- ayni ulkeye giden fuzeler tek haber olur
					if (not z) then z = { a, i, 0, 0 }; hk[a * 100 + i] = z; haber[#haber + 1] = z; end
					z[3] = z[3] + 1; if (bas) then z[4] = 1; end
				end
			end
		end
	end
	for _, z in ipairs(haber) do D26.OlayEkle(D26.OLAY.NUKE, z[1], z[2], z[3] * 2 + z[4]); end
	for a = 0, BUYUK - 1 do if (vuran[a]) then DunyaTepkisi(a); end end
	for i = 0, BUYUK - 1 do
		local w = W.p[i];
		if (w and w.ns > 0 and w.nv >= 0 and Players[i]:IsAlive() and Players[w.nv]:IsAlive() and w.nv < BUYUK) then
			local h = w.nv;
			local top = D26.UlasanBaslik(i, h);
			local function Bitti() w.ns, w.nc, w.nm, w.nv = 0, 0, 0, -1; end
			if (top > 0 and w.nd >= 100 and (w.nc == 1 or w.ns >= 3)) then		-- Olu El: komuta vurulsa da karsilik gider, kimseye sorulmaz
				Bitti(); D26.OlayEkle(D26.OLAY.OLU_EL, i, h); D26.Karsilik(i, h, true, 12);
			elseif (top > 0 and not Players[i]:IsHuman()) then
				local n = w.ns + 1; Bitti(); D26.OlayEkle(D26.OLAY.KARSILIK, i, h); D26.Karsilik(i, h, false, n);
			elseif (top == 0) then
				if (w.nk >= 100 and (w.nc == 1 or w.ns >= 3) and select(2, D26.Cephane(i)) > 0) then D26.OlayEkle(D26.OLAY.OLU_EL, i, h, 1); end	-- fuzesi var ama saldirana yetismiyor (Israil > ABD)
				local abd = D26.Kisi("USA");						-- semsiye: basligi olmayan muttefik adina Washington karar verir
				if (abd and abd ~= h and abd ~= i and W.uye.NATO[i] and W.uye.NATO[abd] and not W.uye.NATO[h] and D26.UlasanBaslik(abd, h) > 0) then
					if (Players[abd]:IsHuman()) then local z = W.p[abd]; z.nv, z.nm, z.ns = h, 3, math.max(z.ns, 1);
					elseif (Zar(35 + Bol(W.nb, 2), "D26 semsiye")) then
						if (not Savasta(abd, h)) then D26.SavasAc(abd, h); end
						D26.OlayEkle(D26.OLAY.KARSILIK, abd, h); D26.Karsilik(abd, h, false, 2);
					end
				end
				Bitti();
			end
		end
	end
end

---------------------------------------------------------------------
-- Program
---------------------------------------------------------------------
function D26.Istek(i)							-- bombayi ne kadar istiyor (yapay zeka 50'den sonra baslar)
	local k, W = D26.kod[i], D26.W;
	local n = ISTEK[k];
	if (not n or D26.NukleerMi(i)) then return 0; end
	for _, r in ipairs(RAKIP[k]) do
		local j = D26.Kisi(r);
		if (j) then if (D26.NukleerMi(j)) then n = n + 35; elseif (W.p[j].np == 1 and W.p[j].ny == 1) then n = n + 8; end end
	end
	local abd = D26.Kisi("USA");
	if (W.uye.NATO[i] and not (abd and W.uye.NATO[abd])) then n = n + 35; end	-- Amerikan semsiyesi kalkinca herkes kendi basinin caresine bakar
	if (k == "UKR" and W.ua < 50) then n = n + 20; end
	return Sinirla(n, 0, 100);
end
-- Sifirdan bomba uc yil kadar surer (Turkiye ayda 3 puan); altyapisi hazir olan (Iran, Almanya, Ukrayna) cok daha yakindir
function D26.ProgramHizi(i) return 1 + Bol(D26.S.p[i].k, 45) + (D26_V.ulke[D26_V.tip[D26.kod[i]]].duzey >= 3 and 1 or 0) - (D26.W.p[i].ny == 1 and 1 or 0); end			-- ortaya cikan program saklanarak, yavas yurur
function D26.ProgramGideri(i) return math.max(6, Bol(D26.Uretim(i), 10)); end
function D26.IfsaSansi(i)						-- programin bu ay ortaya cikma ihtimali
	local w, u, en = D26.W.p[i], D26.S.p[i], 0;
	for _, k in ipairs({ "USA", "ISR", "GBR" }) do local j = D26.Kisi(k); if (j and j ~= i) then en = math.max(en, (u.ag[j] or 0) + (D26.W.p[j].pl == 1 and 15 or 0)); end end
	return 2 + Bol(w.nk, 15) + Bol(en, 15);
end
-- Amerikan guvencesi altindaki ulke once ozerklesmeden bu yola giremez
function D26.ProgramAcik(i) return not D26.NukleerMi(i) and (D26.Hami(i) == nil or D26.W.p[i].oz >= 50); end

local function Yakalandi(i)
	local w, abd = D26.W.p[i], D26.Kisi("USA");
	w.ny = 1; D26.OlayEkle(D26.OLAY.PROGRAM_IFSA, i);
	Siyasi(i, "kriz", 5);
	if (abd and abd ~= i and not Players[abd]:IsHuman()) then
		if (D26.Hami(i) == abd) then D26.Kirginlik(i, 35); elseif (D26.IliskiPuani(abd, i) > -60) then D26.E.amb[abd * 100 + i] = true; end
	elseif (abd and abd ~= i and D26.Hami(i) == abd) then D26.Kirginlik(i, 25); end
	if (not D26.Uye("AB", i) and not D26.BirlikYaptirimi(i)) then D26.OnergeAc("AB", D26.TIP.AB.YAPTIRIM, i, D26.Kisi("DEU") or -1); end
end
function D26.BaslikEkle(i, s)
	local f, p, w = D26.Fuze(i, s), Players[i], D26.W.p[i];
	if (p:IsHuman()) then
		local c = p:GetCapitalCity();
		if (c) then p:ChangeNumResourceTotal(GameInfoTypes.RESOURCE_URANIUM, s == "kisa" and 1 or 2, true); p:InitUnit(GameInfoTypes[f[1]], c:GetX(), c:GetY()); end
	else w[DEPO[s]] = w[DEPO[s]] + 1; end
end
local function EnUzun(i) return D26.Fuze(i, "uzun") and "uzun" or D26.Fuze(i, "orta") and "orta" or "kisa"; end
D26.EnUzunSinif = EnUzun;

function D26.NukleerAy()
	for i = 0, BUYUK - 1 do
		local w, p, k = D26.W.p[i], Players[i], D26.kod[i];
		if (w and Ayakta(i)) then
			-- Yapay zekanin haritadaki basliklari depoya, insanin depodakileri haritaya
			if (not p:IsHuman()) then
				local l = {};
				for u in p:Units() do local s = Fuzesi(u); if (s) then l[#l + 1] = { u, s }; end end
				for _, x in ipairs(l) do x[1]:Kill(true, -1); w[DEPO[x[2]]] = w[DEPO[x[2]]] + 1; end
			else
				for _, s in ipairs(SINIF) do if (w[DEPO[s]] > 0) then w[DEPO[s]] = w[DEPO[s]] - 1; D26.BaslikEkle(i, s); end end
			end
			if (w.nm > 0) then								-- cevap suresi
				w.nm = w.nm - 1;
				if (w.nm == 0 and w.nv >= 0) then D26.OlayEkle(D26.OLAY.SUSTU, i, w.nv); Siyasi(i, "m", -6); w.nv, w.ns, w.nc = -1, 0, 0; end
			end
			if (w.np == 1 and w.nk < 100) then
				local g = D26.ProgramGideri(i);
				if (p:GetGold() >= g) then
					p:ChangeGold(-g); w.nk = math.min(100, w.nk + D26.ProgramHizi(i));
					if (w.nk >= 100) then
						w.np, w.nt = 0, 0; D26.BaslikEkle(i, EnUzun(i)); D26.OlayEkle(D26.OLAY.BOMBA, i);
						Siyasi(i, "m", 10); Siyasi(i, "o", 5);
						if (w.ny == 0) then Yakalandi(i); end
					elseif (w.ny == 0 and Zar(D26.IfsaSansi(i), "D26 program ifsa")) then Yakalandi(i); end
				end
			elseif (w.nk >= 100 and not ESKI[k]) then				-- yeni nukleer devlet cephanesini yavas yavas kurar
				local _, n = D26.Cephane(i);
				w.nt = w.nt + 1;
				if (w.nt >= D26.BASLIK_ARASI) then w.nt = 0; if (n < D26.BASLIK_SINIRI) then D26.BaslikEkle(i, EnUzun(i)); end end
			end
		end
	end
end

---------------------------------------------------------------------
-- Kararlar
---------------------------------------------------------------------
local K = D26.KARARLAR;
K.NPROG = { olur = function(i) return D26.W.p[i].np == 1 or D26.ProgramAcik(i); end,
	yap = function(i) local w = D26.W.p[i]; w.np = 1 - w.np; if (w.np == 0 and w.ny == 1) then w.ny = 0; w.ks = math.max(0, w.ks - 15); D26.OlayEkle(D26.OLAY.PROGRAM_DURDU, i); else D26.OlayEkle(D26.OLAY.PROGRAM_GIZLI, i, w.np); end end };
K.NKARSI = { olur = function(i) return D26.NukleerMi(i) and D26.W.p[i].nd < 100; end, bedel = function(i) return Bol(D26.Uretim(i), 2); end,
	yap = function(i) local w = D26.W.p[i]; w.nd = math.min(100, w.nd + 20); if (w.nd >= 100) then D26.OlayEkle(D26.OLAY.OLU_EL_KURULDU, i); end end };
K.CEVAP = { olur = function(i) local w = D26.W.p[i]; return w.nv >= 0 and w.nm > 0 and Players[w.nv]:IsAlive(); end,
	yap = function(i, n)
		local w = D26.W.p[i]; local h, s = w.nv, w.ns;
		w.nv, w.nm, w.ns, w.nc = -1, 0, 0, 0;
		if (n == 3) then D26.OlayEkle(D26.OLAY.SUSTU, i, h); Siyasi(i, "m", 4); return; end
		if (not Savasta(i, h)) then D26.SavasAc(i, h); end
		D26.OlayEkle(D26.OLAY.KARSILIK, i, h); D26.Karsilik(i, h, n == 1, n == 1 and 12 or s + 1);
	end };
D26.SABOTAJ_AG = 25;
function D26.SabotajSansi(i, j) return Sinirla(25 + Bol((D26.S.p[j].ag[i] or 0) + (D26.W.p[i].pl == 1 and 15 or 0), 2) - Bol(D26.S.p[j].k, 5), 5, 80); end
K.SABOTAJ = { olur = function(i, n) local w = D26.W.p[n - 1]; return w ~= nil and i ~= n - 1 and Ayakta(n - 1) and w.nk < 100 and w.np == 1 and (D26.S.p[n - 1].ag[i] or 0) >= D26.SABOTAJ_AG; end,
	bedel = function(i, n) return 100 + 2 * D26.S.p[n - 1].k; end,
	yap = function(i, n)
		local j = n - 1; local w = D26.W.p[j];
		if (Zar(D26.SabotajSansi(i, j), "D26 sabotaj")) then w.nk = math.max(0, w.nk - 12 - Game.Rand(14, "D26 sabotaj zarari")); w.ny = 1; D26.OlayEkle(D26.OLAY.SABOTAJ, j, 1);
		else D26.S.p[j].ag[i] = Bol(D26.S.p[j].ag[i], 2); D26.OlayEkle(D26.OLAY.SABOTAJ, j, 0); end
		D26.IzBirak(i, j, 5);
	end };

function D26.NukleerYapayZeka(i)
	local w, p, k = D26.W.p[i], Players[i], D26.kod[i];
	local altin = p:GetGold();
	if (w.nk < 100) then
		local ist = D26.Istek(i);
		if (w.np == 0) then
			if (ist >= 50 and altin > 250) then if (D26.ProgramAcik(i)) then if (Zar(4, "D26 program karari")) then D26.DunyaYap(i, "NPROG"); end elseif (D26.S.tur % 6 == 0) then D26.DunyaYap(i, "OZERK", 1); end end
		elseif (ist < 35 or (w.ny == 1 and w.ks >= 70 and Zar(10, "D26 programdan vazgec"))) then D26.DunyaYap(i, "NPROG"); end
	elseif (w.nd < 100 and altin > 500 and D26.S.tur % 6 == i % 6) then D26.DunyaYap(i, "NKARSI"); end
	-- Yayilmaya karsi: ortaya cikmis programa Israil ve ABD sabotajla karsilik verir
	if ((k == "ISR" or k == "USA") and altin > 500 and (D26.S.tur + i) % 4 == 0) then
		for j = 0, BUYUK - 1 do
			local z = D26.W.p[j];
			if (z and z.np == 1 and z.ny == 1 and z.nk >= 40 and D26.IliskiPuani(i, j) >= 30 and D26.DunyaOlur(i, "SABOTAJ", j + 1)) then D26.DunyaYap(i, "SABOTAJ", j + 1); break; end
		end
	end
	-- Son care: varligi tehlikeye giren nukleer devlet vurur (Israil'in Samson secenegi, Rusya'nin doktrini)
	if (w.nk >= 100) then
		local _, top = D26.Cephane(i);
		local esik = k == "ISR" and 75 or 60;
		if (top > 0 and w.sh > 0 and p:GetNumCities() * 100 <= w.sh * esik) then
			for j = 0, BUYUK - 1 do
				if (Ayakta(j) and D26.kod[j] and Savasta(i, j)) then
					local onun = 0;									-- kaybettigi sehirler gercekten bu dusmanda mi
					for c in Players[j]:Cities() do if (c:GetOriginalOwner() == i) then onun = onun + 1; end end
					if (onun >= 2 and D26.UlasanBaslik(i, j) > 0 and Zar(30, "D26 son care")) then D26.OlayEkle(D26.OLAY.SON_CARE, i, j); D26.Karsilik(i, j, false, 2); break; end
				end
			end
		end
	end
end

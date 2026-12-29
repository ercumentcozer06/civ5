-- Dunya 2026: GELECEK (cip bagimliligi, otomasyon ve issizlik, siber savas, fuzyon, AGI yarisi)
-- D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla. Durum D26.E icinde saklanir.
-- e.os: otomatik fabrikali sehir yuzdesi, e.is: issizlik soku (0..100), e.ca: cip erisimi (0 kesik 1 acik 2 yerli)
-- e.ag: AGI kuruldu mu
-- E.gi: ilk ulasani duyurulmus teknolojiler (bit), E.agi: AGI'yi ilk kuran ulke
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local function Sinirla(x, alt, ust) if (x < alt) then return alt; elseif (x > ust) then return ust; end return x; end
local function Bol(a, b) return math.floor(a / b); end
local function Savasta(a, b) return a and b and a ~= b and Teams[Players[a]:GetTeam()]:IsAtWar(Players[b]:GetTeam()); end
local function Ayakta(i) return i ~= nil and Players[i]:IsAlive(); end
local TEK = {};							-- teknoloji numaralari, V.gelecek sirasiyla
for n, t in ipairs(D26_V.gelecek) do TEK[n] = GameInfoTypes[t]; end

-- Bir binadan ulkede kac tane var
function D26.BinaSayisi(i, ad)
	local tip, n = GameInfoTypes["BUILDING_D26_" .. ad], 0;
	for c in Players[i]:Cities() do n = n + c:GetNumRealBuilding(tip); end
	return n;
end
function D26.GelecekSayisi(i)
	local t, n = Teams[Players[i]:GetTeam()], 0;
	for _, x in ipairs(TEK) do if (t:IsHasTech(x)) then n = n + 1; end end
	return n;
end

-- Ileri cip: Washington'un ambargosu ya da savasi keser; kendi dokumhanesi olan kimseye muhtac degildir
function D26.CipErisimi(i)
	local a = D26.no.USA;
	if (D26.BinaSayisi(i, "CIP") > 0) then return 2; end
	if (D26.W and D26.W.ct > 0) then return 0; end				-- Tayvan krizi: dunyanin ileri cipleri orada dokulur
	if (i ~= a and Ayakta(a) and (Savasta(a, i) or D26.AmbargoVar(a, i))) then return 0; end
	return 1;
end
function D26.CipYavas(i)					-- su an arastirdigi teknoloji cip yuzunden yavasliyor mu
	local r = Players[i]:GetCurrentResearch();
	local t = r and r >= 0 and GameInfo.Technologies[r];
	return t ~= nil and t ~= false and D26_V.cipli[t.Type] ~= nil and D26.CipErisimi(i) == 0;
end

function D26.Issizlik(i) local e = D26.E and D26.E.p[i]; return e and e.is or 0; end
function D26.SiberGuc(i) return 4 * math.min(1, D26.BinaSayisi(i, "SIBER")) + 6 * math.min(1, D26.BinaSayisi(i, "KUANTUM")) + ((D26.W and D26.W.p[i] and D26.W.p[i].pl == 1) and 5 or 0); end
-- Fuzyon santralleri: her biri kesilen petrol ve gazin yol actigi kaybi beste bir azaltir
function D26.FuzyonPayi(i) return math.max(20, 100 - 20 * D26.BinaSayisi(i, "FUZYON")); end

function D26.GelecekKur()					-- 2026 sonunda zaten bilinenler "ilk" diye duyurulmaz
	local E, bit = D26.E, 1;
	E.gi, E.agi = 0, -1;
	for _, x in ipairs(TEK) do
		for i = 0, BUYUK - 1 do if (E.p[i] and Ayakta(i) and Teams[Players[i]:GetTeam()]:IsHasTech(x)) then E.gi = E.gi + bit; break; end end
		bit = bit * 2;
	end
	for i = 0, BUYUK - 1 do if (E.p[i]) then E.p[i].ca = D26.CipErisimi(i); end end
end

function D26.GelecekAy()
	local E, bit = D26.E, 1;
	for n, x in ipairs(TEK) do
		if (Bol(E.gi, bit) % 2 == 0) then
			for i = 0, BUYUK - 1 do
				if (E.p[i] and Ayakta(i) and Teams[Players[i]:GetTeam()]:IsHasTech(x)) then E.gi = E.gi + bit; D26.OlayEkle(D26.OLAY.TEKNO_ILK, i, n); break; end
			end
		end
		bit = bit * 2;
	end
	for i = 0, BUYUK - 1 do
		local e, p, u = E.p[i], Players[i], D26.S.p[i];
		if (e and u and Ayakta(i) and p:GetNumCities() > 0) then
			-- Cip ambargosu: cipe ac teknolojilerde aylik bilimin yarisi bosa gider
			local ca = D26.CipErisimi(i);
			if (ca ~= e.ca) then if (ca == 0 or e.ca == 0) then D26.OlayEkle(D26.OLAY.CIP, i, ca); end e.ca = ca; end
			if (D26.CipYavas(i)) then
				local r, t = p:GetCurrentResearch(), Teams[p:GetTeam()]:GetTeamTechs();
				local kayip = math.min(Bol(p:GetScience(), 2), math.floor(t:GetResearchProgress(r)));
				if (kayip > 0) then t:ChangeResearchProgress(r, -kayip, i); end
			end
			-- Otomasyon: fabrikalar robotlastikca issizlik soku; insanlar yeni is buldukca, devlet harcadikca soner
			local os, once = Bol(100 * D26.BinaSayisi(i, "OTOFAB"), p:GetNumCities()), e.is;
			if (os > e.os) then e.is = math.min(100, e.is + os - e.os); end
			e.os = os;
			if (D26.S.tur % 2 == 0 or e.du == 2) then e.is = math.max(0, e.is - (e.du == 2 and 2 or 1)); end
			if (E.agi ~= i and e.ag ~= 1 and D26.BinaSayisi(i, "AGI") > 0) then
				e.ag = 1; e.is = math.min(100, e.is + 40);
				if (E.agi < 0) then
					E.agi = i; u.m = Sinirla(u.m + 10, 0, 100);
					for j = 0, BUYUK - 1 do if (j ~= i and D26.S.p[j]) then D26.S.p[j].kriz = Sinirla(D26.S.p[j].kriz + 5, 0, 100); end end
				end
				D26.OlayEkle(D26.OLAY.AGI, i, E.agi == i and 1 or 0);
			end
			if (once < 25 and e.is >= 25) then D26.OlayEkle(D26.OLAY.ISSIZLIK, i, e.is); end
		end
	end
end

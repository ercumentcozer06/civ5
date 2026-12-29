-- Dunya 2026: PROGRAMLAR (F-35 ortakligi, KAAN seri uretimi, Turan birligi)
-- D26_Kurallar ile ayni ilke: yalniz ay basinda, sabit sirayla, tam sayiyla. Durum D26.E icinde saklanir.
D26 = D26 or {};

local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local function Sinirla(x, alt, ust) if (x < alt) then return alt; elseif (x > ust) then return ust; end return x; end
local function Savasta(a, b) return a and b and a ~= b and Teams[Players[a]:GetTeam()]:IsAtWar(Players[b]:GetTeam()); end
local function Ayakta(i) return i ~= nil and Players[i]:IsAlive(); end

D26.F35_BEDEL = 3;				-- ilerlemenin her puani icin altin
D26.TURAN_BEDEL = 8;				-- surecin aylik gideri
D26.KAAN_TUR = 23;				-- Aralik 2028
D26.TURAN_UYE = { "AZE", "KAZ", "UZB", "TKM" };

---------------------------------------------------------------------
-- F-35: ucak ancak Washington ulkeyi programda tuttugu surece uretilir. Fabrika kosulu hava limani olan sehirdeki ustur.
---------------------------------------------------------------------
function D26.AbdTutumu(i)			-- eksi puan yakinlik
	local a = D26.no.USA;
	local p = D26.IliskiPuani(a, i);
	if (Players[a]:IsDoF(i)) then p = p - 40; end
	if (Players[a]:IsDenouncedPlayer(i)) then p = p + 60; end
	return p;
end
function D26.F35Engel(i)
	local a = D26.no.USA;
	if (not Ayakta(a)) then return "gone"; end
	if (D26.E.p[i].fb == 1) then return "blocked"; end
	if (Savasta(a, i)) then return "war"; end
	if (D26.AmbargoVar(a, i)) then return "embargo"; end
	if (D26.AbdTutumu(i) >= 40) then return "relations"; end
	return nil;
end
function D26.F35Hizi(i) local t = D26.AbdTutumu(i); return t <= -60 and 4 or t < 0 and 2 or 1; end

local function Us(i, tip, acik)
	local G = GameInfoTypes;
	for c in Players[i]:Cities() do
		local n = (acik and c:GetNumRealBuilding(G.BUILDING_AIRPORT) > 0) and 1 or 0;
		if (c:GetNumRealBuilding(tip) ~= n) then c:SetNumRealBuilding(tip, n); end
	end
end
function D26.F35Ay(i)
	local e, p = D26.E.p[i], Players[i];
	if (i == D26.no.USA) then e.fi = 100;
	elseif (e.fp == 1 or e.fi > 0) then
		local once, engel = e.fi, D26.F35Engel(i);
		if (engel == "gone") then					-- uretici yok: eldeki filo kalir, program durur
		elseif (engel) then
			e.fi = math.max(0, e.fi - 5);
			if (once >= 100) then D26.OlayEkle(D26.OLAY.F35_ASKI, i); end
		elseif (e.fp == 1 and e.fi < 100) then
			local hiz = D26.F35Hizi(i);
			if (p:GetGold() >= hiz * D26.F35_BEDEL) then
				p:ChangeGold(-hiz * D26.F35_BEDEL);
				e.fi = math.min(100, e.fi + hiz);
				if (e.fi >= 100) then D26.OlayEkle(D26.OLAY.F35_ALINDI, i); end
			end
		end
	end
	Us(i, GameInfoTypes.BUILDING_D26_F35, e.fi >= 100);
end

function D26.KaanAy()
	local t, tip = D26.no.TUR, GameInfoTypes.BUILDING_D26_KAAN;
	if (D26.S.tur < D26.KAAN_TUR or not Ayakta(t)) then return; end
	for n, k in ipairs(D26_V.kaan) do
		local c = Map.GetPlot(k[1], k[2]):GetPlotCity();
		if (c and c:GetOwner() == t and c:GetNumRealBuilding(tip) == 0) then
			c:SetNumRealBuilding(tip, 1);
			if (n == 1) then D26.OlayEkle(D26.OLAY.KAAN, t); end
		end
	end
end

---------------------------------------------------------------------
-- Turan: yalniz Turkiye baslatir. Uyeler Ankara'ya yakinlastikca ve Moskova'nin agirligi azaldikca yaklasir.
---------------------------------------------------------------------
function D26.TuranUye(n) local i = D26.no[D26.TURAN_UYE[n]]; return Ayakta(i) and i or nil; end
function D26.TuranHizi(n)
	local t, i, r = D26.no.TUR, D26.TuranUye(n), D26.no.RUS;
	if (i == nil) then return 0; end
	if (Savasta(t, i)) then return -5; end
	local hiz;
	if (i < BUYUK) then
		local p = D26.IliskiPuani(i, t) - (Players[i]:IsDoF(t) and 30 or 0);
		hiz = p <= -40 and 6 or p < 0 and 3 or p < 30 and 1 or -2;
	else
		local m = Players[i];
		local f = math.floor(m:GetMinorCivFriendshipWithMajor(t)) - (Ayakta(r) and math.max(0, math.floor(m:GetMinorCivFriendshipWithMajor(r))) or 0);
		hiz = m:IsAllies(t) and 7 or f >= 20 and 5 or f >= 0 and 3 or f >= -30 and 1 or -1;
	end
	if (hiz > 1 and D26.S.p[t].m < 40) then hiz = hiz - 1; end		-- icerde zayif iktidar disarida soz gecirmez
	return hiz;
end
function D26.TuranPuani(a, b)				-- birlik dogarken Moskova ve Tahran soguyor
	local E, no = D26.E, D26.no;
	if (not E or not E.tu or E.tu == 0) then return 0; end
	local o = (a == no.TUR and b) or (b == no.TUR and a);
	if (not o) then return 0; end
	return E.tu * (o == no.AZE and -15 or o == no.RUS and 12 or o == no.IRN and 10 or 0);
end
local function TuranKur(t)
	local u, G, c = D26.S.p[t], GameInfoTypes, Players[t]:GetCapitalCity();
	D26.E.tu = 2;
	u.m, u.tm = Sinirla(u.m + 10, 0, 100), Sinirla(u.tm + 4, 0, 100);
	if (c) then c:SetNumRealBuilding(G.BUILDING_D26_HUZUR, c:GetNumRealBuilding(G.BUILDING_D26_HUZUR) + 3); end
	D26.OlayEkle(D26.OLAY.TURAN_KUR, t);
end
function D26.TuranAy()
	local E, t = D26.E, D26.no.TUR;
	if (not Ayakta(t)) then E.tu = 0; return; end
	local p = Players[t];
	if (E.tu == 0) then
		if (not p:IsHuman() and D26.S.tur >= 6 and p:GetGold() > 400 and D26.S.p[t].m >= 45) then D26.EkoUygula(t, D26.EKO_EYLEM.TURAN); end
	elseif (E.tu == 1) then
		if (p:GetGold() < D26.TURAN_BEDEL) then return; end
		p:ChangeGold(-D26.TURAN_BEDEL);
		local tamam = D26.TuranUye(1) ~= nil;
		local sayi = 0;
		for n = 1, #D26.TURAN_UYE do
			if (D26.TuranUye(n)) then
				sayi = sayi + 1;
				E.tp[n] = Sinirla(E.tp[n] + D26.TuranHizi(n), 0, 100);
				if (E.tp[n] < 100) then tamam = false; end
			end
		end
		if (tamam and sayi >= 2) then TuranKur(t); end
	else
		local az = D26.TuranUye(1);
		for n = 2, #D26.TURAN_UYE do
			local i = D26.TuranUye(n);
			if (i and not Savasta(t, i) and Players[i]:GetMinorCivFriendshipWithMajor(t) < 70) then Players[i]:ChangeMinorCivFriendshipWithMajor(t, 5); end
		end
		if (az and not Players[az]:IsHuman() and not Savasta(t, az)) then	-- Baku, Ankara'nin savasina girer
			for j = 0, BUYUK - 1 do
				if (D26.kod[j] and j ~= t and j ~= az and Ayakta(j) and Savasta(t, j) and not Savasta(az, j)) then D26.SavasAc(az, j); D26.S.savas[100000 + math.min(az, j) * 100 + math.max(az, j)] = true; end
			end
		end
	end
end

---------------------------------------------------------------------
-- Kararlar: ekonomi emriyle ayni kapidan gelir (ayda bir)
---------------------------------------------------------------------
function D26.ProgramUygula(i, x)			-- donus: bu eylem bir program karari miydi
	local E, A, O, no = D26.E, D26.EKO_EYLEM, D26.OLAY, D26.no;
	local e = E.p[i];
	if (x == A.F35) then
		if (i ~= no.USA) then e.fp = 1 - e.fp; D26.OlayEkle(O.F35_BASVURU, i, e.fp); end
	elseif (x >= A.F35_ONAY and x < A.F35_BLOK + BUYUK) then
		local onay = x < A.F35_BLOK;
		local j = x - (onay and A.F35_ONAY or A.F35_BLOK);
		if (i ~= no.USA or j == i or not E.p[j]) then return true; end
		if (onay) then
			if (not Savasta(i, j)) then E.p[j].fb, E.p[j].fp = 0, 1; E.p[j].fi = math.min(100, E.p[j].fi + 15); D26.OlayEkle(O.F35_ONAY, j); end
		else E.p[j].fb = 1; D26.OlayEkle(O.F35_BLOK, j); end
	elseif (x == A.TURAN) then
		if (i ~= no.TUR or E.tu == 2) then return true; end		-- yalniz Turkiye kurabilir
		E.tu = 1 - E.tu;
		D26.OlayEkle(E.tu == 1 and O.TURAN_BASLA or O.TURAN_DUR, i);
	else return false; end
	return true;
end

-- Batidan silah: yardim akislari acik kaldigi surece cephedeki kayiplarin yeri ayda bir birlikle dolar
D26.YARDIM_ORDU = 16;
function D26.YardimAy(i)
	local l, p = D26_V.yardim[D26.kod[i]], Players[i];
	if (l == nil or p:GetNumUnits() >= D26.YARDIM_ORDU or Teams[p:GetTeam()]:GetAtWarCount(true) == 0 or D26.YardimPayi(i) < 50) then return; end
	local n = p:GetNumCities();
	for tur = 0, 1 do									-- siradaki sehirden baslar, baska birlik olmayan ilkine
		local k = 0;
		for c in p:Cities() do
			local q = Map.GetPlot(c:GetX(), c:GetY());
			if ((tur == 1 or k >= D26.S.tur % n) and q:GetNumUnits() == 0) then p:InitUnit(GameInfoTypes[l[D26.S.tur % #l + 1]], c:GetX(), c:GetY()); return; end
			k = k + 1;
		end
	end
end

function D26.ProgramAy()
	for i = 0, BUYUK - 1 do if (D26.E.p[i] and Ayakta(i) and Players[i]:GetNumCities() > 0) then D26.F35Ay(i); D26.YardimAy(i); end end
	D26.KaanAy();
	D26.TuranAy();
end

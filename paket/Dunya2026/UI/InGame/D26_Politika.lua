-- Dunya 2026: IC SIYASET VE ISTIHBARAT PENCERESI
-- Pencere oyun durumunu ASLA dogrudan degistirmez; karari yalniz ag mesajiyla gonderir.
-- Yazilar Ingilizce: oyunun dili Ingilizce ve oyun fontunda g-breve, s-cedilla, noktasiz i, noktali I yok.
include("IconSupport");
include("InstanceManager");
include("FLuaVector");
include("D26_Kurulum");
include("D26_Kurallar");

local AY = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" };
local GOSTERGE = { "Legitimacy", "State capacity", "Army loyalty", "Opposition", "Economic crisis" };
local ALAN = { "m", "k", "o", "d", "kriz" };
local ASAMA = { "No network", "Contacts", "Cells", "Officers", "Ready" };
local DIS = {
	{ "Back the government", "Money, media and quiet advice for the people in power. Helps them win the next election and steadies their legitimacy. If it is exposed, it turns against them." },
	{ "Back the opposition", "Money, media and quiet advice for the opposition. Helps them win the next election. If it is exposed, voters rally around the government." },
	{ "Build a network", "Recruit inside the ministries and the barracks. A stronger network raises the odds of a coup and sharpens your estimates, but every month it can be uncovered." },
	{ "Launch the coup", "Order your network to move. The odds come from the country itself: legitimacy, army loyalty, the economy, the opposition, the strength of the state and of your network." },
};
local IC = {
	{ "Address the nation", "Campaign, spend and be seen. Raises legitimacy and weakens the opposition." },
	{ "Strengthen institutions", "Courts, tax offices and civil service. Raises state capacity for good. Strong states are hard to overthrow." },
	{ "Counter-intelligence sweep", "Hunt foreign networks in your country. What you find leaves traces that may name the culprit." },
	{ "Reform the army", "Promote loyal officers and move the rest. Raises army loyalty, costs a little legitimacy." },
};

local g_satirlar = InstanceManager:new("Satir", "Kok", Controls.SatirYigini);
local g_secili = nil;			-- ayrintisi gosterilen ulke
local g_onay = nil;			-- onay bekleyen darbe hedefi
local g_akislar = InstanceManager:new("Akis", "Kok", Controls.AkisYigini);
local g_sayfa = 1;			-- 1 siyaset, 2 ekonomi, 3 ticaret, 4 programlar, 5 gelecek, 6 nukleer, 7 bloklar, 8 guc
local g_gonderilen = { -1, -1, -1 };	-- bu tur karar gonderildi mi: siyaset, ekonomi, dunya (yalniz ekran bilgisi)
local g_alt, g_satir = {}, {};	-- genel sayfalarda secili alt sekme ve satir
local g_onayKarar = nil;	-- onay bekleyen dunya karari
local g_kod = {};			-- bu tur gonderilen kodlar

---------------------------------------------------------------------
-- Yazi yardimcilari
---------------------------------------------------------------------
local function UlkeAdi(id)
	local p = Players[id];
	return p and Locale.ConvertTextKey(p:GetCivilizationShortDescriptionKey()) or "?";
end
local function Taraf(id, n)
	local b = D26_SIYASET[D26.kod[id]];
	return b and b.taraf[n] or (n == 1 and "Government" or "Opposition");
end
local function Tarih(tur) return AY[tur % 12 + 1] .. " " .. (2027 + math.floor(tur / 12)); end
-- Ust cubuk yalniz yili yaziyor; bir tur bir ay oldugu icin ay adi da gerekir. Oyunun kendi yazisindan sonra calisir.
local function UstTarih()
	local c = ContextPtr:LookUpControl("/InGame/TopPanel/CurrentDate");
	if (c) then c:SetText(string.sub(AY[Game.GetGameTurn() % 12 + 1], 1, 3) .. " " .. (2027 + math.floor(Game.GetGameTurn() / 12))); end
end
for _, ad in ipairs({ "SerialEventGameDataDirty", "SerialEventTurnTimerDirty", "SerialEventCityInfoDirty", "ActivePlayerTurnStart", "LoadScreenClose" }) do if (Events[ad]) then Events[ad].Add(UstTarih); end end
local function Uyari(s) return "[COLOR_WARNING_TEXT]" .. s .. "[ENDCOLOR]"; end
local function Asama(ag) return ag <= 0 and 1 or ag < 25 and 2 or ag < 50 and 3 or ag < 75 and 4 or 5; end

local function Tekno(n) return Locale.ConvertTextKey(GameInfo.Technologies[D26_V.gelecek[n]].Description); end

-- Yazida gecen para birimi
local PARA = { TUR = "lira", RUS = "rouble", GBR = "pound", POL = "zloty", UKR = "hryvnia", AZE = "manat", ISR = "shekel", EGY = "Egyptian pound", SYR = "Syrian pound", IRQ = "Iraqi dinar", IRN = "rial", SAU = "riyal", ARE = "dirham", QAT = "Qatari riyal", LBY = "Libyan dinar" };
local function Para(i) return "the " .. (PARA[D26.kod[i]] or "currency"); end

local function OlayHam(o)
	local E, ben, t, a, b, c = D26.OLAY, Game.GetActivePlayer(), o[2], o[3], o[4], o[5];
	local s;
	if (t >= E.NUKE) then return D26.DunyaOlayYazisi(o, ben); end
	if (t == E.SECIM) then s = "Election in " .. UlkeAdi(a) .. ": power passes to " .. Taraf(a, b) .. ".";
	elseif (t == E.SECIM_AYNI) then s = "Election in " .. UlkeAdi(a) .. ": " .. Taraf(a, b) .. " stay in power.";
	elseif (t == E.DARBE_OLDU) then s = Uyari("Coup in " .. UlkeAdi(a) .. ". " .. Taraf(a, b) .. " take power.");
	elseif (t == E.DARBE_OLMADI) then s = Uyari("A coup attempt in " .. UlkeAdi(a) .. " has failed. The purge begins.");
	elseif (t == E.IC_DARBE) then s = Uyari("The army of " .. UlkeAdi(a) .. " seizes power on its own. " .. Taraf(a, b) .. " take over.");
	elseif (t == E.MADDE5) then s = Uyari("Article 5: " .. UlkeAdi(b) .. " attacked " .. UlkeAdi(a) .. ". NATO is at war.");
	elseif (t == E.ARABULUCU) then s = "Washington brokers a ceasefire between " .. UlkeAdi(a) .. " and " .. UlkeAdi(b) .. ".";
	elseif (t == E.ISYAN) then
		local sehir = Players[a]:GetCityByID(b);
		s = "Armed insurgents gather" .. (sehir and (" near " .. sehir:GetName()) or "") .. ", " .. UlkeAdi(a) .. ".";
	elseif (t == E.IZ) then
		-- Zayif izi yalniz o ulke bilir, guclu iz basina duser.
		if (a ~= ben and c < 60) then return nil; end
		s = "Foreign hand in " .. UlkeAdi(a) .. ": traces point to " .. UlkeAdi(b) .. ", confidence " .. c .. "%.";
	elseif (t == E.AMBARGO) then s = (c == 1) and (UlkeAdi(a) .. " puts an embargo on " .. UlkeAdi(b) .. ".") or (UlkeAdi(a) .. " lifts its embargo on " .. UlkeAdi(b) .. ".");
	elseif (t == E.IFLAS) then s = Uyari(UlkeAdi(a) .. " defaults on its debt.");
	elseif (t == E.IMF) then s = UlkeAdi(a) .. " signs a two year program with the IMF.";
	elseif (t == E.KUR) then s = Uyari(b == 1 and ("Currency crisis: George Soros breaks " .. Para(a) .. ", as he broke the pound in 1992.") or ("Currency crisis: speculators break the peg of " .. UlkeAdi(a) .. "."));
	elseif (t == E.FON) then s = Uyari("George Soros bets against " .. Para(a) .. ". Other funds follow him out of " .. UlkeAdi(a) .. ".");
	elseif (t == E.FON_SART) then s = "George Soros names his terms for rescuing " .. Para(a) .. ". " .. UlkeAdi(a) .. " has " .. D26.FON_AY[2] .. " months to answer.";
	elseif (t == E.FON_KABUL) then s = UlkeAdi(a) .. " accepts the terms of George Soros: a floating currency, austerity, open markets and open institutions.";
	elseif (t == E.FON_RED) then s = UlkeAdi(a) .. " turns George Soros away. The pressure on " .. Para(a) .. " goes on.";
	elseif (t == E.FON_YENILDI) then s = "[COLOR_POSITIVE_TEXT]" .. UlkeAdi(a) .. " defends " .. Para(a) .. ". George Soros closes his position at a loss.[ENDCOLOR]";
	elseif (t == E.FON_GITTI) then s = "The funds move on. The pressure on " .. Para(a) .. " fades.";
	elseif (t == E.FON_BITTI) then s = UlkeAdi(a) .. " completes its agreement with George Soros. Its institutions come out stronger.";
	elseif (t == E.FON_BOZDU) then s = Uyari(UlkeAdi(a) .. " breaks its agreement with George Soros. Investors run for the door.");
	elseif (t == E.HURMUZ) then s = Uyari("Strait of Hormuz: traffic " .. a .. "% -> " .. b .. "% of normal.");
	elseif (t == E.KITLIK) then local sehir = Players[a]:GetCityByID(b); s = Uyari("Famine" .. (sehir and (" in " .. sehir:GetName()) or "") .. ", " .. UlkeAdi(a) .. ".");
	elseif (t == E.F35_ALINDI) then s = UlkeAdi(a) .. " receives its first F-35 fighters.";
	elseif (t == E.F35_ASKI) then s = Uyari("Washington suspends " .. UlkeAdi(a) .. " from the F-35 program.");
	elseif (t == E.F35_BASVURU) then s = UlkeAdi(a) .. (b == 1 and " asks to join the F-35 program." or " leaves the F-35 program.");
	elseif (t == E.F35_ONAY) then s = "Washington clears F-35 sales to " .. UlkeAdi(a) .. ".";
	elseif (t == E.F35_BLOK) then s = "Washington blocks F-35 sales to " .. UlkeAdi(a) .. ".";
	elseif (t == E.KAAN) then s = "Serial production of the KAAN fighter begins in " .. UlkeAdi(a) .. ".";
	elseif (t == E.TURAN_BASLA) then s = UlkeAdi(a) .. " invites the Turkic states to a union: the Turan process begins.";
	elseif (t == E.TURAN_DUR) then s = UlkeAdi(a) .. " suspends the Turan process.";
	elseif (t == E.TURAN_KUR) then s = "[COLOR_POSITIVE_TEXT]Turan is founded. " .. UlkeAdi(a) .. " leads a union from the Bosphorus to Central Asia.[ENDCOLOR]";
	elseif (t == E.TEKNO_ILK) then s = "[COLOR_POSITIVE_TEXT]" .. UlkeAdi(a) .. " is the first to master " .. Tekno(b) .. ".[ENDCOLOR]";
	elseif (t == E.AGI) then s = Uyari(b == 1 and (UlkeAdi(a) .. " switches on the first general artificial intelligence. The world will not be the same.") or (UlkeAdi(a) .. " has its own general artificial intelligence."));
	elseif (t == E.CIP) then s = (b == 0) and Uyari(UlkeAdi(a) .. " is cut off from advanced chips.") or (UlkeAdi(a) .. (b == 2 and " makes its own advanced chips." or " can buy advanced chips again."));
	elseif (t == E.ISSIZLIK) then s = Uyari("Machines take over the factories of " .. UlkeAdi(a) .. ". Unemployment becomes a political problem.");
	elseif (a ~= ben) then return nil;			-- gerisi yalniz karari verenin bilgisi
	elseif (t == E.EKO) then s = "Economic order carried out: " .. D26.EkoAdi(b) .. ".";
	elseif (t == E.PIYASA) then s = Uyari("Bond markets are closed to you. The treasury is on its own.");
	elseif (t == E.TAHVIL) then s = "The treasury ran low and sold bonds worth " .. b .. " [ICON_GOLD].";
	elseif (t == E.DESTEK) then s = "You backed " .. Taraf(b, c) .. " in " .. UlkeAdi(b) .. ".";
	elseif (t == E.AG) then s = "Your network in " .. UlkeAdi(b) .. " has grown to " .. c .. " (" .. ASAMA[Asama(c)] .. ").";
	elseif (t == E.IC) then s = IC[b][1] .. ": done.";
	elseif (t == E.AG_COKTU) then s = (b == 0) and "The sweep found no foreign network." or ("The sweep broke " .. b .. " foreign network" .. (b > 1 and "s." or "."));
	elseif (t == E.PARA_YOK) then s = "Not enough gold for your decision.";
	elseif (t == E.DARBE_BEKLE) then s = "Your services need " .. b .. " more months before another coup.";
	end
	return s;
end

local function OlayYazisi(o) local s = OlayHam(o); return s and D26.Artikel(s) or nil; end
-- Ayni ay bircok ulkenin basina gelen ayni olay tek satir olur (nukleer vurustan sonra yirmi ulke birden cipsiz kaliyordu)
local function TopluAnahtar(o)
	if (o[2] == D26.OLAY.CIP and o[4] ~= 2 or o[2] == D26.OLAY.F35_ASKI) then return o[1] .. "." .. o[2] .. "." .. o[4]; end
end
local function TopluYazi(l)
	if (#l == 1) then return OlayYazisi(l[1]); end
	local a, en = {}, math.min(#l, 4);
	for n = 1, en do a[n] = UlkeAdi(l[n][3]); end
	local s = (#l > en) and table.concat(a, ", ") .. " and " .. (#l - en) .. " more" or table.concat(a, ", ", 1, en - 1) .. " and " .. a[en];
	if (l[1][2] == D26.OLAY.F35_ASKI) then s = Uyari("Washington suspends " .. s .. " from the F-35 program.");
	elseif (l[1][4] == 0) then s = Uyari("Cut off from advanced chips: " .. s .. "."); else s = "Advanced chips are for sale again to " .. s .. "."; end
	return D26.Artikel(s);
end

---------------------------------------------------------------------
-- Karari gonder: iki kanal birden, hangisinin ulastigi sayilir
---------------------------------------------------------------------
-- Baskentin asil adi tur basinda kaydedilir; o kayit yokken (ilk tur, baskent yeni degismis) karar gonderilmez,
-- yoksa ad eski haline donemez. Ayda bir siyaset, bir ekonomi, bir dunya siyaseti karari vardir; ucu ayni adda birlikte tasinir.
local function Hazir(ben, tur)
	local u, baskent = D26.S.p[ben], Players[ben]:GetCapitalCity();
	return u ~= nil and baskent ~= nil and u.sehir == baskent:GetID() and g_gonderilen[tur] ~= Game.GetGameTurn();
end

local function Yolla(ben, tur, kod, sehir)
	local baskent, simdi = Players[ben]:GetCapitalCity(), Game.GetGameTurn();
	for n = 1, 3 do if (n ~= tur and g_gonderilen[n] ~= simdi) then g_kod[n] = nil; end end
	g_kod[tur] = kod; g_gonderilen[tur] = simdi;
	local _, ad = D26.AddanHepsi(baskent:GetName());
	for n = 1, 3 do if (g_kod[n]) then ad = D26.AdaGom(ad, g_kod[n]); end end
	Network.SendRenameCity(baskent:GetID(), ad);
	if (TaskTypes.TASK_RALLY_PLOT and sehir) then
		local x, y = D26.KodunHucresi(kod);
		Network.SendDoTask(sehir:GetID(), TaskTypes.TASK_RALLY_PLOT, x, y, false, false, false, false);
	end
end

local function Gonder(eylem, hedef)
	local ben = Game.GetActivePlayer();
	if (Hazir(ben, 1)) then Yolla(ben, 1, D26.Paketle(eylem, hedef, (D26.S.p[ben].sira + 1) % 4), Players[ben]:GetCapitalCity()); end
end
local function EkoGonder(eylem)
	local ben = Game.GetActivePlayer();
	if (Hazir(ben, 2) and D26.E.p[ben]) then Yolla(ben, 2, D26.EkoPaketle(eylem, (D26.E.p[ben].sira + 1) % 4), D26.IkinciSehir(ben)); end
end

local function DunyaGonder(aile, n)
	local ben = Game.GetActivePlayer();
	if (Hazir(ben, 3) and D26.W.p[ben]) then Yolla(ben, 3, D26.UcPaketle(D26.DKod(aile, n), (D26.W.p[ben].sira + 1) % 2), D26.UcuncuSehir(ben)); end
end

-- Islenmis toplanma noktasini temizle ki yeni birlikler oraya yurumesin.
local function KanaliTemizle()
	local ben = Game.GetActivePlayer();
	local u, baskent = D26.S.p[ben], Players[ben]:GetCapitalCity();
	if (u and baskent and u.son > 0 and D26.ToplanmadanOku(baskent) == u.son) then
		Network.SendDoTask(baskent:GetID(), TaskTypes.TASK_RALLY_PLOT, -1, -1, false, false, false, false);
	end
	local e, ikinci = D26.E.p[ben], baskent and D26.IkinciSehir(ben);
	if (e and ikinci and e.son > 0 and D26.ToplanmadanOku(ikinci) == e.son) then
		Network.SendDoTask(ikinci:GetID(), TaskTypes.TASK_RALLY_PLOT, -1, -1, false, false, false, false);
	end
	local w, ucuncu = D26.W.p[ben], ikinci and D26.UcuncuSehir(ben);
	if (w and ucuncu and w.son > 0 and D26.ToplanmadanOku(ucuncu) == w.son) then
		Network.SendDoTask(ucuncu:GetID(), TaskTypes.TASK_RALLY_PLOT, -1, -1, false, false, false, false);
	end
end

---------------------------------------------------------------------
-- Ekrani ciz. Yabanci ulkenin sayilari tahmindir: ag guclendikce gercege yaklasir.
---------------------------------------------------------------------
local function Pay(ag) return ag >= 75 and 1 or ag >= 50 and 3 or ag >= 25 and 5 or 8; end
local function Tahmin(ben, i, n, deger, ag)
	if (i == ben) then return deger; end
	local w = Pay(ag);
	return math.max(0, math.min(100, deger + (i * 7 + ben * 13 + n * 5) % (2 * w + 1) - w));
end
local function DarbeAraligi(ben, i, ag)
	local s = D26.DarbeSansi(i, ag);
	local w = 1 + math.floor(Pay(ag) * (10 + s) / 30);
	local kay = (i * 5 + ben * 11 + D26.S.tur) % (2 * w + 1) - w;
	return math.max(0, s + kay - w), math.min(95, s + kay + w);
end

local Ciz;
local function Sec(i) g_secili = i; Ciz(); end

local function Liste(ben)
	g_satirlar:ResetInstances();
	for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
		local u, p = D26.S.p[i], Players[i];
		if (u and p:IsAlive()) then
			local s = g_satirlar:GetInstance();
			local c = GameInfo.Civilizations[p:GetCivilizationType()];
			IconHookup(c.PortraitIndex, 32, c.IconAtlas, s.Bayrak);
			s.Ulke:SetText(UlkeAdi(i));
			s.Alt:SetText(Taraf(i, u.iktidar));
			local ag = u.ag[ben] or 0;
			local e = D26.E.p[i];
			if (g_sayfa >= 6) then s.Ag:SetText(D26.ListeNotu(g_sayfa, g_alt[g_sayfa] or 1, ben, i));
			elseif (g_sayfa == 4) then s.Ag:SetText(e and (e.fi > 0 or e.fp == 1) and "F-35 " .. e.fi .. "%" or "");
			else s.Ag:SetText(i ~= ben and ag > 0 and ASAMA[Asama(ag)] or ""); end
			s.Secili:SetHide(i ~= g_secili);
			s.Kok:RegisterCallback(Mouse.eLClick, function() Sec(i); end);
		end
	end
	Controls.SatirYigini:CalculateSize();
	Controls.SatirYigini:ReprocessAnchoring();
	Controls.Kaydirma:CalculateInternalSize();
end

local function Ayrinti(ben, i)
	local S = D26.S;
	local u, p = S.p[i], Players[i];
	local bilgi, c = D26_SIYASET[D26.kod[i]], GameInfo.Civilizations[p:GetCivilizationType()];
	local ag = u.ag[ben] or 0;
	IconHookup(c.PortraitIndex, 80, c.IconAtlas, Controls.BuyukBayrak);
	Controls.UlkeAd:SetText(UlkeAdi(i));
	Controls.Iktidar:SetText("In power: " .. Taraf(i, u.iktidar) .. ".  Out of power: " .. Taraf(i, 3 - u.iktidar) .. ".");
	local s;
	if (u.secim <= 0) then s = (bilgi and bilgi.serbest) and "No election while the war lasts." or "Power does not change hands at the ballot box.";
	else
		s = "Next election: " .. Tarih(S.tur + u.secim) .. ".";
		if (bilgi and not bilgi.serbest) then s = s .. " The result is not in doubt.";
		elseif (i == ben or ag >= 25) then s = s .. " Polls give the government " .. Tahmin(ben, i, 6, D26.SecimSansi(i), ag) .. "%."; end
	end
	if (u.hami == ben) then s = s .. " This government owes you its rise."; elseif (u.hami >= 0 and i ~= ben) then s = s .. " Said to be close to " .. UlkeAdi(u.hami) .. "."; end
	Controls.SecimYazi:SetText(s);
	for n, a in ipairs(ALAN) do
		local v = Tahmin(ben, i, n, u[a], ag);
		local kotu = (n <= 3) and v < 35 or n > 3 and v >= 60;
		Controls["Ad" .. n]:SetText(GOSTERGE[n]);
		Controls["Cubuk" .. n]:SetSizeX(math.max(1, math.floor(280 * v / 100)));
		Controls["Deger" .. n]:SetText((i == ben and "" or "~") .. (kotu and Uyari(v) or tostring(v)));
	end

	local altin, hazir = p and Players[ben]:GetGold(), Hazir(ben, 1);
	local tablo = (i == ben) and IC or DIS;
	if (i == ben) then
		Controls.AgBaslik:SetText("Foreign networks in your country");
		Controls.AgAsama:SetText("");
		Controls.AgYazi:SetText(u.dusman >= 0 and ("Your people blame " .. UlkeAdi(u.dusman) .. " for the last plot. Networks stay hidden until a sweep or a mistake exposes them.")
			or "Networks stay hidden until a sweep or a mistake exposes them. Low legitimacy, a disloyal army and a deep crisis together invite a coup.");
	else
		Controls.AgBaslik:SetText("Your network");
		Controls.AgAsama:SetText(ASAMA[Asama(ag)] .. (ag > 0 and " (" .. ag .. ")" or ""));
		local a, b = DarbeAraligi(ben, i, ag);
		local y;
		if (ag >= D26.EN_AZ_AG) then y = "If you moved now, a coup would succeed with a chance of about " .. a .. " to " .. b .. "%. ";
		else y = "A coup needs at least Cells (" .. D26.EN_AZ_AG .. "). With such a network the odds would be about " .. select(1, DarbeAraligi(ben, i, D26.EN_AZ_AG)) .. " to " .. select(2, DarbeAraligi(ben, i, D26.EN_AZ_AG)) .. "%. "; end
		if (ag > 0) then y = y .. "Risk of exposure: " .. D26.YakalanmaSansi(i, ag) .. "% a month."; end
		if (S.p[ben].bekle > 0) then y = y .. " Your services need " .. S.p[ben].bekle .. " months to recover."; end
		Controls.AgYazi:SetText(y);
	end
	for n = 1, 4 do
		local bedel = D26.Bedel(ben, n, i);
		local acik = hazir and altin >= bedel;
		if (i ~= ben and n == 4 and (ag < D26.EN_AZ_AG or S.p[ben].bekle > 0)) then acik = false; end
		Controls["DugmeYazi" .. n]:SetText(tablo[n][1] .. "  " .. bedel .. " [ICON_GOLD]");
		Controls["Dugme" .. n]:SetToolTipString(tablo[n][2]);
		Controls["Dugme" .. n]:SetDisabled(not acik);
		Controls["Dugme" .. n]:SetAlpha(acik and 1.0 or 0.5);
		Controls["Dugme" .. n]:RegisterCallback(Mouse.eLClick, function()
			if (i ~= ben and n == 4) then
				local a, b = DarbeAraligi(ben, i, ag);
				g_onay, g_onayKarar = i, nil;
				Controls.OnayYazi:SetText("Overthrow the government of " .. UlkeAdi(i) .. " for " .. bedel .. " [ICON_GOLD]?[NEWLINE]Estimated chance: " .. a .. " to " .. b .. "%.[NEWLINE]If it fails, your network is lost and the traces may lead to you.");
				Controls.Onay:SetHide(false);
			else
				Gonder(n, i);
				Ciz();
			end
		end);
	end
	Controls.Bekleyen:SetText(g_gonderilen[1] == Game.GetGameTurn() and "Order given. It takes effect when the month ends. One order a month."
		or (u and S.p[ben].sehir < 0) and "Orders open after the first month." or "One order a month.");
end

---------------------------------------------------------------------
-- Ekonomi ve ticaret sayfalari (veriler acik kaynaktir: her ulkeninki gorunur)
---------------------------------------------------------------------
local SAYFA = { "SayfaSiyaset", "SayfaEkonomi", "SayfaTicaret", "SayfaProgram", "SayfaGelecek" };		-- 6..9: SayfaGenel
local EGOSTERGE = { "Growth", "Inflation", "Policy rate", "10-year bond yield", "Public debt", "Monthly budget", "Exchange rate", "Reserves" };
local REJIM = { [0] = "Floating currency", "Managed currency", "Currency pegged to the dollar", "Euro area" };
local DURUS = { [0] = "Austerity budget", "Balanced budget", "Stimulus budget" };
local MAL = { OIL = "[ICON_RES_OIL] Oil", GAS = "[ICON_PRODUCTION] Gas", GRAIN = "[ICON_RES_WHEAT] Grain", GOODS = "[ICON_GOLD] Goods", AID = "[ICON_PEACE] Aid" };
local BOGAZAD = { BOS = "Bosphorus", SUE = "Suez", HUR = "Hormuz", BAB = "Bab el-Mandeb", CEB = "Gibraltar", DAN = "Danish Straits" };
local NEDEN = { war = "war", embargo = "embargo", transit = "transit blocked", gone = "gone", damage = "plant damaged", raid = "under attack" };
local EKO = {				-- karar: ad, aciklama
	[1] = { "", "A big rate cut. Cheap money lifts growth now and prices later. You take the decision out of the central bank's hands." },
	[2] = { "", "A small rate cut. You take the decision out of the central bank's hands." },
	[3] = { "", "A small rate rise. You take the decision out of the central bank's hands." },
	[4] = { "", "A big rate rise. Defends the currency and breaks inflation, at the cost of growth. You take the decision out of the central bank's hands." },
	[5] = { "Independent", "Hand interest rates back to the central bank. It aims at stable prices." },
	[6] = { "Float", "The market sets the exchange rate. Reserves stay untouched." },
	[7] = { "Managed", "The central bank slows a falling currency by selling reserves." },
	[8] = { "Dollar peg", "Fixed rate to the dollar. Calm, until reserves run low: then speculators attack." },
	[9] = { "Capital controls", "Switch capital controls on or off. They halve the pressure on the currency but scare investors." },
	[10] = { "Austerity", "Cut the deficit by 2.5% of GDP. Debt falls faster, growth and popularity suffer." },
	[11] = { "Balanced", "Keep taxes and spending where they are." },
	[12] = { "Stimulus", "Spend 2.5% of GDP more. Growth and popularity rise, and so does the debt." },
	[13] = { "", "Who covers an empty treasury: bond buyers, or the central bank with fresh money. Printing feeds inflation." },
	[14] = { "Default", "Stop paying. Half the debt is gone, but markets stay shut for 30 months and a deep crisis follows." },
	[15] = { "", "Sell bonds now. The gold arrives when the month ends, interest is due every month." },
	[16] = { "", "Buy back debt with gold from the treasury." },
	[39] = { "IMF program", "A loan of three months of GDP, for two years of austerity and an independent central bank. Your people will not like it." },
};
function D26.EkoAdi(b)
	if (b <= 4) then return "interest rate"; elseif (b == 13) then return "financing"; elseif (b == 15) then return "new bonds"; elseif (b == 16) then return "debt repaid"; end
	return EKO[b] and string.lower(EKO[b][1]) or "trade";
end
local function Yuzde(bp, isaret) return string.format((isaret and "%+.1f" or "%.1f") .. "%%", bp / 100); end
local function Renk(s, iyi, kotu) return kotu and Uyari(s) or iyi and ("[COLOR_POSITIVE_TEXT]" .. s .. "[ENDCOLOR]") or s; end

local function Yorum(i)
	local e, l = D26.E.p[i], {};
	local function Ekle(s) if (#l < 3) then l[#l + 1] = s; end end
	if (e.sd == 1) then Ekle("George Soros is betting against " .. Para(i) .. "."); elseif (e.sd == 2) then Ekle("The terms of George Soros are on the table for " .. e.sm .. (e.sm == 1 and " more month." or " more months.")); elseif (e.sd == 3) then Ekle("Agreement with George Soros: " .. e.sm .. " months left."); elseif (e.sd == 4) then Ekle("Terms refused: the pressure on " .. Para(i) .. " lasts " .. e.sm .. (e.sm == 1 and " more month." or " more months.")); end
	if (e.tem > 0) then Ekle("In default: bond markets stay shut for " .. e.tem .. " more months."); elseif (D26.PiyasaKapali(i)) then Ekle("Bond markets are closed. Investors no longer believe the debt will be paid."); end
	if (e.imf > 0) then Ekle("IMF program: " .. e.imf .. " months of austerity left."); end
	if (e.sok > 0) then Ekle("Supply shock: " .. e.sok .. "% of energy imports are missing and not yet replaced."); end
	if (e.ta >= 25) then Ekle("Grain imports are down " .. e.ta .. "%. Bread is getting expensive."); end
	if (e.kr == 2 and D26.RezervAyi(i) < 30) then Ekle("The peg is losing reserves. Below three months of imports it invites an attack."); end
	if (e.pf < e.cap) then Ekle("The policy rate is below expected inflation: savers flee into dollars and prices follow."); end
	local y = D26.BorcYonu(i);
	if (y > 10) then Ekle("Debt grows faster than the economy."); elseif (y < -10) then Ekle("Growth and inflation are melting the debt."); end
	Ekle("Interest takes " .. D26.FaizGideri(i) .. " [ICON_GOLD] a month.");
	if (D26.YaptirimYuku(i) >= 3) then Ekle("Sanctions raise the price of money and slow growth."); end
	return table.concat(l, " ");
end

-- Guzergah sutunu 140 piksel (~24 harf): sigan kadar yer adi, kalani "+n"; tamami ipucunda.
local function KisaYol(yol)
	local s, n = "", 0;
	for _, k in ipairs(yol) do
		local ek = (n == 0 and "" or ", ") .. (string.len(k) > 20 and string.match(k, "^[^, ]+") or k);
		if (n > 0 and string.len(s .. ek) > 21) then break; end
		s, n = s .. ek, n + 1;
	end
	return (n < #yol) and (s .. " +" .. (#yol - n)) or s;
end
---------------------------------------------------------------------
-- Fonun penceresi: saldirida fonun gordugu zaaflar, teklifte sartlar, programda baglayan maddeler
---------------------------------------------------------------------
local ZAAF = {
	rez = function(i) return "Thin reserves", string.format("%.1f months of imports", D26.RezervAyi(i) / 10); end,
	kur = function() return "A promise it cannot keep", "pegged to the dollar"; end,
	faiz = function(i) local e = D26.E.p[i]; return "Money too cheap", "real rate " .. Yuzde(e.pf - e.cap, true); end,
	enf = function(i) return "Inflation", Yuzde(D26.E.p[i].en); end,
	borc = function(i) return "Heavy debt", D26.BorcOrani(i) .. "% of GDP"; end,
	huk = function(i) return "A government few trust", "legitimacy " .. D26.S.p[i].m; end,
};
local g_fon = nil;				-- penceresi acik olan ulke
local function FonSatir(l)
	for n = 1, 6 do Controls["FAd" .. n]:SetText(l[n] and l[n][1] or ""); Controls["FDeger" .. n]:SetText(l[n] and l[n][2] or ""); Controls["FCizgi" .. n]:SetHide(l[n] == nil); end
end
local function FonCiz(i)
	local e, ben = D26.E.p[i], Game.GetActivePlayer();
	local hazir, l = i == ben and Hazir(ben, 2), {};
	local ay = e.sm .. (e.sm == 1 and " month" or " months");
	if (e.sd == 1) then
		local k, neden = D26.Kirilganlik(i);
		Controls.FonYazi:SetText("He broke the pound in 1992 and now his fund sells " .. Para(i) .. ". Others follow. He answers to no state, only to a price he thinks is wrong. If he is right about " .. UlkeAdi(i) .. ", the market will do the rest within " .. ay .. ".");
		Controls.FonAra:SetText("What he sees");
		for _, x in ipairs(neden) do if (x[1] > 0 and #l < 5) then local a, b = ZAAF[x[2]](i); l[#l + 1] = { a, b }; end end
		l[#l + 1] = { "Fragility", Uyari(k .. " of 100") .. ", he leaves below " .. D26.FON_BIRAK };
		Controls.FonNot:SetText("Raise interest rates, rebuild reserves or let the currency float and he loses his bet. Capital controls stop him as well, as Malaysia showed in 1998, but they scare investors.");
	elseif (e.sd == 3) then
		Controls.FonYazi:SetText("The money is in the treasury and the advisers are in the ministries. " .. UlkeAdi(i) .. " keeps to the agreement for " .. ay .. " more.");
		Controls.FonAra:SetText("What binds the government");
		l = { { "Currency", "floating" }, { "Budget", "austerity" }, { "Capital", "moves freely" }, { "Interest rates", "set by the central bank" }, { "Institutions", "open to outside eyes" }, { "Time left", ay } };
		Controls.FonNot:SetText("Every six months the state grows a little stronger, and foreign influence grows with it. Breaking the agreement wins back some legitimacy, but six months of pressure follow.");
	elseif (e.sd == 4) then
		Controls.FonYazi:SetText(UlkeAdi(i) .. " goes its own way. The fund keeps selling " .. Para(i) .. " and lenders ask for more. It ends in " .. ay .. ".");
		Controls.FonAra:SetText("The price of refusal");
		l = { { "Currency", "falls faster" }, { "Risk premium", Uyari("+" .. Yuzde(D26.FonRisk(i))) }, { "Pressure left", ay } };
		Controls.FonNot:SetText("");
	else
		Controls.FonYazi:SetText("The stateless statesman offers " .. UlkeAdi(i) .. " a way out: rescue money now, in return for an open society and an open economy. He negotiates like a government, but no voter can remove him.");
		Controls.FonAra:SetText("His terms, for " .. D26.FON_AY[3] .. " months");
		l = { { "Currency", "floats freely" }, { "Budget", "austerity" }, { "Capital controls", "abolished" }, { "Central bank", "independent, no printing" }, { "Institutions", "open to outside eyes" }, { "You receive", "[COLOR_POSITIVE_TEXT]" .. D26.FonTutari(i) .. "[ENDCOLOR] [ICON_GOLD], reserves +" .. D26.Uretim(i) .. " [ICON_GOLD]" } };
		Controls.FonNot:SetText("Accept: legitimacy -6 and falling, foreign influence +8. The money is a loan. Refuse: legitimacy +3 and six more months of pressure. No answer within " .. ay .. " is a refusal.");
	end
	FonSatir(l);
	Controls.FonKabul:SetHide(not (i == ben and e.sd == 2)); Controls.FonRed:SetHide(not (i == ben and e.sd == 2)); Controls.FonBoz:SetHide(not (i == ben and e.sd == 3));
	for _, ad in ipairs({ "FonKabul", "FonRed", "FonBoz" }) do Controls[ad]:SetDisabled(not hazir); Controls[ad]:SetAlpha(hazir and 1.0 or 0.5); end
	Controls.FonDugmeler:CalculateSize(); Controls.FonDugmeler:ReprocessAnchoring();
end
local function FonAc(i) g_fon = i; FonCiz(i); Controls.Fon:SetHide(false); end
local function FonKapat() g_fon = nil; Controls.Fon:SetHide(true); end

local function EkonomiCiz(ben, i)
	local e, p, A = D26.E.p[i], Players[i], D26.EKO_EYLEM;
	local v, c = D26_V.eko[D26.kod[i]], GameInfo.Civilizations[p:GetCivilizationType()];
	IconHookup(c.PortraitIndex, 80, c.IconAtlas, Controls.BayrakEko);
	Controls.AdEko:SetText(UlkeAdi(i));
	Controls.AltEko:SetText(REJIM[e.kr] .. ". " .. (e.kr == 3 and "Rates are set in Frankfurt." or e.oto == 1 and "The central bank sets rates." or "The government sets rates.") .. "[NEWLINE]" .. DURUS[e.du] .. ". " .. (e.sk == 1 and "Capital controls in force." or "Capital moves freely."));
	Controls.FonDugme:SetHide(e.sd == 0);
	Controls.FonDugme:SetToolTipString("George Soros and " .. UlkeAdi(i));
	Controls.FonDugme:RegisterCallback(Mouse.eLClick, function() FonAc(i); end);
	local oran, faiz, yon = p:CalculateGoldRate(), D26.FaizGideri(i), D26.BorcYonu(i);
	local kur, rez = math.floor(e.kur / 1000 + 0.5) - 100, D26.RezervAyi(i);
	local satir = {
		{ Renk(Yuzde(e.by), e.by >= v[13], e.by < 0), "trend " .. Yuzde(v[13]) },
		{ Renk(Yuzde(e.en), false, e.en >= 1000), "expected " .. Yuzde(e.cap) },
		{ Yuzde(e.pf), "real rate " .. Yuzde(e.pf - e.cap, true) },
		{ Renk(Yuzde(e.fa), false, e.fa >= 1500), "risk premium " .. Yuzde(e.sp) },
		{ Renk(D26.BorcOrani(i) .. "% of GDP", false, D26.BorcOrani(i) > v[11]), string.format("%+.1f points a year, average rate %.1f%%", yon / 10, e.ef / 100) },
		{ Renk(string.format("%+d", math.floor(oran)), oran > 0, oran < 0) .. " [ICON_GOLD]", string.format("trade %+d, interest -%d", math.floor(e.tic / 10), faiz) },
		{ kur == 0 and "as in 2026" or Renk(math.abs(kur) .. "% " .. (kur > 0 and "weaker" or "stronger"), kur < 0, kur >= 25), "against the dollar, since 2026" },
		{ Renk(string.format("%.1f months", rez / 10), false, rez < 25 and e.kr ~= 3 and v[11] < 75), "of imports, " .. e.rez .. " [ICON_GOLD]" },
	};
	for n, x in ipairs(satir) do Controls["EAd" .. n]:SetText(EGOSTERGE[n]); Controls["EDeger" .. n]:SetText(x[1]); Controls["ENot" .. n]:SetText(x[2]); end
	Controls.EYorum:SetText(Yorum(i));
	Controls.EKararlar:SetHide(i ~= ben);
	if (i ~= ben) then return; end
	local a, dilim, altin = D26.FaizAdimi(e.pf), D26.BorcDilimi(i), p:GetGold();
	local avro, hazir = e.kr == 3, Hazir(ben, 2);
	EKO[1][1], EKO[2][1], EKO[3][1], EKO[4][1] = "-" .. Yuzde(4 * a), "-" .. string.format("%.2f%%", a / 100), "+" .. string.format("%.2f%%", a / 100), "+" .. Yuzde(4 * a);
	EKO[13][1] = e.af == 1 and "Money: printed" or "Money: bonds";
	EKO[15][1] = "Borrow " .. dilim; EKO[16][1] = "Repay " .. math.min(dilim, e.borc);
	local acik = {
		[1] = not avro and e.pf > 0, [2] = not avro and e.pf > 0, [3] = not avro, [4] = not avro, [5] = not avro and e.oto == 0, [6] = not avro and e.kr ~= 0, [7] = not avro and e.kr ~= 1, [8] = not avro and e.kr ~= 2, [9] = true,
		[10] = e.du ~= 0 and e.imf == 0, [11] = e.du ~= 1 and e.imf == 0, [12] = e.du ~= 2 and e.imf == 0, [13] = not avro, [14] = e.tem == 0, [15] = not D26.PiyasaKapali(i), [16] = altin >= math.min(dilim, e.borc) and e.borc > 0, [39] = D26.ImfOlur(i),
	};
	for b, k in pairs(EKO) do
		local ac = hazir and acik[b] and not (e.sd == 3 and D26.FonKilit(b)) or false;
		Controls["EBY" .. b]:SetText(k[1]); Controls["EB" .. b]:SetToolTipString(k[2]); Controls["EB" .. b]:SetDisabled(not ac); Controls["EB" .. b]:SetAlpha(ac and 1.0 or 0.5);
		Controls["EB" .. b]:RegisterCallback(Mouse.eLClick, function() EkoGonder(b); Ciz(); end);
	end
	Controls.EBekleyen:SetText(g_gonderilen[2] == Game.GetGameTurn() and "Order given. It takes effect when the month ends." or D26.S.p[ben].sehir < 0 and "Orders open after the first month." or "One economic order a month. Embargoes count as well.");
end

-- Yollar haritada: altin rengi acik, turuncu aksayan, kirmizi kesik
local g_yolVar = false;
local function YolSil() if (g_yolVar) then Events.ClearHexHighlights(); g_yolVar = false; end end
local function YolCiz(f, y)
	local r = (y >= 90) and Vector4(1.0, 0.82, 0.30, 1) or (y > 0) and Vector4(1.0, 0.45, 0.10, 1) or Vector4(0.85, 0.08, 0.08, 1);
	local en = Map.GetGridSize();
	for _, k in ipairs(D26_V.yol[f[6]]) do Events.SerialEventHexHighlight(ToHexFromGrid(Vector2(k % en, math.floor(k / en))), true, r); end
	g_yolVar = true;
end

-- Bir ulkenin butun yollari: kucukten buyuge cizilir ki buyuk akislar ustte kalsin
LuaEvents.D26_Yollar.Add(function(i)
	local l = {};
	for n, f in ipairs(D26_V.akis) do if (f[1] == D26.kod[i] or f[2] == D26.kod[i]) then l[#l + 1] = n; end end
	table.sort(l, function(a, b) local x, y = D26_V.akis[a][4], D26_V.akis[b][4]; if (x == y) then return a < b; end return x < y; end);
	YolSil();
	for _, n in ipairs(l) do YolCiz(D26_V.akis[n], D26.E.ac[n][1]); end
	UIManager:DequeuePopup(ContextPtr);
end);

-- Dar sutunda birlesik ulkelerin ilk adi yeter: "Czechia, Slovakia and Hungary" yerine "Czechia"
local function UcAdi(kod)
	local ad = kod == "ASYA" and "Asia" or (D26.no[kod] and UlkeAdi(D26.no[kod])) or kod;
	return ad == "United Arab Emirates" and "UAE" or string.match(ad, "^(.-),") or string.match(ad, "^(.-) and ") or ad;
end
local function TicaretCiz(ben, i)
	local E, kod = D26.E, D26.kod[i];
	local c = GameInfo.Civilizations[Players[i]:GetCivilizationType()];
	IconHookup(c.PortraitIndex, 80, c.IconAtlas, Controls.BayrakTic);
	Controls.AdTic:SetText(UlkeAdi(i));
	local l, satis, alis, ikili = {}, 0, 0, 0;
	for n, f in ipairs(D26_V.akis) do
		if (f[1] == kod or f[2] == kod) then
			l[#l + 1] = n;
			local x = f[4] * E.ac[n][1] / 1000;
			if (f[3] ~= "AID") then if (f[1] == kod) then satis = satis + x; else alis = alis + x; end end
			if (i ~= ben and (f[1] == D26.kod[ben] or f[2] == D26.kod[ben])) then ikili = ikili + f[4] / 10; end
		end
	end
	table.sort(l, function(a, b) local x, y = D26_V.akis[a][4], D26_V.akis[b][4]; if (x == y) then return a < b; end return x > y; end);
	Controls.AltTic:SetText(string.format("Main routes: exports $%d bn, imports $%d bn a year. Trade adds %+d [ICON_GOLD] a month.[NEWLINE]World prices, end of 2026 = 100: oil %d, grain %d.", satis, alis, math.floor(E.p[i].tic / 10), math.floor(E.petrol / 10), math.floor(E.tahil / 10)));
	local s = {};
	for _, k in ipairs({ "HUR", "BAB", "SUE", "BOS" }) do local x = D26.BogazAcikligi(k); s[#s + 1] = BOGAZAD[k] .. " " .. Renk(x .. "%", x >= 90, x < 50); end
	Controls.Bogazlar:SetText(table.concat(s, "    "));
	g_akislar:ResetInstances();
	for _, n in ipairs(l) do
		local f, y, neden = D26_V.akis[n], E.ac[n][1], E.ac[n][2];
		local a = g_akislar:GetInstance();
		local yol = {};
		for _, k in ipairs(f[7]) do yol[#yol + 1] = BOGAZAD[k]; end
		for _, k in ipairs(f[8]) do yol[#yol + 1] = UcAdi(k); end
		a.Mal:SetText(MAL[f[3]] .. (f[1] == kod and " to " .. UcAdi(f[2]) or " from " .. UcAdi(f[1])) .. (f[5] == "G" and " (shadow fleet)" or ""));
		a.Guzergah:SetText(KisaYol(yol));
		a.Deger:SetText(f[4] >= 100 and string.format("$%d bn", f[4] / 10) or string.format("$%.1f bn", f[4] / 10));
		a.Durum:SetText(Renk(y .. "%", y >= 90, y < 50));
		a.Kok:SetToolTipString((f[5] == "B" and "Pipeline" or f[5] == "K" and "Overland" or "By sea") .. (#yol > 0 and " through " .. table.concat(yol, ", ") or "") .. ". Running at " .. y .. "%" .. (neden and ": " .. (NEDEN[neden] or (BOGAZAD[neden] or neden) .. " restricted") or "") .. ".[NEWLINE]Click to see the route on the map.");
		a.Kok:RegisterCallback(Mouse.eLClick, function()
			YolSil(); YolCiz(f, y);
			local yk = D26_V.yol[f[6]];
			UI.LookAt(Map.GetPlotByIndex(yk[math.floor((#yk + 1) / 2)]), 0);
			UIManager:DequeuePopup(ContextPtr);
		end);
	end
	Controls.AkisYigini:CalculateSize(); Controls.AkisYigini:ReprocessAnchoring(); Controls.AkisKaydirma:CalculateInternalSize();
	Controls.HaritaYazi:SetText("Show all routes on the map");
	Controls.HaritaDugme:SetToolTipString("Gold: open. Orange: restricted. Red: cut.");
	Controls.HaritaDugme:RegisterCallback(Mouse.eLClick, function() LuaEvents.D26_Yollar(i); end);
	Controls.AmbargoDugme:SetHide(i == ben);
	if (i == ben) then Controls.TBekleyen:SetText("Enemy warships on a route halve it. Straits, pipelines and embargoes decide the rest."); return; end
	local var, hazir = E.amb[ben * 100 + i], Hazir(ben, 2);
	Controls.AmbargoYazi:SetText(var and "Lift the embargo" or "Embargo " .. UlkeAdi(i));
	Controls.AmbargoDugme:SetToolTipString((var and "Trade between you starts again." or "All trade between you stops, and pipelines across your land close for them.") .. " It counts as your economic order of the month.");
	Controls.AmbargoDugme:SetDisabled(not hazir); Controls.AmbargoDugme:SetAlpha(hazir and 1.0 or 0.5);
	Controls.AmbargoDugme:RegisterCallback(Mouse.eLClick, function() EkoGonder(D26.EKO_EYLEM.AMBARGO + i); Ciz(); end);
	Controls.TBekleyen:SetText(g_gonderilen[2] == Game.GetGameTurn() and "Order given. It takes effect when the month ends." or E.amb[i * 100 + ben] and "They have an embargo on you." or string.format("Main trade between you: $%d bn a year.", ikili));
end

---------------------------------------------------------------------
-- Programlar sayfasi: F-35, KAAN, Turan
---------------------------------------------------------------------
local ENGEL = { gone = "The United States no longer exists. No new aircraft will come.", blocked = "Washington has blocked the sale.", war = "No sale to a country at war with the United States.", embargo = "The American embargo rules out any sale.",
	relations = "Washington does not trust this government. The sale is out of the question until relations improve." };
local function PCubuk(n, ad, v, yazi) Controls["PAd" .. n]:SetText(ad); Controls["PCubuk" .. n]:SetSizeX(math.max(1, math.floor(280 * v / 100))); Controls["PDeger" .. n]:SetText(yazi or v .. "%"); end
local function PDugme(ad, yazi, ipucu, acik, eylem)
	Controls[ad]:SetHide(yazi == nil);
	if (yazi == nil) then return; end
	Controls[(string.gsub(ad, "Dugme", "DugmeYazi"))]:SetText(yazi); Controls[ad]:SetToolTipString(ipucu); Controls[ad]:SetDisabled(not acik); Controls[ad]:SetAlpha(acik and 1.0 or 0.5);
	Controls[ad]:RegisterCallback(Mouse.eLClick, function() EkoGonder(eylem); Ciz(); end);
end
local function Hiz(n) return n == 0 and "no progress" or string.format("%+d a month", n); end
local function ProgramCiz(ben, i)
	local E, A, no, c = D26.E, D26.EKO_EYLEM, D26.no, GameInfo.Civilizations[Players[i]:GetCivilizationType()];
	local e, hazir, abd, tr = E.p[i], Hazir(ben, 2), no.USA, no.TUR;
	IconHookup(c.PortraitIndex, 80, c.IconAtlas, Controls.BayrakProg);
	Controls.AdProg:SetText(UlkeAdi(i));
	Controls.AltProg:SetText("Weapons programs and unions that take years and depend on who your friends are.[NEWLINE]Each decision here counts as your economic order of the month.");
	-- F-35
	local engel, y = i ~= abd and D26.F35Engel(i) or nil, nil;
	Controls.F35Durum:SetText(i == abd and "Manufacturer" or engel and Uyari("Suspended") or e.fi >= 100 and "Operator" or e.fp == 1 and "Partner in waiting" or "Outside the program");
	if (i == abd) then y = "Built at home, and every buyer needs your consent. Select a country to clear or to block its purchase. The F-22 is never sold.";
	elseif (engel) then y = ENGEL[engel] .. (e.fi > 0 and engel ~= "gone" and " Every month in the cold costs five points of progress." or "");
	elseif (e.fi >= 100) then y = "The F-35 can be built in every city with an airport, as long as Washington keeps the country in the program.";
	elseif (e.fp == 1) then
		local h = D26.F35Hizi(i);
		y = "Training, bases and paperwork: " .. Hiz(h) .. " at a cost of " .. h * D26.F35_BEDEL .. " [ICON_GOLD]. First aircraft in about " .. math.ceil((100 - e.fi) / h) .. " months. The closer you are to Washington, the faster it goes.";
	else y = "Only countries on good terms with Washington can buy the F-35. Joining costs gold every month until the first aircraft arrive."; end
	Controls.F35Yazi:SetText(y);
	PCubuk(1, "Progress", e.fi);
	if (i == ben and i ~= abd) then PDugme("F35Dugme1", e.fp == 1 and "Leave the program" or "Join the program", e.fp == 1 and "Stop paying. Progress stays, but no new steps are taken." or "Apply for the F-35. Progress depends on your relations with the United States.", hazir and (e.fp == 1 or engel == nil), A.F35);
	elseif (ben == abd and i ~= abd) then PDugme("F35Dugme1", "Clear the sale", "Congress approves. The country joins the program and gains 15 points at once.", hazir and (e.fb == 1 or e.fp == 0 or e.fi < 100), A.F35_ONAY + i);
	else PDugme("F35Dugme1"); end
	if (ben == abd and i ~= abd) then PDugme("F35Dugme2", "Block the sale", "The country loses access. Existing aircraft stay, new ones cannot be built.", hazir and e.fb == 0, A.F35_BLOK + i); else PDugme("F35Dugme2"); end
	-- KAAN
	local kalan = D26.KAAN_TUR - D26.S.tur;
	local trAd = tr and UlkeAdi(tr) or "";
	Controls.KaanDurum:SetText(kalan > 0 and Tarih(D26.KAAN_TUR) or "In production");
	Controls.KaanYazi:SetText(kalan > 0 and (trAd .. " builds its own fifth generation fighter. Serial production starts in " .. kalan .. " months in Ankara and Çorum. No foreign government can stop it.")
		or (trAd .. " builds the KAAN in Ankara and Çorum. Whoever holds the cities holds the assembly lines, but only " .. trAd .. " knows how to run them."));
	-- Turan
	Controls.TuranDurum:SetText(E.tu == 2 and "[COLOR_POSITIVE_TEXT]Founded[ENDCOLOR]" or E.tu == 1 and "In progress" or "An idea");
	Controls.TuranYazi:SetText(E.tu == 2 and (trAd .. " leads the union. Members trade freely, follow Ankara and stand by it in war. Moscow and Tehran watch with suspicion.")
		or E.tu == 1 and ("Members come closer each month. It costs " .. D26.TURAN_BEDEL .. " [ICON_GOLD] a month. Influence and gifts speed them up, Russian influence slows them down. The union is founded when all of them reach 100%.")
		or ("Only " .. trAd .. " can call the Turkic states into a union. It takes years: Azerbaijan is close, Central Asia still looks to Moscow as well."));
	for n = 1, #D26.TURAN_UYE do
		local m = D26.TuranUye(n);
		PCubuk(n + 1, UcAdi(D26.TURAN_UYE[n]), m and E.tp[n] or 0, m == nil and "gone" or E.tu == 2 and "member" or E.tp[n] .. "%");
	end
	if (ben == tr and E.tu < 2) then PDugme("TuranDugme", E.tu == 1 and "Suspend the process" or "Launch the Turan process", E.tu == 1 and "Stop paying. The members keep the progress they have made." or "Invite Azerbaijan, Kazakhstan, Uzbekistan and Turkmenistan. Russia and Iran will not like it.", hazir, A.TURAN);
	else PDugme("TuranDugme"); end
	Controls.PBekleyen:SetText(g_gonderilen[2] == Game.GetGameTurn() and "Order given. It takes effect when the month ends." or (ben == tr and E.tu == 1 and "Slowest member: " .. (function()
		local en, ad = 999, "";
		for n = 1, #D26.TURAN_UYE do if (D26.TuranUye(n) and E.tp[n] < en) then en, ad = E.tp[n], UcAdi(D26.TURAN_UYE[n]) .. ", " .. Hiz(D26.TuranHizi(n)); end end
		return ad; end)() .. ".") or "");
end

---------------------------------------------------------------------
-- Gelecek sayfasi: kim hangi teknolojide, cip erisimi, issizlik
---------------------------------------------------------------------
local function GCubuk(n, ad, v, yazi, ipucu) Controls["GEtiket" .. n]:SetText(ad); Controls["GCubuk" .. n]:SetSizeX(math.max(1, math.floor(280 * math.min(100, v) / 100))); Controls["GDeger" .. n]:SetText(yazi); Controls["GEtiket" .. n]:SetToolTipString(ipucu); end
local function GelecekCiz(ben, i)
	local E, p, c = D26.E, Players[i], GameInfo.Civilizations[Players[i]:GetCivilizationType()];
	local e, t, su = E.p[i], Teams[p:GetTeam()], p:GetCurrentResearch();
	IconHookup(c.PortraitIndex, 80, c.IconAtlas, Controls.BayrakGel);
	Controls.AdGel:SetText(UlkeAdi(i));
	Controls.AltGel:SetText("The race beyond 2026: " .. D26.GelecekSayisi(i) .. " of " .. #D26_V.gelecek .. " technologies.[NEWLINE]Research them in the technology tree, then build what they allow in your cities.");
	for n, tip in ipairs(D26_V.gelecek) do
		local r = GameInfo.Technologies[tip];
		local bilen, var = {}, t:IsHasTech(r.ID);
		for j = 0, GameDefines.MAX_MAJOR_CIVS - 1 do if (E.p[j] and Players[j]:IsAlive() and Teams[Players[j]:GetTeam()]:IsHasTech(r.ID)) then bilen[#bilen + 1] = UlkeAdi(j); end end
		IconHookup(r.PortraitIndex, 45, r.IconAtlas, Controls["GSimge" .. n]);
		Controls["GSimge" .. n]:SetAlpha(var and 1.0 or 0.45);
		Controls["GAd" .. n]:SetText(var and "[COLOR_POSITIVE_TEXT]" .. Tekno(n) .. "[ENDCOLOR]" or Tekno(n));
		local yuzde = math.floor(100 * t:GetTeamTechs():GetResearchProgress(r.ID) / math.max(1, p:GetResearchCost(r.ID)));
		Controls["GDurum" .. n]:SetText(var and "In use" or su == r.ID and ("In research, " .. yuzde .. "%") or #bilen > 0 and ("Known to " .. (#bilen == 1 and bilen[1] or #bilen .. " countries")) or "Nobody has it yet");
		Controls["GKutu" .. n]:SetToolTipString(Locale.ConvertTextKey(r.Help) .. (#bilen > 0 and "[NEWLINE][NEWLINE]Known to: " .. table.concat(bilen, ", ") .. "." or ""));
	end
	local ca, sg = D26.CipErisimi(i), D26.SiberGuc(i);
	GCubuk(1, "Advanced chips", ca == 0 and 0 or ca == 1 and 50 or 100, ca == 0 and Uyari("cut off") or ca == 1 and "imported" or "made at home", "Cut off by an American embargo or by war with the United States. Half of the research on artificial intelligence, quantum computing, autonomous aircraft, robots and AGI is lost until the country has its own foundry.");
	GCubuk(2, "Jobs lost to machines", e.is, e.is >= 25 and Uyari(e.is .. "%") or e.is .. "%", "Rises with every Automated Factory and with AGI, fades as people find new work. A loose budget makes it fade faster. Every five points cost one point of legitimacy.");
	GCubuk(3, "Cyber power", sg * 10, sg == 0 and "none" or sg .. " of 10", "Cyber Command and quantum codebreaking. Your networks abroad grow faster and foreign networks at home are caught more often.");
	Controls.GYorum:SetText(E.agi >= 0 and (UlkeAdi(E.agi) .. " built the first general artificial intelligence. Everybody else is catching up.")
		or D26.CipYavas(i) and "The current research needs chips that the country cannot buy. It moves at half speed."
		or e.is >= 25 and "The factories are full of robots and the streets are full of the people they replaced. Spending more for a while calms them."
		or "Nobody has a general artificial intelligence yet. The road leads through chips, data centres, quantum computing and robots.");
end

---------------------------------------------------------------------
-- Genel sayfa: Nukleer, Bloklar, Guc (icerik D26_Ekran2)
---------------------------------------------------------------------
D26.Ekran = { UlkeAdi = UlkeAdi, UcAdi = UcAdi, Uyari = Uyari, Renk = Renk, Taraf = Taraf, Tarih = Tarih, Tahmin = Tahmin };
include("D26_Ekran2");
local function GenelCiz(ben, i)
	local alt, C = g_alt[g_sayfa] or 1, Controls;
	local sekme, c = D26.GENEL[g_sayfa], GameInfo.Civilizations[Players[i]:GetCivilizationType()];
	local yer = g_sayfa * 10 + alt;
	local r = sekme[alt][2](ben, i, g_satir[yer]);
	IconHookup(c.PortraitIndex, 80, c.IconAtlas, C.BayrakGen);
	C.AdGen:SetText(UlkeAdi(i)); C.AltGen:SetText(D26.Artikel(r.alt));
	for n = 1, 4 do
		local var = #sekme > 1 and sekme[n] ~= nil;
		C["GenAlt" .. n]:SetHide(not var);
		if (var) then
			C["GenAltYazi" .. n]:SetText(sekme[n][1]); C["GenAlt" .. n]:SetDisabled(n == alt); C["GenAlt" .. n]:SetAlpha(n == alt and 0.6 or 1.0);
			C["GenAlt" .. n]:RegisterCallback(Mouse.eLClick, function() g_alt[g_sayfa] = n; Ciz(); end);
		end
	end
	C.GenIcerik:SetOffsetVal(0, #sekme > 1 and 128 or 98);
	C.GenBaslik:SetText(r.baslik); C.GenDurum:SetText(r.durum or ""); C.GenYazi:SetText(D26.Artikel(r.yazi));
	for n = 1, 8 do
		local x = r.satir[n];
		C["GenSatir" .. n]:SetHide(x == nil);
		if (x) then
			C["GenAd" .. n]:SetText(x[1]); C["GenDeger" .. n]:SetText(x[3]); C["GenKutu" .. n]:SetHide(x[2] == nil); C["GenSec" .. n]:SetHide(not x.secili);
			if (x[2]) then C["GenCubuk" .. n]:SetSizeX(math.max(1, math.min(180, math.floor(180 * x[2] / 100)))); end
			C["GenSatir" .. n]:SetToolTipString(D26.Artikel(x[4] or ""));
			C["GenSatir" .. n]:RegisterCallback(Mouse.eLClick, function() if (x.ulke) then g_secili = x.ulke; Ciz(); elseif (x.sec) then g_satir[yer] = x.sec; Ciz(); end end);
		end
	end
	C.GenBaslik2:SetText(r.baslik2 or ""); C.GenDurum2:SetText(r.durum2 or ""); C.GenYazi2:SetText(D26.Artikel(r.yazi2 or ""));
	local hazir, altin = Hazir(ben, 3) and D26.UcuncuSehir(ben) ~= nil, Players[ben]:GetGold();
	for n = 1, 6 do
		local d = r.dugme[n];
		C["GenDugme" .. n]:SetHide(d == nil);
		if (d) then
			local aile, no = d[3][1], d[3][2];
			local bedel = D26.DunyaOlur(ben, aile, no) and D26.DunyaBedel(ben, aile, no) or 0;
			local acik = hazir and D26.DunyaOlur(ben, aile, no) and altin >= bedel;
			C["GenDugmeYazi" .. n]:SetText(d[1] .. (bedel > 0 and "  " .. bedel .. " [ICON_GOLD]" or ""));
			C["GenDugme" .. n]:SetToolTipString(D26.Artikel(d[2])); C["GenDugme" .. n]:SetDisabled(not acik); C["GenDugme" .. n]:SetAlpha(acik and 1.0 or 0.5);
			C["GenDugme" .. n]:RegisterCallback(Mouse.eLClick, function()
				if (d[4]) then
					g_onay, g_onayKarar = nil, { aile, no };
					C.OnayYazi:SetText(D26.Artikel(d[1] .. "?[NEWLINE][NEWLINE]" .. d[2])); C.Onay:SetHide(false);
				else DunyaGonder(aile, no); Ciz(); end
			end);
		end
	end
	C.GenBekleyen:SetText(g_gonderilen[3] == Game.GetGameTurn() and "Order given. It takes effect when the month ends." or D26.S.p[ben].sehir < 0 and "Orders open after the first month." or D26.UcuncuSehir(ben) == nil and "World affairs need at least three cities." or "One order on world affairs a month.");
end

Ciz = function()
	local S, ben = D26.S, Game.GetActivePlayer();
	if (S.p[ben] == nil) then return; end
	if (g_secili == nil or S.p[g_secili] == nil or not Players[g_secili]:IsAlive()) then g_secili = ben; end
	Liste(ben);
	Controls.SayfaGenel:SetHide(g_sayfa < 6);
	for n = 1, 9 do
		if (SAYFA[n]) then Controls[SAYFA[n]]:SetHide(n ~= g_sayfa); end
		Controls["Sekme" .. n]:SetDisabled(n == g_sayfa); Controls["Sekme" .. n]:SetAlpha(n == g_sayfa and 0.6 or 1.0);
	end
	if (g_sayfa == 2) then EkonomiCiz(ben, g_secili); elseif (g_sayfa == 3) then TicaretCiz(ben, g_secili); elseif (g_sayfa == 4) then ProgramCiz(ben, g_secili); elseif (g_sayfa == 5) then GelecekCiz(ben, g_secili); elseif (g_sayfa >= 6) then GenelCiz(ben, g_secili); else Ayrinti(ben, g_secili); end
	local satirlar, toplu = {}, {};
	for _, o in ipairs(S.olaylar) do local k = TopluAnahtar(o); if (k) then toplu[k] = toplu[k] or {}; table.insert(toplu[k], 1, o); end end
	for _, o in ipairs(S.olaylar) do
		local k, s = TopluAnahtar(o), nil;
		if (k == nil) then s = OlayYazisi(o); elseif (toplu[k]) then s = TopluYazi(toplu[k]); toplu[k] = nil; end
		if (s and #satirlar < 5) then satirlar[#satirlar + 1] = Tarih(o[1]) .. ": " .. s; end
	end
	Controls.Olaylar:SetText(#satirlar > 0 and table.concat(satirlar, "[NEWLINE]") or "Nothing yet.");
	local k = S.kodlar[1];
	Controls.UyumKodu:SetText(k and ("Sync code: [COLOR_POSITIVE_TEXT]" .. k[2] .. "[ENDCOLOR]") or "");
	local eski = {};
	for _, x in ipairs(S.kodlar) do eski[#eski + 1] = "Turn " .. x[1] .. ": " .. x[2]; end
	Controls.UyumKodu:SetToolTipString("In a two player game both screens must show the same code.[NEWLINE]" .. table.concat(eski, "[NEWLINE]")
		.. "[NEWLINE]State: " .. D26.durumKaynagi .. ". Orders by name " .. D26.kanal.ad .. ", by rally point " .. D26.kanal.toplanma .. ".");
end

---------------------------------------------------------------------
-- Ac, kapat, tus
---------------------------------------------------------------------
local function Ac(sayfa) if (sayfa) then g_sayfa = sayfa; end YolSil(); UIManager:QueuePopup(ContextPtr, PopupPriority.Demographics); end
local function Kapat()
	Controls.Onay:SetHide(true);
	g_onay, g_onayKarar = nil, nil;
	FonKapat();
	UIManager:DequeuePopup(ContextPtr);
end
Controls.KapatDugme:RegisterCallback(Mouse.eLClick, Kapat);
Controls.OnayHayir:RegisterCallback(Mouse.eLClick, function() g_onay, g_onayKarar = nil, nil; Controls.Onay:SetHide(true); end);
Controls.OnayEvet:RegisterCallback(Mouse.eLClick, function()
	if (g_onay) then Gonder(4, g_onay); elseif (g_onayKarar) then DunyaGonder(g_onayKarar[1], g_onayKarar[2]); end
	g_onay, g_onayKarar = nil, nil;
	Controls.Onay:SetHide(true);
	Ciz();
end);

ContextPtr:SetInputHandler(function(uiMsg, wParam)
	if (uiMsg == KeyEvents.KeyDown and (wParam == Keys.VK_ESCAPE or wParam == Keys.VK_RETURN)) then
		if (not Controls.Fon:IsHidden()) then FonKapat(); elseif (not Controls.Onay:IsHidden()) then g_onay, g_onayKarar = nil, nil; Controls.Onay:SetHide(true); else Kapat(); end
		return true;
	end
end);
ContextPtr:SetShowHideHandler(function(gizli, ilk)
	if (ilk) then return; end
	if (gizli) then UI.decTurnTimerSemaphore(); else UI.incTurnTimerSemaphore(); Ciz(); end
end);
Controls.Baslik:SetText("World 2026: State Affairs");
Controls.FonBaslik:SetText("The Stateless Statesman");
Controls.FonKapat:RegisterCallback(Mouse.eLClick, FonKapat);
for ad, x in pairs({ FonKabul = D26.FON_KODU.KABUL, FonRed = D26.FON_KODU.RED, FonBoz = D26.FON_KODU.BOZ }) do Controls[ad]:RegisterCallback(Mouse.eLClick, function() EkoGonder(x); FonKapat(); Ciz(); end); end
for n, ad in ipairs({ "Politics", "Economy", "Trade", "Programs", "Future", "Military", "Blocs", "Power", "Society" }) do
	Controls["SekmeYazi" .. n]:SetText(ad);
	Controls["Sekme" .. n]:RegisterCallback(Mouse.eLClick, function() g_sayfa = n; Ciz(); end);
end
Controls.OlayBaslik:SetText("Recent events");

---------------------------------------------------------------------
-- Oyuna baglan
---------------------------------------------------------------------
D26.Tani();
D26.IliskiKur();
D26.NatoKur();
print("D26|kurulum|" .. D26.Kur());
D26.HaritaHazirla();
-- Tek kare dinleyicisi oyun boyunca kalir (dinleyiciyi kendi icinden cikarip yenisini eklemek oyunda calismiyor): once haritayi parca parca acar, sonra fonu izler.
local g_haritaAcik, FonBak = false, nil;
local function HaritaKare()
	if (g_haritaAcik) then if (FonBak) then FonBak(); end return; end
	local pay = D26.HaritaParca(80);
	if (pay == nil) then g_haritaAcik = true; print("D26|harita acildi|" .. Game.GetGameTurn()); LuaEvents.D26_HaritaAcildi(); end
end
Events.LocalMachineAppUpdate.Add(HaritaKare);
-- 63 ulkenin hamlesi animasyonla bir dakikayi asiyor: hizli hareket ve hizli savas acik baslar. Oyunun kendi secenek mesajiyla gider
-- (cok kiside yalniz odayi kuran gonderir); isteyen Options penceresinden kapatir. Genel oyun ayarina dokunmaz.
LuaEvents.D26_HaritaAcildi.Add(function()
	if (not PreGame.IsMultiplayerGame() or Matchmaking.IsHost()) then
		Network.SendGameOptions({ { "GAMEOPTION_QUICK_COMBAT", true }, { "GAMEOPTION_QUICK_MOVEMENT", true } });
	end
end);
-- Olculdu: yuzlerce birligin bayraklari acilista surekli yeniden ciziliyor (22 kare/sn). Katman bir kez kapatilip acilinca goruntu ayni
-- kaliyor, hiz 69 kare/sn oluyor. Yapay zekanin ay islemesi de kare hizina bagli oldugu icin her ay basinda ve sonunda tazelenir.
local function KatmanTazele()
	if (InStrategicView()) then return; end
	for _, ad in ipairs({ "UnitFlagManager", "CityBannerManager" }) do
		local c = ContextPtr:LookUpControl("/InGame/" .. ad);
		if (c and not c:IsHidden()) then c:SetHide(true); c:SetHide(false); end
	end
end
LuaEvents.D26_HaritaAcildi.Add(KatmanTazele);
Events.ActivePlayerTurnStart.Add(KatmanTazele);
Events.ActivePlayerTurnEnd.Add(KatmanTazele);
-- Fon sana saldirinca, sartlarini one surunce ve cevabin son ayinda penceresi kendiliginden acilir. Karar ay isleyisinin icinde dogar, pencere sonraki karede gelir.
local g_fonIz = 0;
FonBak = function()
	local ben = Game.GetActivePlayer(); local e = D26.E and D26.E.p[ben];
	local iz = (e and (e.sd == 1 or e.sd == 2)) and e.sd * 10 + ((e.sd == 2 and e.sm == 1) and 1 or 0) or 0;
	if (iz == g_fonIz) then return; end
	g_fonIz = iz;
	if (iz > 0) then g_secili, g_sayfa = ben, 2; if (ContextPtr:IsHidden()) then Ac(2); else Ciz(); end FonAc(ben); end
end
D26.Yukle();
D26.EkoYukle();
D26.DunyaYukle();
local g_toplu, g_topluSira = {}, {};
D26.olayGeldi = function(o)
	local k = TopluAnahtar(o);
	if (k) then if (not g_toplu[k]) then g_toplu[k] = {}; g_topluSira[#g_topluSira + 1] = k; end table.insert(g_toplu[k], o); return; end
	local s = OlayYazisi(o);
	if (s) then Events.GameplayAlertMessage(s); end
end
local function TopluBas()
	for _, k in ipairs(g_topluSira) do local s = TopluYazi(g_toplu[k]); if (s) then Events.GameplayAlertMessage(s); end end
	g_toplu, g_topluSira = {}, {};
end
GameEvents.PlayerDoTurn.Add(function(id)
	local saat = os and os.clock and os.clock() or 0;		-- yalniz gunluk: kurallarimiz turu yavaslatiyorsa gorunsun
	if (D26.kod[id]) then D26.Dengele(id); end
	D26.OyuncuTuru(id);
	if (#g_topluSira > 0) then TopluBas(); end
	if (saat > 0 and os.clock() - saat > 0.1) then print(string.format("D26|yavas|%d|%.2f", id, os.clock() - saat)); end
end);

Events.ActivePlayerTurnStart.Add(function()
	KanaliTemizle(); YolSil();
	if (g_fon) then if (D26.E.p[g_fon].sd == 0) then FonKapat(); else FonCiz(g_fon); end end
	if (not ContextPtr:IsHidden()) then Ciz(); end
end);

-- Sag ustteki "ek bilgi" menusune, oyunun kendi ekranlarinin yanina girdi ekle.
LuaEvents.AdditionalInformationDropdownGatherEntries.Add(function(girdiler)
	table.insert(girdiler, { text = "Politics and Intelligence", call = function() Ac(1); end });
	table.insert(girdiler, { text = "Economy", call = function() Ac(2); end });
	table.insert(girdiler, { text = "Trade Routes", call = function() Ac(3); end });
	table.insert(girdiler, { text = "Programs and Alliances", call = function() Ac(4); end });
	table.insert(girdiler, { text = "Future Technologies", call = function() Ac(5); end });
	table.insert(girdiler, { text = "Nuclear Forces, Straits, Arms", call = function() Ac(6); end });
	table.insert(girdiler, { text = "NATO, EU and OPEC+", call = function() Ac(7); end });
	table.insert(girdiler, { text = "Power and Movements", call = function() Ac(8); end });
	table.insert(girdiler, { text = "Society", call = function() Ac(9); end });
end);
LuaEvents.RequestRefreshAdditionalInformationDropdownEntries();
LuaEvents.D26_PolitikaAc.Add(function(i) g_secili = i; Ac(); end);

print("D26|pencere yuklendi|durum " .. D26.durumKaynagi .. "|tur " .. Game.GetGameTurn());
ContextPtr:SetHide(true);

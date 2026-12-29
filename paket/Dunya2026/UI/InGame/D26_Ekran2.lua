-- Dunya 2026: NUKLEER, BLOKLAR ve GUC sayfalarinin icerigi ile dunya siyaseti olaylarinin cumleleri
-- Ucu de ayni cizim kalibini kullanir (D26_Politika: GenelCiz): baslik, en cok sekiz gosterge, secilen satirin aciklamasi, en cok alti dugme.
-- Burada yalniz yazi vardir; hicbir sey durumu degistirmez. Yazilar Ingilizce (oyun fontunda g-breve, s-cedilla, noktasiz i, noktali I yok).
local X = D26.Ekran;
local UlkeAdi, UcAdi, Uyari, Renk, Taraf, Tarih, Tahmin = X.UlkeAdi, X.UcAdi, X.Uyari, X.Renk, X.Taraf, X.Tarih, X.Tahmin;
local BUYUK = GameDefines.MAX_MAJOR_CIVS;
local Bol = D26.Bol;
local function Iyi(s) return "[COLOR_POSITIVE_TEXT]" .. s .. "[ENDCOLOR]"; end
local function Ay(n) return n .. (n == 1 and " month" or " months"); end
local function Bin(n) local s = tostring(n); return string.len(s) > 3 and string.sub(s, 1, -4) .. "," .. string.sub(s, -3) or s; end
local function Liste(l, en) local a = {}; for n, i in ipairs(l) do if (n <= (en or 99)) then a[#a + 1] = UcAdi(D26.kod[i]); end end return table.concat(a, ", ") .. (#l > (en or 99) and " and " .. (#l - en) .. " more" or ""); end
local function Kucuk(s) return string.lower(string.sub(s, 1, 1)) .. string.sub(s, 2); end
local function Ad(kod) return D26.no[kod] and UlkeAdi(D26.no[kod]) or kod; end
local function Savasta(a, b) return D26.Savasta(a, b); end
-- Cumle icinde "the United States": oyunun kisa ulke adlarinda artikel yok
local ARTIKEL = { "United States", "United Kingdom", "United Arab Emirates", "Netherlands" };
local function Artikel(s)
	for _, k in ipairs(ARTIKEL) do
		s = string.gsub(s, "()" .. k, function(p)
			local once = string.sub(s, math.max(1, p - 4), p - 1);
			if (string.lower(once) == "the ") then return nil; end
			return ((p == 1 or string.find(once, "%]$") or string.find(once, "%. $")) and "The " or "the ") .. k;
		end);
	end
	return s;
end
D26.Artikel = Artikel;
local MERKEZ = { USA = "Washington", RUS = "Moscow", TUR = "Ankara", IRN = "Tehran", SAU = "Riyadh", ARE = "Abu Dhabi", FRA = "Paris", GBR = "London", ISR = "Israel", QAT = "Doha" };
local function K(aile, n) return { aile, n or 1 }; end

---------------------------------------------------------------------
-- Olay cumleleri
---------------------------------------------------------------------
local BLOKAD = { "NATO", "the European Union", "OPEC+" };
local BLOK = { "NATO", "AB", "OPEC" };
local function OnergeAdi(b, tip, h)
	if (b == 1) then return tip == 1 and "admit " .. UlkeAdi(h) .. " to NATO" or tip == 2 and "raise defence spending" or "arm Ukraine together"; end
	if (tip == 1) then return D26.BirlikYaptirimi(h) and "lift the sanctions on " .. UlkeAdi(h) or "put sanctions on " .. UlkeAdi(h); end
	return tip == 2 and "build a common defence fund" or tip == 3 and "borrow together" or tip == 4 and "admit " .. UlkeAdi(h) .. " to the European Union" or "extend the sanctions on " .. UlkeAdi(h);
end
D26.OnergeAdi = OnergeAdi;
local DUNYA = {
	function(i) return Uyari("Drones set oil facilities on fire in " .. UlkeAdi(i) .. ". Oil gets dearer for a few months."); end,
	function(i) return Uyari("Drought ruins the harvest in " .. UlkeAdi(i) .. ". Grain gets dearer."); end,
	function(i) return Uyari("A new wave of refugees leaves " .. UlkeAdi(i) .. " for Europe. The far right grows louder."); end,
	function(i, b) local c = Players[i]:GetCityByID(b); return Uyari("Earthquake in " .. (c and c:GetName() .. ", " or "") .. UlkeAdi(i) .. ". The state is judged by how fast it digs."); end,
	function(i) return Uyari("A senior commander is assassinated in " .. UlkeAdi(i) .. "."); end,
	function(i, b) return Uyari("The leader of " .. UlkeAdi(i) .. " dies in office. The power centres fight over the succession."); end,
	function(i) return Uyari("A cyber attack blacks out the grid of " .. UlkeAdi(i) .. "."); end,
	function(i) return Uyari("Banks fail in " .. UlkeAdi(i) .. ". The treasury steps in."); end,
	function(i) return "A general strike brings " .. UlkeAdi(i) .. " to a halt."; end,
	function(i) return "Fires and floods hit " .. UlkeAdi(i) .. ". Rebuilding costs money."; end,
};
local function OrgAd(n) return D26.ORGUT[n].ad; end
-- Komuta yok olunca emri kim uygular: Rusya'da Perimeter, Ingiltere'de denizaltidaki mektup, ABD'de havadaki komuta ucagi
local SONEMIR = { RUS = "Perimeter launches everything that is left at ", GBR = "The letter of last resort is opened at sea, and the Tridents launch at ", FRA = "The submarines at sea carry out the last order and launch at ",
	USA = "The command post in the air gives the order, and the missiles launch at ", ISR = "The Samson option: the Jerichos launch at " };
local IHRACATAD = { "it sells to everybody who is not an enemy", "it sells to allies only", "it sells to nobody" };
local IHRACATKISA = { "everybody but enemies", "allies only", "nobody" };
local function BOGAZISTEK(a) return ({ "apply Montreux to the letter", "keep outside fleets out of the Black Sea", "open the strait to friendly fleets", "" })[D26.BogazIstegi(a)]; end
local function TakimAdi(n) return n >= 100 and D26.RAKIP[n - 100] or D26.kod[n] == "GBR" and "England" or UlkeAdi(n); end
function D26.DunyaOlayYazisi(o, ben)
	local E, t, a, b, c = D26.OLAY, o[2], o[3], o[4], o[5];
	local function U(i) return UlkeAdi(i); end
	if (t == E.NUKE) then return Uyari("Nuclear strike: " .. U(a) .. " hits " .. U(b) .. (c >= 4 and " with " .. math.floor(c / 2) .. " missiles" or "") .. "." .. (c % 2 == 1 and " The capital is gone." or ""));
	elseif (t == E.OLU_EL) then
		if (c == 1) then return Uyari("The command of " .. U(a) .. " is gone, and nothing in its arsenal reaches " .. U(b) .. ". There is no answer."); end
		return Uyari("Dead Hand: the command of " .. U(a) .. " is gone. " .. (SONEMIR[D26.kod[a]] or "The last order stands: the missiles launch at ") .. U(b) .. ".");
	elseif (t == E.KARSILIK) then return Uyari(U(a) .. " answers with nuclear weapons against " .. U(b) .. ".");
	elseif (t == E.SUSTU) then return U(a) .. " does not answer the nuclear strike of " .. U(b) .. ".";
	elseif (t == E.SON_CARE) then return Uyari(U(a) .. " is close to collapse and reaches for its last resort against " .. U(b) .. ".");
	elseif (t == E.PROGRAM_IFSA) then return Uyari("Exposed: " .. U(a) .. " is working on a nuclear weapon.");
	elseif (t == E.PROGRAM_DURDU) then return U(a) .. " gives up its nuclear programme.";
	elseif (t == E.BOMBA) then return Uyari(U(a) .. " tests a nuclear weapon. The world has a new nuclear power.");
	elseif (t == E.SABOTAJ) then return b == 1 and "Explosions at a nuclear site in " .. U(a) .. ". The programme is set back by months." or "An attempt to sabotage the nuclear programme of " .. U(a) .. " fails.";
	elseif (t == E.ONERGE) then
		if (a == 0) then return c == ben and "Brussels decides on trade for its members. Your proposal could not be tabled." or nil; end
		return BLOKAD[Bol(a, 10)] .. " will vote: " .. OnergeAdi(Bol(a, 10), a % 10, b) .. (c >= 0 and ", proposed by " .. U(c) or "") .. ".";
	elseif (t == E.ONERGE_SONUC) then
		local bn, tip = Bol(a, 10), a % 10;
		local ne = (bn == 2 and tip == 1) and "sanctions policy towards " .. U(b) or OnergeAdi(bn, tip, b);
		if (c == 500) then return BLOKAD[bn] .. " agrees: " .. ne .. "."; elseif (c == 600) then return BLOKAD[bn] .. " finds no majority: " .. ne .. "."; elseif (c == 700) then return "The European Parliament votes it down: " .. ne .. "."; end
		return Uyari(U(c) .. " vetoes it in " .. BLOKAD[bn] .. ": " .. ne .. ".");
	elseif (t == E.BLOK_HABER) then return Uyari(U(b) .. " gives notice: it leaves " .. BLOKAD[a] .. " in " .. Ay(D26.CIKIS_AY[BLOK[a]]) .. ".");
	elseif (t == E.BLOK_GIRDI) then return Iyi(U(b) .. " joins " .. BLOKAD[a] .. ".");
	elseif (t == E.BLOK_CIKTI) then return Uyari(U(b) .. " has left " .. BLOKAD[a] .. ".");
	elseif (t == E.BLOK_VAZGEC) then return U(b) .. " changes its mind and stays in " .. BLOKAD[a] .. ".";
	elseif (t == E.NATO_ZIRVE) then return "NATO summit: " .. (a >= 65 and "the allies stand together" or a >= 45 and "polite words, open quarrels" or "the alliance is falling apart") .. " (cohesion " .. a .. ").";
	elseif (t == E.AB_SECIM) then return "European elections: the far right wins " .. a .. " of " .. D26.SANDALYE .. " seats, " .. b .. " before.";
	elseif (t == E.AB_BASVURU) then return U(a) .. (b == 1 and " asks to join the European Union." or " withdraws its application to the European Union.");
	elseif (t == E.MADDE5_SOR) then return a == ben and Uyari("Article 5: the allies ask you to stand against " .. U(b) .. ". Answer on the Blocs page within two months.") or nil;
	elseif (t == E.MADDE5_SESSIZ) then return c == 1 and U(a) .. " honours Article 5 and goes to war with " .. U(b) .. "." or Uyari(U(a) .. " does not honour Article 5 against " .. U(b) .. ".");
	elseif (t == E.OPEC_KARAR) then return "OPEC+ " .. (a < b and "cuts output" or "pumps more") .. ": quota " .. string.format("%+d%%", a) .. ".";
	elseif (t == E.OPEC_SAVAS) then return Uyari(U(a) .. " is tired of cheats and opens the taps. Price war in OPEC+.");
	elseif (t == E.OPEC_HILE) then return U(a) .. " is caught pumping above its OPEC+ quota.";
	elseif (t == E.MAYIN) then return Uyari(U(a) .. " lays mines in the Strait of Hormuz. Tankers turn back.");
	elseif (t == E.TARAMA) then return U(a) .. " sweeps mines in the Strait of Hormuz" .. (b == 0 and ". The lane is clear." or ".");
	elseif (t == E.REZERV) then return U(a) .. " leads a release of strategic oil reserves. " .. b .. "% are left.";
	elseif (t == E.TASFIYE) then if (c == 1 and (a == ben or (D26.S.p[a].ag[ben] or 0) >= 25)) then return "Purge in " .. U(a) .. ": the group \"" .. D26.Odaklar(a)[b][1] .. "\" loses its posts."; end return a == ben and Uyari("The purge fails. The group \"" .. D26.Odaklar(a)[b][1] .. "\" closes ranks.") or nil;
	elseif (t == E.MUHTIRA) then return Uyari("Memorandum in " .. U(a) .. ", signed by the group \"" .. D26.Odaklar(a)[b][1] .. "\". " .. (c == 2 and "The government resigns." or c == 1 and "The government falls in line." or "The government calls the bluff."));
	elseif (t == E.ORGUT_AYAKLANMA) then
		local h = D26.OrgutEvi(a);
		if (c == 3) then return Uyari("Civil war in " .. (h and U(h) or "Libya") .. ": " .. U(b) .. " marches on the capital.");
		elseif (c == 4) then return "The civil war in " .. (h and U(h) or "Libya") .. " ends in a truce."; end
		if (c == 2) then return Uyari(OrgAd(a) .. " storm the ministries" .. (h and " of " .. U(h) or "") .. " and install their own government."); end
		return Uyari("Uprising: " .. OrgAd(a) .. (c == 1 and " take a city" .. (b >= 0 and " for " .. U(b) or "") or " fight the army inside a city") .. (h and ", " .. U(h) or "") .. ".");
	elseif (t == E.SUREC) then local h = D26.OrgutEvi(a); return (b == 2 and Iyi("The " .. OrgAd(a) .. " lays down its arms and dissolves itself.") or b == 1 and "Peace talks with the " .. OrgAd(a) .. " begin" .. (h and " in " .. U(h) or "") .. "." or Uyari("The peace process with the " .. OrgAd(a) .. " collapses."));
	elseif (t == E.SAG_IKTIDAR) then return Uyari("The far right enters government in " .. U(a) .. ": " .. D26.Asiri(a)[4] .. ".");
	elseif (t == E.IMAM) then
		return b == 1 and "A court frees Ekrem Imamoglu. The squares of " .. U(a) .. " fill up." or b == 2 and Iyi("Ekrem Imamoglu comes to power in " .. U(a) .. ". Brussels and the markets applaud.") or b == 3 and "The state lets Ekrem Imamoglu out of prison." or b == 4 and Uyari("Ekrem Imamoglu is arrested again.") or "Ekrem Imamoglu loses power at the ballot box.";
	elseif (t == E.KLIK) then return Uyari("Coup in " .. U(a) .. ": cliques inside the state, led by the group \"" .. D26.Odaklar(a)[b][1] .. "\", overthrow Imamoglu.");
	elseif (t == E.CAATSA) then return b == 1 and Uyari("Washington puts CAATSA sanctions on " .. U(a) .. ".") or "Washington lifts the CAATSA sanctions on " .. U(a) .. ".";
	elseif (t == E.PALANTIR) then return b == 1 and "Washington gives " .. U(a) .. " access to the Palantir command platform." or "Washington cuts " .. U(a) .. " off from Palantir.";
	elseif (t == E.PASIFIK) then return "Washington " .. (c == 1 and "sends more of its fleet to the Pacific." or "pulls forces out of the Pacific.");
	elseif (t == E.TAYVAN) then return Uyari("Crisis in the Taiwan Strait. Advanced chips stop flowing, trade and growth suffer everywhere.");
	elseif (t == E.UKR_YARDIM) then return U(a) .. (b == 1 and " sends more money and weapons to Ukraine." or " cuts its aid to Ukraine.");
	elseif (t == E.UKR_ASKER) then return Uyari(U(a) .. " sends troops to Ukraine. Moscow speaks of a red line.");
	elseif (t == E.UKR_DONMA) then return b == 3 and Iyi("The guns fall silent in Ukraine. The front line is frozen where it stands.") or b == 4 and Uyari("The truce in Ukraine breaks down. The war is back.") or U(a) .. " offers to freeze the war in Ukraine along the front line.";
	elseif (t == E.HIBRIT) then return Uyari("Sabotage, cut cables and drones over airports in " .. U(a) .. ". Fingers point at Moscow.");
	elseif (t == E.DUNYA) then return DUNYA[a](b, c);
	elseif (t == E.BOGAZ) then
		return b == 1 and U(a) .. " applies the Montreux rules to the letter: Black Sea fleets may pass, others in small numbers and for a month." or b == 2 and U(a) .. " asks every outside navy to stay out of the Black Sea."
			or b == 3 and Uyari(U(a) .. " tears up the Montreux Convention and opens the Bosporus to friendly fleets.") or Uyari(U(a) .. " tears up the Montreux Convention and closes the Bosporus to Russia.");
	elseif (t == E.BOGAZRICA) then
		if (c == 2) then return b == ben and Uyari(U(a) .. " asks you for a decision on the Bosporus: " .. BOGAZISTEK(a) .. ". See the Straits page.") or a == ben and "You put your request on the Bosporus to " .. U(b) .. "." or nil; end
		return (a == ben or b == ben) and U(b) .. (c == 1 and " does what " .. U(a) .. " asked for on the Bosporus." or c == 3 and " leaves the request of " .. U(a) .. " on the Bosporus without an answer." or " turns down the request of " .. U(a) .. " on the Bosporus.") or nil;
	elseif (t == E.GEMI) then
		if (a ~= ben and b ~= ben) then return nil; end
		local kac = c == 1 and "A warship" or c .. " warships";
		if (b == 100) then return kac .. " of yours must leave the Black Sea: outside navies may stay one month."; end
		return b == ben and kac .. " of " .. U(a) .. (c == 1 and " is" or " are") .. " escorted out of your waters." or kac .. " of yours" .. (c == 1 and " is" or " are") .. " escorted out of the waters of " .. U(b) .. ". Passage is free, parking is not.";
	elseif (t == E.KUPA) then return D26.KUPA[a] .. ": " .. TakimAdi(b) .. " beat " .. TakimAdi(c) .. " in the final.";
	elseif (t == E.SOSYAL) then return b == 2 and Uyari(U(a) .. " blocks Instagram, X, YouTube and TikTok.") or c == 2 and U(a) .. " unblocks the social platforms." or (a == ben) and (b == 1 and "New rules for the social platforms take effect." or "The rules for the social platforms are lifted.") or nil;
	elseif (t == E.SIPARIS) then return (a == ben or c == ben) and U(a) .. " orders from " .. D26.SIRKET[b].ad .. ". Delivery in three months." or nil;
	elseif (t == E.TESLIM) then return a == ben and (c == 0 and Uyari(D26.SIRKET[b].ad .. " cannot deliver: its government has stopped the export. Half of the price is back.") or "Delivery from " .. D26.SIRKET[b].ad .. ": " .. c .. " new units in your cities.") or nil;
	elseif (t == E.IHRACAT) then
		if (c > 10) then return U(a) .. " changes its arms export policy: " .. IHRACATAD[c - 10] .. "."; end
		return (a == ben or D26.SIRKET_EV[D26.kod[ben]] == b) and (c == 0 and Uyari("No more spare parts and updates from " .. D26.SIRKET[b].ad .. " for " .. U(a) .. ". Its drones lose a quarter of their strength.") or "Spare parts from " .. D26.SIRKET[b].ad .. " reach " .. U(a) .. " again.") or nil;
	elseif (t == E.LAB) then return (a == ben or D26.kod[a] == "USA") and U(a) .. (b == 1 and " orders its AI laboratories to serve the military without conditions." or b == 2 and " lets its AI laboratories set limits on what their models may do." or " leaves its AI laboratories to the market.") or nil;
	elseif (t == E.LABKAZA) then return Uyari("An AI targeting system of " .. U(a) .. " picks the wrong building. Dozens of civilians are dead, and no officer had checked the order.");
	elseif (t == E.EVSAHIBI and b ~= 4 and b ~= 0) then
		return b == 1 and U(a) .. " hosts " .. D26.ETKINLIK[c] .. ". Full hotels, good pictures." or b == 2 and a == ben and Uyari("Fireworks over the stadium, empty shelves in the markets. The crowd whistles at the government box.") or b == 3 and Uyari("The war costs " .. U(a) .. " its great event: it moves to another country.") or nil; end
	-- Orgut olaylari: ev sahibi, destekleyen ve vuran bilir
	if (t == E.ORGUT_SALDIRI) then
		local h = D26.OrgutEvi(a);
		if (h ~= ben and not D26.W.org[a].d[ben]) then return nil; end
		local s = h and Players[h]:GetCityByID(b);
		return Uyari(OrgAd(a) .. " attack" .. (s and " near " .. s:GetName() or "") .. ".");
	elseif (t == E.ORGUT_VURUS) then return (a == ben or D26.OrgutEvi(b) == ben) and U(a) .. " strikes the " .. OrgAd(b) .. ": strength -" .. c .. "." or nil;
	elseif (t == E.CIN) then return (a == ben or D26.kod[ben] == "USA") and U(a) .. (b == 1 and " takes a loan from China." or b == 2 and " buys Chinese fighters and air defences." or " steps back from China.") or nil; end
	if (a ~= ben) then return nil; end
	if (t == E.PROGRAM_GIZLI) then return b == 1 and "The secret nuclear programme begins." or "The nuclear programme is shut down before anybody noticed.";
	elseif (t == E.OLU_EL_KURULDU) then return Iyi("Your second strike force is complete. Dead Hand is on.");
	elseif (t == E.ODAK_DESTEK) then return "You put your weight behind the group \"" .. D26.Odaklar(a)[b][1] .. "\".";
	elseif (t == E.SECIM_BUTCE) then return Uyari("An election is near and the government opens the purse. Nobody asked you.");
	elseif (t == E.ORGUT_DESTEK) then return "Money and weapons reach the " .. OrgAd(b) .. ". What they do with them is up to them.";
	elseif (t == E.SAG_DESTEK) then return "Quiet money reaches the far right in " .. U(b) .. ".";
	elseif (t == E.OZERK) then return b == 1 and "You take a step away from your patron. Autonomy grows, and so does the bill." or "You mend fences with your patron.";
	elseif (t == E.EKMEK) then return "Wages and pensions go up. Social peace +" .. b .. " for six months, and prices will follow.";
	elseif (t == E.EVSAHIBI) then return b == 4 and "New training grounds, better coaches: the national team gets stronger." or "The country wins the right to host a great event in six months.";
	elseif (t == E.TAKIM) then return c == 1 and Iyi("Champions! Your national team wins the " .. D26.KUPA[b] .. ". The whole country is in the streets.") or c == 2 and "Your national team loses the final of the " .. D26.KUPA[b] .. " and comes home as heroes." or c <= 4 and "Your national team reaches the semi-finals of the " .. D26.KUPA[b] .. "." or c <= 8 and "Your national team is out in the quarter-finals of the " .. D26.KUPA[b] .. "." or "Your national team goes home early from the " .. D26.KUPA[b] .. ".";
	elseif (t == E.HUZUR) then return b == 0 and Uyari("People can no longer make ends meet. The economy costs you a good part of your social peace.") or "The worst of the hardship is over. Social peace recovers.";
	elseif (t == E.HAT) then return b == 0 and "Work on your own drone line begins. It takes a year." or Iyi("Your own drone line is running. No foreign capital can stop it."); end
	return nil;
end

---------------------------------------------------------------------
-- Nukleer
---------------------------------------------------------------------
local SINIFAD = { uzun = "Intercontinental", orta = "Medium range", kisa = "Short range" };
local function Bilinir(ben, i) local w = D26.W.p[i]; return i == ben or w.nk >= 100 or w.ny == 1 or (D26.S.p[i].ag[ben] or 0) >= 50; end
local function Baskent(i) local c = Players[i]:GetCapitalCity(); return c and c:GetX(), c and c:GetY(); end
local function Vurabilir(a, h)						-- a'nin elindeki basliklardan biri h'nin baskentine yetisir mi: sinif adi
	local n = D26.Cephane(a); local x, y = Baskent(h);
	if (not x) then return nil; end
	for k = 3, 1, -1 do local s = D26.SINIF[k]; if (n[s] > 0 and D26.Ulasir(a, s, x, y)) then return s; end end
	return nil;
end
-- Bugunku bes nukleer gucun elinde gercekte ne var
local ELINDE = {
	USA = "Missiles in silos and on submarines reach the whole world. B61 bombs wait for a war in Europe. Nothing in between.",
	RUS = "All three classes: silos, trucks and submarines for the world, Oreshnik for Europe, Iskander for the front.",
	GBR = "Everything is at sea: Trident II on four submarines, always one on patrol. No medium range, no short range.",
	FRA = "M51.3 on four submarines for the world, ASMPA-R under the wings of the Rafale as a last warning. No medium range.",
	ISR = "Never officially admitted. Jericho III covers Europe and the Middle East as far as Moscow. It does not reach America.",
};
local function Nukleer(ben, i)
	local W, w = D26.W, D26.W.p[i];
	local n, top = D26.Cephane(i);
	local r = { satir = {}, dugme = {}, alt = "Who can strike whom, and what happens the morning after.[NEWLINE]Launch missiles from the map as usual. Ranges are real distances." };
	local bomba = w.nk >= 100;
	r.baslik = "Arsenal"; r.durum = bomba and (top .. (top == 1 and " warhead group" or " warhead groups")) or Bilinir(ben, i) and w.np == 1 and Uyari("Nuclear programme") or "No nuclear weapons";
	for _, s in ipairs(D26.SINIF) do
		local f = D26.Fuze(i, s);
		if (bomba and f and (s ~= "kisa" or n[s] > 0 or i == ben)) then r.satir[#r.satir + 1] = { SINIFAD[s] .. ": " .. f[4], math.min(100, 5 + Bol(95 * f[3], 13000)), n[s] .. "  |  " .. Bin(f[3]) .. " km", "Range " .. Bin(f[3]) .. " km, " .. f[2] .. " tiles on this map. Measured from the city that holds the missile." }; end
	end
	if (not bomba) then
		if (Bilinir(ben, i)) then r.satir[#r.satir + 1] = { "Road to the bomb", w.nk, w.nk .. "%", "At 100% the country tests its first weapon. " .. (w.np == 1 and "Progress " .. D26.ProgramHizi(i) .. " points a month." or "The programme stands still.") };
		else r.satir[#r.satir + 1] = { "Road to the bomb", 1, "unknown", "Exposed programmes are public. A network of Officers in the country shows the secret ones." }; end
	end
	if (bomba and (i == ben or w.nd >= 100)) then r.satir[#r.satir + 1] = { "Second strike", w.nd, w.nd >= 100 and "Dead Hand on" or w.nd .. "%", "Submarines, silos and an automatic order. When it is complete, killing the leadership does not save the attacker." }; end
	local l, m, v = {}, {}, {};
	for j = 0, BUYUK - 1 do if (j ~= i and W.p[j] and D26.Ayakta(j)) then
		if (bomba and top > 0) then v[#v + 1] = j; if (Vurabilir(i, j)) then l[#l + 1] = j; end end
		if (W.p[j].nk >= 100 and Vurabilir(j, i)) then m[#m + 1] = j; end
	end end
	if (bomba and top > 0) then r.satir[#r.satir + 1] = { "Capitals in range", Bol(100 * #l, math.max(1, #v)), #l .. " of " .. #v, "In range: " .. (#l > 0 and Liste(l) or "none") .. "." }; end
	r.satir[#r.satir + 1] = { "Within the range of", math.min(100, #m * 14), #m == 0 and "nobody" or #m == 1 and Liste(m) or #m .. " countries", #m > 0 and "Can hit " .. UlkeAdi(i) .. ": " .. Liste(m) .. "." or "No nuclear power can reach this capital today." };
	if (i ~= ben and (bomba or D26.NukleerMi(ben))) then
		local d = D26.Denge(ben, i); local tam = W.p[ben].nd >= 100 and w.nd >= 100;
		r.satir[#r.satir + 1] = { "Balance with you", d == 3 and 100 or d == 2 and 66 or d == 1 and 33 or 1, d == 3 and (tam and "mutual ruin" or "both reach") or d == 2 and "only you reach" or d == 1 and "only they reach" or "out of reach",
			d == 3 and (tam and "Mutually assured destruction: whoever fires first dies second." or "Both sides can hit the other, but one of them has no finished second strike. A first blow could still disarm it.")
			or d == 2 and "Your missiles reach " .. UlkeAdi(i) .. ". Nothing it owns reaches you, so Dead Hand cannot answer you either." or d == 1 and "Its missiles reach you. Nothing you own reaches it." or "Neither arsenal reaches the other side." };
	elseif (i == ben and bomba) then
		local k = {}; for j = 0, BUYUK - 1 do if (j ~= i and W.p[j] and D26.Ayakta(j) and W.p[j].nk >= 100 and W.p[j].nd >= 100 and w.nd >= 100 and D26.Denge(i, j) == 3) then k[#k + 1] = j; end end
		r.satir[#r.satir + 1] = { "Mutual destruction", math.min(100, #k * 25), #k == 0 and "nobody" or #k == 1 and Liste(k) or #k .. " countries", #k > 0 and "Whoever fires first dies second: " .. Liste(k) .. "." or "No other power shares a full balance of terror with you." };
	end
	r.yazi = bomba and ELINDE[D26.kod[i]] or bomba and "Intercontinental missiles reach almost any capital. Medium range missiles cover their own region. Short range weapons belong to the battlefield."
		or (w.np == 1 and i == ben) and "It costs " .. D26.ProgramGideri(i) .. " [ICON_GOLD] a month. Each month it can be uncovered with a chance of " .. (w.ny == 1 and "100%: it already is" or D26.IfsaSansi(i) .. "%") .. "."
		or "A programme takes years, costs gold every month and can be uncovered. If one country gets the bomb, its rivals start to want one too.";
	if (i ~= ben) then
		r.baslik2 = "Your options"; local ag = D26.S.p[i].ag[ben] or 0;
		if (bomba) then r.yazi2 = D26.Denge(ben, i) == 2 and "Nothing in this arsenal reaches you. If you strike first, there is no answer to your cities, only the anger of the whole world." or w.nd >= 100 and "Dead Hand is always on: destroy the capital or three cities, and everything that can reach the attacker flies back without asking anybody." or "Its second strike force is not finished. A first strike could still disarm it.";
		else r.yazi2 = (w.np == 1 and Bilinir(ben, i)) and (ag >= D26.SABOTAJ_AG and "Your agents can reach the laboratories. Chance of success about " .. D26.SabotajSansi(ben, i) .. "%." or "Sabotage needs at least Cells (" .. D26.SABOTAJ_AG .. ") in the country.") or "Nothing here calls for action."; end
		if (not bomba and w.np == 1 and Bilinir(ben, i)) then r.dugme[1] = { "Sabotage the programme", "Explosions, accidents, viruses in the control system. Success throws the programme back by a year or so. Traces may lead to you.", K("SABOTAJ", i + 1) }; end
		return r;
	end
	if (w.nm > 0 and w.nv >= 0) then
		r.baslik2 = Uyari("You were struck by " .. UlkeAdi(w.nv)); r.durum2 = Ay(w.nm) .. " to answer";
		r.yazi2 = "Cities hit: " .. w.ns .. ". The decision is yours alone. Massive retaliation empties the arsenal and starts with their capital. A proportional answer hits one city more than you lost and spares the capital.";
		r.dugme = { { "Massive retaliation", "Everything that can reach them, capital first. Expect Dead Hand on the other side.", K("CEVAP", 1), true }, { "Proportional answer", "One city more than you lost, the capital spared. It leaves a way back.", K("CEVAP", 2), true }, { "No retaliation", "You do not press the button. Your people respect it, your enemies take note.", K("CEVAP", 3), true } };
	elseif (bomba) then
		r.baslik2 = "Dead Hand"; r.durum2 = w.nd >= 100 and Iyi("On") or "Under construction";
		r.yazi2 = "If your capital or three of your cities are destroyed, every missile that can reach the attacker launches on its own. After a smaller strike the answer is yours to give." .. (w.nd < 100 and " It works only when the second strike force is complete." or "");
		if (w.nd < 100) then r.dugme[1] = { "Build the second strike", "Submarines and silos: +20% for each order.", K("NKARSI") }; end
	else
		local hami = D26.Hami(i);
		r.baslik2 = "The decision"; r.durum2 = w.np == 1 and "Programme running" or "";
		r.yazi2 = w.np == 1 and "Once uncovered, expect sanctions, an angry patron and saboteurs. With the bomb, nobody dares to invade you." or D26.ProgramAcik(i) and "The road is open. Washington will punish an ally who takes it, Israel will try to stop an enemy who does." or "You live under the American umbrella. Raise your autonomy to 50 first (Power, Great powers).";
		r.dugme[1] = { w.np == 1 and "Shut the programme down" or "Start a secret programme", w.np == 1 and "Stop paying. An exposed programme that ends calms your patron." or "Costs " .. D26.ProgramGideri(i) .. " [ICON_GOLD] every month until the first test.", K("NPROG"), true };
	end
	return r;
end

---------------------------------------------------------------------
-- Bloklar
---------------------------------------------------------------------
local function Uyelik(b, i, ad)
	local W = D26.W;
	if (D26.Uye(b, i)) then return W.ayr[b][i] and Uyari("Member of " .. ad .. ". Leaves in " .. Ay(W.ayr[b][i]) .. ".") or "Member of " .. ad .. "."; end
	return "Not a member of " .. ad .. ".";
end
local OYAD = { [1] = "for", [0] = "abstains", [-1] = "against" };
local function Masada(b, bn, ben, i, r)					-- masadaki onerge: kim ne diyor
	local o = D26.W.on[b];
	if (not o) then return false; end
	local s = D26.Sayim(b, o);
	r.baslik2 = "On the table: " .. OnergeAdi(bn, o.tip, o.hedef); r.durum2 = "Vote in " .. Ay(o.ay);
	r.yazi2 = "For " .. s.evet .. ", abstaining " .. s.cek .. ", against " .. s.hayir .. (#s.ret > 0 and ": " .. Liste(s.ret, 4) or "") .. ". " .. (D26.OybirligiMi(b, o.tip) and "One veto is enough to stop it." or "It needs 55% of the members and 65% of the people.")
		.. ((b == "AB" and o.tip >= 2 and o.tip <= 4) and " Parliament: " .. D26.MeclisOyu(o.tip) .. " of " .. D26.SANDALYE .. " in favour." or "")
		.. (D26.Uye(b, ben) and " Your vote: " .. (o.oy[ben] and OYAD[o.oy[ben]] or b == "NATO" and "silence counts as consent" or "silence counts as abstention") .. "." or "");
	if (D26.Uye(b, i) and i ~= ben) then r.alt = r.alt .. "[NEWLINE]On the current motion: " .. OYAD[o.oy[i] or (Players[i]:IsHuman() and 0 or D26.Egilim(b, o, i))] .. "."; end
	local f = b == "NATO" and "NOY" or "AOY";
	if (D26.Uye(b, ben)) then
		r.dugme[#r.dugme + 1] = { "Vote in favour", "Your vote counts on the day of the decision. You can change it until then.", K(f, 1) };
		r.dugme[#r.dugme + 1] = { "Vote against", D26.OybirligiMi(b, o.tip) and "Your veto alone stops the motion." or "Your vote against it.", K(f, 2) };
	end
	return true;
end
local function Adaylar(r, l, sec, f)					-- aday satirlari: isteyenler once, en cok dort
	local a = {};
	for tur = 1, 2 do for n, k in ipairs(l) do local h = D26.no[k]; if (h and Players[h]:IsAlive()) then local ist = f(h); if ((ist and 1 or 2) == tur and #a < 4) then a[#a + 1] = { n, h, ist }; end end end end
	local secili = a[1];
	for _, x in ipairs(a) do if (x[1] == sec) then secili = x; end end
	return a, secili;
end
local function Nato(ben, i, sec)
	local W, abd = D26.W, D26.Kisi("USA");
	local r = { satir = {}, dugme = {}, alt = Uyelik("NATO", i, "NATO") };
	r.baslik = "NATO"; r.durum = #D26.UyeListesi("NATO") .. " members on this map";
	r.yazi = "Every decision needs all allies. The summit meets each July. Article 5 is a promise, and each capital decides whether to keep it.";
	local n, t = 0, 0;
	for _, j in ipairs(D26.UyeListesi("NATO")) do if (j < BUYUK and j ~= abd) then n, t = n + 1, t + D26.Madde5Katilim(j); end end
	r.satir[1] = { "Cohesion", W.nb, W.nb .. "%", "Governments friendly to Moscow, exits, vetoes and broken promises weaken it. Pressure from Russia and shared spending strengthen it." };
	r.satir[2] = { "Article 5: Washington", (abd and D26.Uye("NATO", abd)) and D26.Madde5Katilim(abd) or 1, (abd and D26.Uye("NATO", abd)) and D26.Madde5Katilim(abd) .. "%" or Uyari("out"), "The chance that the United States goes to war for an ally. It depends on who governs in Washington." };
	r.satir[3] = { "Article 5: other allies", n > 0 and Bol(t, n) or 1, n > 0 and Bol(t, n) .. "%" or "none", "The average chance that an ally answers the call." };
	r.satir[4] = { "Tension with Russia", W.tir, Renk(W.tir .. "%", false, W.tir >= 65), "Grows with aid, soldiers in Ukraine and NATO moving east. High tension brings sabotage in Europe." };
	local a, s = Adaylar(r, D26.ADAY.NATO, sec, D26.NatoIster);
	for _, x in ipairs(a) do
		local uye = D26.Uye("NATO", x[2]);
		r.satir[#r.satir + 1] = { UlkeAdi(x[2]), nil, uye and Iyi("member") or x[3] and "wants to join" or Players[x[2]]:IsHuman() and "decides for itself" or "not interested", "Select to invite. All members must agree, and nobody wants to import a war.", sec = x[1], secili = s and x[1] == s[1] };
	end
	local w = D26.W.p[ben];
	if (w.m5 > 0 and w.mb >= 0) then r.dugme[1] = { "Honour Article 5: war with " .. UcAdi(D26.kod[w.mb]), "The allies are waiting. " .. Ay(w.m5) .. " left. Silence breaks the alliance.", K("MADDE5"), true }; end
	if (not Masada("NATO", 1, ben, i, r)) then
		r.baslik2 = "No motion on the table"; r.yazi2 = D26.Uye("NATO", ben) and "Members can propose higher spending, common weapons for Ukraine or a new member. " .. (W.nh > 0 and "The spending drive runs for " .. Ay(W.nh) .. " more: +15% on building armies." or "") or "Only members can put motions to the vote. Countries that want to join apply and wait for every single ally.";
		if (D26.Uye("NATO", ben)) then
			r.dugme[#r.dugme + 1] = { "Propose higher spending", "Two years of rearmament: +15% production of military units in every member, a little less growth.", K("NONERGE", 1) };
			r.dugme[#r.dugme + 1] = { "Propose arms for Ukraine", "A common package: much more aid, two units for Kyiv, more tension with Moscow.", K("NONERGE", 2) };
			if (s) then r.dugme[#r.dugme + 1] = { "Invite " .. UcAdi(D26.kod[s[2]]), "Opens a vote. The country must want it and every member must agree.", K("NDAVET", s[1]) }; end
		end
	end
	if (D26.Uye("NATO", ben)) then r.dugme[#r.dugme + 1] = { W.ayr.NATO[ben] and "Stay in NATO after all" or "Leave NATO", W.ayr.NATO[ben] and "Withdraw the notice." or "Notice of twelve months, as in Article 13. No protection afterwards, and the alliance is shaken.", K("NUYE"), not W.ayr.NATO[ben] };
	elseif (D26.DunyaOlur(ben, "NUYE")) then r.dugme[#r.dugme + 1] = { "Apply for membership", "Opens a vote. Every ally must agree.", K("NUYE") }; end
	return r;
end
local function Avrupa(ben, i, sec)
	local W, w, rus = D26.W, D26.W.p[i], D26.Kisi("RUS");
	local r = { satir = {}, dugme = {}, alt = Uyelik("AB", i, "the European Union") };
	if (not D26.Uye("AB", i)) then if (w.ab < 0) then r.alt = Uyari("Outside the Union. The shock of leaving lasts " .. Ay(-w.ab) .. " more."); elseif (w.ai == 1) then r.alt = "Candidate. Accession talks: " .. w.ab .. "% (" .. string.format("%+d", D26.AbHizi(i)) .. " every three months)."; end end
	r.baslik = "European Union"; r.durum = #D26.UyeListesi("AB") .. " members on this map";
	r.yazi = "Governments vote in the Council, the Parliament has its say on money and new members. Sanctions need every member and last six months at a time.";
	r.satir[1] = { "Parliament: centre", Bol(100 * W.pm, D26.SANDALYE), W.pm .. " seats", "Conservatives, social democrats, liberals and greens. The next election is in June 2029, then every five years." };
	r.satir[2] = { "Parliament: far right", Bol(100 * W.ps, D26.SANDALYE), W.ps .. " seats", "Votes against enlargement, joint debt and most of what Brussels wants." };
	r.satir[3] = { "Sanctions on Russia", nil, (rus and D26.BirlikYaptirimi(rus)) and "in force" or "lifted", "Renewed every six months by unanimous vote. One government friendly to Moscow is enough to end them." };
	r.satir[4] = { "Defence fund and joint debt", nil, (W.es > 0 and "fund " .. W.es or "no fund") .. " / " .. (W.eb > 0 and "debt " .. W.eb or "no debt"), "Months left. The fund: +15% on building armies in every member. Joint debt: lower interest and more growth for all." };
	local a, s = Adaylar(r, D26.ADAY.AB, sec, function(h) return not D26.Uye("AB", h) and (h >= BUYUK or W.p[h].ai == 1); end);
	for _, x in ipairs(a) do
		local h = x[2]; local y = D26.AbYolu(h);
		r.satir[#r.satir + 1] = { UlkeAdi(h), y, D26.Uye("AB", h) and Iyi("member") or x[3] and y .. "%" or "not applying", "Accession talks. At 100% the members vote. Strong institutions and legitimacy speed them up.", sec = x[1], secili = s and x[1] == s[1] };
	end
	if (not Masada("AB", 2, ben, i, r)) then
		r.baslik2 = "No motion on the table"; r.yazi2 = D26.Uye("AB", ben) and "Members can propose a defence fund, joint debt or a new member. An embargo ordered on the Trade page becomes a proposal for common sanctions." or "Only members can put motions to the vote.";
		if (D26.Uye("AB", ben)) then
			r.dugme[#r.dugme + 1] = { "Propose a defence fund", "Two years: +15% production of military units in every member.", K("AONERGE", 1) };
			r.dugme[#r.dugme + 1] = { "Propose joint debt", "Two years of common borrowing: risk premiums fall, growth rises. The north does not like it.", K("AONERGE", 2) };
			if (s) then r.dugme[#r.dugme + 1] = { "Admit " .. UcAdi(D26.kod[s[2]]), "Opens a vote once the talks are at 100%.", K("AKABUL", s[1]) }; end
		end
	end
	if (D26.Uye("AB", ben)) then r.dugme[#r.dugme + 1] = { W.ayr.AB[ben] and "Stay in the Union after all" or "Leave the Union", W.ayr.AB[ben] and "Withdraw the notice." or "Two years of notice, then three years of lost trade, weaker growth and dearer credit. Euro members leave the euro as well.", K("AUYE"), not W.ayr.AB[ben] };
	elseif (D26.DunyaOlur(ben, "AUYE")) then r.dugme[#r.dugme + 1] = { w.ai == 1 and i == ben and "Withdraw the application" or D26.W.p[ben].ai == 1 and "Withdraw the application" or "Apply for membership", "Talks move with your institutions, your legitimacy and your distance from Beijing.", K("AUYE") }; end
	return r;
end
local KOTA = { "wants to cut", "wants to hold", "wants to pump more" };
local function Opec(ben, i)
	local W, E = D26.W, D26.E;
	local hur = D26.BogazAcikligi("HUR");
	local r = { satir = {}, dugme = {}, alt = Uyelik("OPEC", i, "OPEC+") };
	if (D26.Uye("OPEC", i)) then r.alt = r.alt .. (D26.kod[i] == "IRN" and "[NEWLINE]Exempt from quotas because of the sanctions." or "[NEWLINE]At the next meeting it " .. KOTA[D26.KotaEgilimi(i)] .. "."); end
	r.baslik = "OPEC+ and the oil market"; r.durum = "Oil " .. Renk(Bol(E.petrol, 10), false, E.petrol >= 1300) .. " (2026 = 100)";
	r.yazi = "The members set quotas every three months. When Hormuz closes, oil, freight and insurance rise together, and every importer pays with inflation.";
	r.satir[1] = { "Oil price", math.min(100, Bol(E.petrol, 25)), tostring(Bol(E.petrol, 10)), "End of 2026 = 100. Moves with quotas, shale, wars, embargoes and the straits." };
	r.satir[2] = { "OPEC+ quota", math.min(100, 50 + 2 * W.ok), W.fs > 0 and Uyari("price war") or string.format("%+d%%", W.ok), "Compared with the end of 2026." };
	r.satir[3] = { "Output of the others", math.max(1, 5 * (W.sh - 85)), W.sh .. "", "American shale, Brazil, Norway. It follows the price slowly. End of 2026 = 100." };
	r.satir[4] = { "Strait of Hormuz", hur, Renk(hur .. "% open", hur >= 90, hur < 50), "A fifth of the world's oil passes here. War with Iran, war in the Gulf and mines close it." };
	r.satir[5] = { "Mines in the strait", W.mn, W.mn == 0 and "none" or Uyari(W.mn .. "%"), "Iran can lay them, navies can sweep them. They also drift away slowly." };
	r.satir[6] = { "Freight and insurance", math.min(100, Bol(W.nv, 30)), tostring(Bol(W.nv, 10)), "End of 2026 = 100. It feeds into prices everywhere." };
	r.satir[7] = { "Strategic reserves", W.st, W.rs > 0 and "open, " .. Ay(W.rs) or W.st .. "%", "Importers can release them for three months to calm the market. They refill only when oil is cheap." };
	r.satir[8] = { "World inflation", math.min(100, Bol(W.en, 12)), string.format("%.1f%%", W.en / 100), "Average of the countries in this game, weighted by the size of the economy." };
	local hile, uye = {}, {};
	for _, j in ipairs(D26.UyeListesi("OPEC")) do uye[#uye + 1] = j; if (j < BUYUK and W.p[j].oh == 1 and (j == ben or D26.kod[j] == "IRQ" or (D26.S.p[j].ag[ben] or 0) >= 25)) then hile[#hile + 1] = j; end end
	r.baslik2 = "The cartel"; r.durum2 = "Next meeting in " .. Ay(3 - D26.S.tur % 3);
	r.yazi2 = "Members: " .. Liste(uye) .. "." .. (#hile > 0 and " Known to cheat: " .. Liste(hile) .. "." or "") .. " When too many cheat, Riyadh floods the market.";
	if (D26.Uye("OPEC", ben)) then
		if (D26.kod[ben] ~= "IRN") then for n, x in ipairs({ { "Ask for a cut", "Less oil, higher prices, if the others agree." }, { "Hold the quota", "Leave output where it is." }, { "Ask for more output", "Lower prices, larger share." } }) do r.dugme[n] = { x[1], x[2] .. " Saudi Arabia and Russia weigh three times as much as the others.", K("KOTA", n) }; end end
		r.dugme[#r.dugme + 1] = { W.p[ben].oh == 1 and "Keep to the quota" or "Cheat on the quota", W.p[ben].oh == 1 and "Stop pumping above the quota." or "Pump a tenth more than agreed. It brings money and may be noticed.", K("OHILE") };
	end
	if (D26.DunyaOlur(ben, "OUYE")) then r.dugme[#r.dugme + 1] = { D26.Uye("OPEC", ben) and "Leave OPEC+" or "Join OPEC+", D26.Uye("OPEC", ben) and "At once, as the Emirates did in May 2026." or "Take a seat at the table and a quota.", K("OUYE"), D26.Uye("OPEC", ben) }; end
	if (D26.kod[ben] == "IRN") then r.dugme[#r.dugme + 1] = { "Mine the Strait of Hormuz", "Closes much of the strait for a year unless somebody sweeps it. The whole world pays, you as well.", K("MAYIN"), true }; elseif (D26_GUC[D26.kod[ben]] and D26.kod[ben] ~= "RUS") then r.dugme[#r.dugme + 1] = { "Sweep the mines", "Your navy clears a quarter of the strait.", K("TARAMA") }; end
	if (#r.dugme < 6 and not D26.Uye("OPEC", ben)) then r.dugme[#r.dugme + 1] = { "Release oil reserves", "With oil above 110: three months of extra supply for the whole market. Costs a fifth of the stocks.", K("REZERV") }; end
	return r;
end
local DONAD = { [0] = "The guns are firing", "Moscow offers a freeze", "Kyiv offers a freeze", "Frozen" };
local function Ukrayna(ben, i)
	local W, rus, ukr = D26.W, D26.Kisi("RUS"), D26.Kisi("UKR");
	local r = { satir = {}, dugme = {}, alt = "Aid, soldiers and tension feed each other.[NEWLINE]Help keeps Kyiv standing and pushes Moscow to the edge." };
	r.baslik = "The war in Ukraine"; r.durum = (rus and ukr) and DONAD[W.don] or "Over";
	r.yazi = W.don == 3 and "The front line is frozen. Both sides rearm. If the aid dries up and Kyiv stays outside NATO, Moscow may try again." or "It can end in a freeze along the front line when both sides are tired enough. Every year of war makes that more likely.";
	r.satir[1] = { "Western aid", Bol(W.ua, 2), W.ua .. "%", "End of 2026 = 100. It pays for the Ukrainian army and its budget." };
	r.satir[2] = { "Tension with NATO", W.tir, Renk(W.tir .. "%", false, W.tir >= 65), "Above 65 sabotage begins in Europe." };
	if (ukr) then r.satir[3] = { "Kyiv holds", Bol(100 * Players[ukr]:GetNumCities(), math.max(1, W.p[ukr].sh)), Players[ukr]:GetNumCities() .. " of " .. W.p[ukr].sh .. " cities", "Cities held today, compared with January 2027." }; end
	if (rus and ukr) then
		r.satir[4] = { "Kyiv would accept a freeze", nil, D26.DondurmaIster(ukr) and Iyi("yes") or "not yet", "Lost cities, a deep crisis or missing aid bring it to the table." };
		r.satir[5] = { "Moscow would accept a freeze", nil, D26.DondurmaIster(rus) and Iyi("yes") or "not yet", "A deep crisis, lost cities or very strong aid for Kyiv bring it to the table." };
	end
	local v = {}; for k in pairs(D26.BAGISCI) do local j = D26.Kisi(k); if (j) then v[#v + 1] = j; end end table.sort(v);
	r.baslik2 = W.don == 1 and "Moscow's offer" or W.don == 2 and "Kyiv's offer" or "What you can do"; r.durum2 = (W.don == 1 or W.don == 2) and Ay(W.dt) .. " left" or "";
	r.yazi2 = "Main donors: " .. Liste(v) .. ". A freeze leaves each side with what it holds and lowers the tension.";
	if (D26.BAGISCI[D26.kod[ben]]) then
		r.dugme[1] = { "Send more aid", "+15% aid, a little more tension.", K("UKR", 1) };
		r.dugme[2] = { "Cut the aid", D26.kod[ben] == "USA" and "-25% aid. Without Washington Kyiv is soon short of everything." or "-15% aid.", K("UKR", 2) };
		r.dugme[3] = { "Send soldiers", "Two units under Ukrainian command. Tension rises by 12.", K("UKR", 3), true };
	end
	if (ben == rus or ben == ukr) then local m = (ben == rus and W.don == 2) or (ben == ukr and W.don == 1); r.dugme[#r.dugme + 1] = { m and "Accept the freeze" or "Offer a freeze", "The war stops along the present front line.", K("UKR", 4), true }; end
	return r;
end

---------------------------------------------------------------------
-- Guc
---------------------------------------------------------------------
local ODAKNOT = {
	Nationalists = "State first, Ankara first. At home in the police, the army and the south-east.", Islamists = "Brotherhoods, mosques and the ruling party's base. Look to the Arab world.", Kemalists = "Officers, judges and the old republic. Look to the West, distrust the brotherhoods.", Capital = "Big business in Istanbul. Wants calm markets, open doors and Europe.",
	Siloviki = "FSB, army and defence plants. They live from the siege.", Technocrats = "They keep the money flowing.", ["MAGA movement"] = "America First: tariffs, borders, no foreign wars, a deal with Moscow.", ["Security establishment"] = "Generals, spies and diplomats who still believe in the old order.", ["Silicon Valley"] = "Platforms, satellites, drones and Palantir. Its price is a free hand.",
	["Revolutionary Guards"] = "An army, a business empire and the real power.", Clergy = "They hold the keys to legitimacy.", Reformists = "They want the sanctions gone and the country open.", ["Religious right"] = "Settlements first, compromise never.",
};
local IMAMAD = { [0] = "in prison", "free", "in power", "overthrown" };
local function Odak(ben, i, sec)
	local W, w, u = D26.W, D26.W.p[i], D26.S.p[i];
	local ag, l, b = u.ag[ben] or 0, D26.Odaklar(i), D26.Baskin(i);
	local tr = D26.kod[i] == "TUR";
	if (sec == nil or (sec == 5 and not tr)) then sec = (i == ben and w.fd > 0) and w.fd or b; end
	local r = { satir = {}, dugme = {}, alt = "In power: " .. Taraf(i, u.iktidar) .. ".[NEWLINE]Strongest inside the state: " .. l[b][1] .. "." };
	r.baslik = "Power centres"; r.durum = (i == ben and w.fd > 0) and "You back: " .. l[w.fd][1] or "";
	r.yazi = (i == ben and D26.Ayakbagi(i)) and "These groups hold ministries, courts and barracks. " .. Uyari("The group you back is not the strongest one: your orders on world affairs cost a quarter more.") or i == ben and "Parties win elections, these groups hold ministries, courts and barracks. Back one and it can remove the others for you. You are the state." or "Parties win elections. These groups hold ministries, courts and barracks, and the strongest one colours foreign policy.";
	for n = 1, 4 do
		local v = Tahmin(ben, i, 10 + n, w["f" .. n], ag);
		r.satir[n] = { l[n][1] .. ((i == ben and w.fd == n) and "  (yours)" or ""), v, (i == ben and "" or "~") .. v, nil, sec = n, secili = sec == n };
	end
	if (i == ben and w.fd > 0) then r.satir[#r.satir + 1] = { "Loyalty of " .. l[w.fd][1], w.fl, w.fl .. "%", "Grows by itself every month. A purge needs 55, a memorandum 65. They do not change sides." }; end
	if (tr) then
		local s = D26.ImamSansi();
		r.satir[#r.satir + 1] = { "Ekrem Imamoglu", W.im == 0 and math.min(100, 1 + 3 * s) or W.im == 2 and 100 or W.im == 1 and 60 or 1, IMAMAD[W.im], "He leaves prison when people have had enough of the government, and he runs against it.", sec = 5, secili = sec == 5 };
		if (W.im == 2) then local k = D26.KlikSansi(); r.satir[#r.satir + 1] = { "Coup by cliques", math.min(100, 1 + Bol(k, 3)), Renk(string.format("%.1f%% a month", k / 10), false, k >= 20), "Nationalists and Islamists inside the state move when his legitimacy falls below 48 and the army wavers." }; end
	end
	if (sec == 5) then
		r.baslik2 = "Ekrem Imamoglu"; r.durum2 = IMAMAD[W.im];
		r.yazi2 = W.im == 0 and "Legitimacy " .. u.m .. ", opposition " .. u.d .. ". " .. (D26.ImamSansi() > 0 and "A court could free him this month with a chance of " .. D26.ImamSansi() .. "%." or "No court dares to free him while the government is this strong.") .. " Out of prison he costs the government 15 points in the next election."
			or W.im == 1 and "He campaigns against the government. If the opposition wins, he takes over with Brussels, the markets and George Soros behind him."
			or W.im == 2 and "Closer to Europe and Washington, colder to Moscow. Investors trust him: credit is cheaper and growth is higher. Cliques in the state are waiting for him to stumble."
			or "He was overthrown. His supporters have not gone home.";
		if (i == ben and D26.DunyaOlur(ben, "IMAM")) then r.dugme[1] = { W.im == 1 and "Arrest him again" or "Let him go", W.im == 1 and "Legitimacy falls, the opposition grows, Europe freezes the accession talks." or "Legitimacy rises, and so does the opposition. He will run in the next election.", K("IMAM"), true }; end
		return r;
	end
	local e, yakin, uzak = D26.OdakEgimi(i, sec), {}, {};
	for _, k in ipairs(D26_V.sira) do local z = D26_V.ulke[k]; if (z and e[z.kod] and e[z.kod] <= -8) then yakin[#yakin + 1] = Ad(z.kod); elseif (z and e[z.kod] and e[z.kod] >= 8) then uzak[#uzak + 1] = Ad(z.kod); end end
	local y = l[sec][3];
	r.baslik2 = l[sec][1]; r.durum2 = y == 1 and "grows with the government" or y == 2 and "grows with the opposition" or "serves every government";
	r.yazi2 = (ODAKNOT[l[sec][1]] and ODAKNOT[l[sec][1]] .. " " or "") .. ((#yakin > 0 or #uzak > 0) and "When it leads, the country moves" .. (#yakin > 0 and " closer to " .. table.concat(yakin, ", ") or "") .. ((#yakin > 0 and #uzak > 0) and " and" or "") .. (#uzak > 0 and " away from " .. table.concat(uzak, ", ") or "") .. "." or "It has no strong views abroad.");
	if (i ~= ben) then return r; end
	r.dugme[1] = { w.fd == sec and "Support them further" or "Back this group", w.fd == sec and "Money and posts: strength +6, loyalty +10." or "It grows stronger and starts to owe you. Changing sides costs legitimacy.", K("HDESTEK", sec) };
	r.dugme[2] = { "Purge this group", w.fd == 0 and "First you need a group that does it for you." or w.fd == sec and "This is the group you back." or "Your group removes them from the ministries and the barracks. Chance about " .. D26.TasfiyeSansi(i, sec) .. "%. Needs loyalty 55 and enough strength.", K("HTASFIYE", sec), true };
	r.dugme[3] = { "Memorandum to the government", w.fd == 0 and "First you need a group that stands behind you." or "Your group dictates terms, or a new government. Chance about " .. D26.MuhtiraSansi(i) .. "%. Needs strength 45 and loyalty 65. If it fails, your group is broken.", K("MUHTIRA"), true };
	return r;
end
local TURAD = { "separatists", "militias", "jihadists", "political movement" };
local function Orgut(ben, i, sec)
	local W = D26.W;
	if (sec == nil) then for n = 1, #D26.ORGUT do if (sec == nil and D26.OrgutEvi(n) == i) then sec = n; end end sec = sec or 1; end
	local r = { satir = {}, dugme = {}, alt = "Money, weapons and intelligence can be sent. Orders cannot.[NEWLINE]What they do with your help is their decision." };
	r.baslik = "Armed groups"; r.durum = "";
	r.yazi = "They feed on weak states, angry people and foreign money. Above 55 they can rise and take a city, or a government.";
	for n, o in ipairs(D26.ORGUT) do
		local g, h = W.org[n], D26.OrgutEvi(n);
		r.satir[n] = { o.ad .. (h and ", " .. UcAdi(o.ev) or ""), g.g, h == nil and "gone" or g.v == 2 and Iyi("dissolved") or g.v == 1 and "talks " .. g.s .. "%" or Renk(tostring(g.g), false, g.g >= 55), "Strength of the group, 0 to 100.", sec = n, secili = sec == n };
	end
	local o, g, h = D26.ORGUT[sec], W.org[sec], D26.OrgutEvi(sec);
	r.baslik2 = o.ad; r.durum2 = TURAD[o.tur] .. ", " .. UcAdi(o.ev);
	local ben_d, bilinen = g.d[ben] or 0, {};
	for k in pairs(o.destek) do if (D26.no[k] and D26.no[k] ~= ben and g.d[D26.no[k]]) then bilinen[#bilinen + 1] = D26.no[k]; end end table.sort(bilinen);
	r.yazi2 = (#bilinen > 0 and "Backed by " .. Liste(bilinen) .. ". " or "") .. (ben_d > 0 and "Your support: " .. ben_d .. ". " or "")
		.. (g.v == 1 and "Talks move with the government's legitimacy and strength. Foreign money ruins them." or g.v == 2 and "Only massive foreign support could bring it back." or o.akraba and o.tur == 2 and "If it rises, " .. Ad(o.akraba) .. " goes to war with the government: a civil war." or o.akraba and "If it rises, a city may go over to " .. Ad(o.akraba) .. "." or o.tur == 2 and "If it rises, the men of its biggest backer take over the government." or o.tur == 4 and "It carries no guns. It makes the opposition stronger." or "If it rises, the army has to retake a city street by street.");
	if (not h) then return r; end
	if (h ~= ben and D26_GUC[D26.kod[ben]]) then r.dugme[#r.dugme + 1] = { "Send money and weapons", "+25 support. If it comes out, " .. UlkeAdi(h) .. " will not forget it.", K("ODESTEK", sec) }; end
	if (h == ben or (D26_GUC[D26.kod[ben]] or 0) >= 3) then r.dugme[#r.dugme + 1] = { "Strike them", h == ben and "Operation against their camps: strength -8 to -15. It ends any peace talks." or "Drones and special forces, strength -8 to -15. A government that did not ask for it will be offended.", K("OVUR", sec) }; end
	if (D26.KendiOrgutu(ben) == sec) then r.dugme[#r.dugme + 1] = { g.v == 1 and "End the peace process" or "Start a peace process", g.v == 1 and "The guns speak again." or "It takes a year or two. If it succeeds, the group dissolves itself.", K("SUREC"), g.v == 1 }; end
	return r;
end
local function Parti(a) return (string.gsub(string.gsub(a[4], "^the ", ""), " movement$", "")); end
local function Hareket(ben, i)
	local W, l, hukumet = D26.W, {}, 0;
	for j = 0, BUYUK - 1 do if (W.p[j] and D26.Asiri(j) and D26.Ayakta(j)) then l[#l + 1] = j; if (D26.SagIktidar(j)) then hukumet = hukumet + 1; end end end
	table.sort(l, function(a, b) if (W.p[a].as == W.p[b].as) then return a < b; end return W.p[a].as > W.p[b].as; end);
	local r = { satir = {}, dugme = {}, alt = "National movements that want their country back, as they say.[NEWLINE]Support is estimated in percent of the voters." };
	r.baslik = "The rising far right"; r.durum = "In government: " .. hukumet;
	r.yazi = "Crisis, inflation, refugees and success next door make it grow. Years in government wear it down. In power it changes who the country trusts.";
	local var = false;
	for n, j in ipairs(l) do if (n <= 8) then local a, v = D26.Asiri(j), W.p[j].as; if (j == i) then var = true; end r.satir[n] = { UcAdi(D26.kod[j]) .. ": " .. Parti(a), v, (D26.SagIktidar(j) and Uyari("governs, " .. v .. "%") or v .. "%"), nil, ulke = j, secili = j == i }; end end
	local a = D26.Asiri(i);
	if (a and not var) then r.satir[8] = { UcAdi(D26.kod[i]) .. ": " .. Parti(a), W.p[i].as, W.p[i].as .. "%", nil, ulke = i, secili = true }; end
	r.baslik2 = a and UlkeAdi(i) .. ": " .. Parti(a) or UlkeAdi(i);
	r.durum2 = a and (D26.SagIktidar(i) and "in government" or "out of power") or "";
	r.yazi2 = not a and "No movement of this kind has real weight here." or (a[3] and "Warm towards Moscow. In power it blocks sanctions and aid for Ukraine and thinks about leaving the Union." or "Hard on borders and Brussels, not on the side of Moscow.") .. (D26.S.p[i].secim > 0 and " Next election: " .. Tarih(D26.S.tur + D26.S.p[i].secim) .. "." or "");
	if (a and i ~= ben and D26_GUC[D26.kod[ben]]) then r.dugme[1] = { "Fund the movement", "Money, bots and friendly channels: +4 points and help for its side in the next election. If it comes out, it backfires.", K("SAG", i + 1) }; end
	return r;
end
local PASIFIKAD = { [0] = "withdrawn", "thin", "steady", "massed" };
local function BuyukGuc(ben, i)
	local W, w, abd = D26.W, D26.W.p[i], D26.Kisi("USA");
	local hami = D26.Hami(i);
	local r = { satir = {}, dugme = {}, alt = hami and "Patron: " .. UlkeAdi(hami) .. ".[NEWLINE]Autonomy is freedom of action. The patron sends the bill." or "Stands on its own.[NEWLINE]Nobody protects it, nobody gives it orders." };
	r.baslik = "Autonomy and great powers"; r.durum = w.kc > 0 and Uyari("Under CAATSA, " .. Ay(w.kc)) or "";
	r.yazi = "At 50 autonomy a country can go for the bomb, at 70 it builds arms faster, at 85 it has no patron. On the way Washington loses patience.";
	r.satir[1] = { "Autonomy", w.oz, w.oz .. "%", "Own weapons, own foreign policy. From 70: +15% production of military units." };
	r.satir[2] = { "Patience of Washington", 100 - w.ks, w.ks >= 60 and Uyari("exhausted") or w.ks >= 35 and "thin" or "fine", "Autonomy, Chinese deals and a nuclear programme use it up. At 60 points of anger CAATSA sanctions follow, at 90 an embargo. Now: " .. w.ks .. "." };
	r.satir[3] = { "Debt to China", w.cn, w.cn .. "%", "Loans and weapons from Beijing. From 60 the ports work for China and part of the income goes there." };
	r.satir[4] = { "Palantir", nil, w.pl == 1 and Iyi("connected") or "no access", "Software that joins satellites, drones, intercepts and logistics. All units fight 10% better and see one tile further, agents find more. American, shared with Britain and Israel as long as Washington likes." };
	r.satir[5] = { "American fleet in the Pacific", 1 + 33 * W.pc, PASIFIKAD[W.pc], "A strong fleet keeps Taiwan safe and costs money. Pulling it out frees gold and tempts Beijing." };
	r.satir[6] = { "Tension over Taiwan", W.tw, W.ct > 0 and Uyari("crisis, " .. Ay(W.ct)) or Renk(W.tw .. "%", false, W.tw >= 65), "In a crisis no advanced chips leave the island for a year. Only countries with their own foundry keep them, and growth falls everywhere." };
	if (ben == abd and (i == ben or D26.kod[i] == "GBR" or D26.kod[i] == "ISR")) then
		r.baslik2 = "Washington's levers"; r.yazi2 = "The Pacific fleet costs 15 [ICON_GOLD] a month more or less for each step. Palantir is yours to share or to switch off.";
		r.dugme[1] = { "Reinforce the Pacific", "More ships near Taiwan: -15 [ICON_GOLD] a month, less tension.", K("PASIFIK", 1) };
		r.dugme[2] = { "Draw down in the Pacific", "+15 [ICON_GOLD] a month and free hands elsewhere. Beijing notices.", K("PASIFIK", 2) };
		for n, k in ipairs({ "GBR", "ISR" }) do local j = D26.Kisi(k); if (j) then r.dugme[#r.dugme + 1] = { (W.p[j].pl == 1 and "Cut off " or "Connect ") .. UcAdi(k) .. (W.p[j].pl == 1 and " from Palantir" or " to Palantir"), W.p[j].pl == 1 and "Its army loses the platform at once." or "Its army gains the platform.", K("PALANTIR", n) }; end end
		return r;
	end
	r.baslik2 = i == ben and "Your course" or "Its course";
	r.yazi2 = w.kc > 0 and "Washington's sanctions make credit dearer and block the F-35. They end when its anger falls below 50." or w.oz >= 70 and "The country arms itself and speaks with its own voice." or hami and "Close to its patron. Cheap security, little room of its own." or "It has no patron to lean on.";
	if (i ~= ben or ben == abd) then return r; end
	r.dugme[1] = { "Take a step of your own", "Own air defence, own engine, own deals: autonomy +6. Your patron's anger grows by 9 and its agents lose ground.", K("OZERK", 1) };
	if (hami) then r.dugme[2] = { "Mend fences with " .. (MERKEZ[D26.kod[hami]] or UcAdi(D26.kod[hami])), "Anger -14, autonomy -4.", K("OZERK", 2) }; end
	if (D26.CinOlur(ben)) then
		r.dugme[#r.dugme + 1] = { "Borrow from China: " .. D26.CinTutari(ben) .. " [ICON_GOLD]", "Money at once and no questions asked. Debt to China +14, Washington is not amused." .. (w.cs > 0 and " Beijing wants to wait " .. Ay(w.cs) .. "." or ""), K("CIN", 1) };
		r.dugme[#r.dugme + 1] = { "Buy Chinese weapons", "A J-10CE fighter and an HQ-9B air defence battery. Debt to China +10, Washington is not amused.", K("CIN", 2) };
		if (w.cn >= 10) then r.dugme[#r.dugme + 1] = { "Pay China back", "Debt to China -18.", K("CIN", 3) }; end
	end
	return r;
end

---------------------------------------------------------------------
-- Bogazlar
---------------------------------------------------------------------
local BGKURAL = { "Montreux to the letter", "Outsiders asked to stay away", "Open to friendly fleets", "Closed to Russia" };
local HAKNEDEN = { own = "your own waters", war = "at war with its owner", open = "open to friends", shut = "closed to you", ownwar = "its owner is at war and lets only allies in", coast = "Black Sea state", belligerent = "you are at war in the Black Sea",
	asked = "outsiders are asked to stay away", carrier = "no aircraft carriers", submarine = "no submarines", quota = "few ships, one month" };
local function Hak(ben, tur) local h, neden = D26.BogazHakki(ben, tur); return h, HAKNEDEN[neden] or neden; end
local function Bogaz(ben, i)
	local W, s = D26.W, D26.GecitSahibi("BOS");
	local rus, ukr = D26.Kisi("RUS"), D26.Kisi("UKR");
	local r = { satir = {}, dugme = {}, alt = "Warships may cross foreign waters in peace, but not stop there.[NEWLINE]After two months in the same waters they are escorted out." };
	r.baslik = "The straits"; r.durum = "Bosporus: " .. (s >= 0 and UlkeAdi(s) or "nobody");
	r.yazi = "Montreux, 1936: Black Sea fleets pass in peace, belligerents do not. Outsiders send few small ships for three weeks, no carriers, no submarines.";
	local h, neden = Hak(ben, 1);
	r.satir[1] = { "Bosporus", nil, h and Iyi("open to you") or Uyari("closed to you"), "Your surface ships: " .. neden .. ". Your carriers: " .. select(2, Hak(ben, 2)) .. ". Your submarines: " .. select(2, Hak(ben, 3)) .. "." };
	r.satir[2] = { "Rule in force", nil, BGKURAL[W.bg], W.bg >= 3 and "The treaty is broken. Moscow and the signatories do not forget it." or "Within the treaty. In 2022 Ankara closed the strait to Russian and Ukrainian warships and asked all others not to come." };
	r.satir[3] = { "Outsiders in Black Sea", math.min(100, 1 + 12 * W.bk), W.bk .. " of " .. D26.BOGAZ_TOPLAM, "At most " .. D26.BOGAZ_ULKE .. " ships of one country and " .. D26.BOGAZ_TOPLAM .. " in all. After a month they are escorted out." };
	r.satir[4] = { "Suez Canal", nil, Iyi("open to all"), "The convention of 1888: open to every ship of every nation, in war and in peace. Held by " .. (D26.GecitSahibi("SUE") >= 0 and UlkeAdi(D26.GecitSahibi("SUE")) or "nobody") .. "." };
	local dk = D26.GecitSahibi("DAN");
	r.satir[5] = { "Danish Straits", nil, dk >= 0 and dk ~= ben and Savasta(dk, ben) and Uyari("closed to you") or Iyi("open"), "Free since 1857. Closed only to the enemies of " .. (dk >= 0 and UlkeAdi(dk) or "Denmark") .. "." };
	r.satir[6] = { "Gibraltar", nil, Iyi("open"), "Britain sits on the rock, but the strait is an international waterway." };
	r.satir[7] = { "Strait of Hormuz", D26.E.hur, D26.E.hur >= 95 and Iyi("open") or Uyari(D26.E.hur .. "% open"), "Share of the usual tanker traffic that gets through." };
	r.satir[8] = { "Bab el-Mandeb", D26.BogazAcikligi("BAB"), D26.BogazAcikligi("BAB") >= 95 and Iyi("open") or Uyari(D26.BogazAcikligi("BAB") .. "% open"), "The southern gate of the Red Sea, within range of the Houthi coast." };
	r.baslik2 = s == ben and "The key is yours" or "The key is in " .. (s >= 0 and (MERKEZ[D26.kod[s]] or UlkeAdi(s)) or "nobody's hands"); r.durum2 = W.bb > 0 and Ay(W.bb) .. " until the next change" or "";
	if (s == ben) then
		local a = W.bi > 0 and W.bi - 1 or nil;
		r.yazi2 = a and Uyari(UlkeAdi(a) .. " is waiting for an answer: " .. BOGAZISTEK(a) .. ".") or W.bg >= 3 and "Going back to the treaty takes money and patience." or "The first two choices stay within the treaty. The last two break it: Russia answers with an embargo, the signatories cool down, tension in Europe rises, Washington applauds.";
		r.dugme[1] = { "Apply Montreux to the letter", "Black Sea fleets pass unless they are at war there. Outsiders send few surface ships for one month.", K("BOGAZ", 1) };
		r.dugme[2] = { "Ask outsiders to stay away", "The rule of 2022: no fleet from outside the Black Sea. Moscow likes it.", K("BOGAZ", 2) };
		r.dugme[3] = { "Open it to friendly fleets", "Breaks the treaty. NATO and your friends pass with carriers and submarines. Russia puts an embargo on you.", K("BOGAZ", 3), true };
		r.dugme[4] = { "Close it to Russia for good", "Breaks the treaty. No Russian warship passes, in peace or war. Moscow becomes an enemy.", K("BOGAZ", 4), true };
	elseif (D26.kod[ben] == "USA" or D26.kod[ben] == "RUS") then
		r.yazi2 = "You can ask for a change: " .. BOGAZISTEK(ben) .. "." .. ((s >= 0 and s < BUYUK and not Players[s]:IsHuman()) and " Chance about " .. D26.BogazRicaSansi(ben, s) .. "%." or "");
		r.dugme[1] = { "Ask for a change of the rule", "One request a year. A refusal costs nothing but the money.", K("BOGAZRICA") };
	else r.yazi2 = "Only the holder of the shore changes the rule."; end
	return r;
end

---------------------------------------------------------------------
-- Silah sanayisi ve yapay zeka laboratuvarlari
---------------------------------------------------------------------
local LABAD = { "Every order", "With limits", "Hands off" };
local SIRKETIPUCU = { "Two Bayraktar TB3 armed drones. Good range, no strings about whom you may hit.", "Two Barracuda-500 missiles and a Ghost Shark robot submarine, or a third missile if you have no coast.", "Three HX-2 strike drones. Short range, hard to jam.", "A Hermes 900 armed drone and two SkyStriker loitering munitions.", "Four Shahed-136 strike drones. The cheapest range on the market. Washington is not amused." };
local function Sanayi(ben, i)
	local W, w, k = D26.W, D26.W.p[i], D26.kod[i];
	local r = { satir = {}, dugme = {}, alt = "Cheap drones in large numbers, and a capital behind every company.[NEWLINE]Whoever sells the weapon also sells the spare parts." };
	local ev = D26.SIRKET_EV[k];
	r.baslik = "Arms industry"; r.durum = ev and "Home of " .. string.gsub(D26.SIRKET[ev].ad, "^The", "the") or w.ht == 100 and Iyi("Own drone line") or w.ht > 0 and "Drone line in " .. Ay(13 - w.ht) or "";
	r.yazi = "An ordered drone arrives in three months. If the seller turns off the tap, the drones it delivered lose a quarter of their strength.";
	for n, s in ipairs(D26.SIRKET) do
		local h = D26.Satici(n, i);
		r.satir[n] = { s.ad, nil, ev == n and Iyi("at home") or h and "sells" or Uyari("does not sell"), SIRKETIPUCU[n] .. (h and " Seller: " .. UlkeAdi(h) .. "." or "") };
	end
	r.satir[6] = { "Supplier", w.tb > 0 and math.max(1, w.tn) or nil, w.tb == 0 and "nobody" or w.ky == 1 and Uyari(D26.SIRKET[w.tb].ad .. ", cut off") or D26.SIRKET[w.tb].ad, "Dependence " .. w.tn .. "%. It fades with time and grows with every order. Buyer and seller move closer to each other." };
	r.satir[7] = { "Own drone line", w.ht == 100 and 100 or 8 * w.ht, w.ht == 100 and Iyi("running") or w.ht > 0 and Ay(13 - w.ht) .. " left" or "none", "With a line of its own a country builds armed drones and strike drones in its capital, and nobody can stop the parts." };
	r.satir[8] = { ev and "Sells to" or "Drones in service", nil, ev and IHRACATKISA[w.ih] or tostring(D26.DronSayisi(i)), ev and "The export policy decides who gets the weapons, and who keeps getting the parts." or "Armed drones and strike drones of foreign make." };
	if (i ~= ben) then
		r.baslik2 = "Between you"; local e = D26.SIRKET_EV[D26.kod[ben]];
		r.yazi2 = (e and w.tb == e) and "Its army depends on your parts. If you change your export policy so that it no longer qualifies, its drones weaken at once." or (ev and D26.W.p[ben].tb == ev) and "Your drones live on its spare parts. Keep the relationship warm or build a line of your own." or "Nothing binds the two arms industries.";
		return r;
	end
	if (ev) then
		r.baslik2 = "Export policy"; r.durum2 = IHRACATKISA[w.ih];
		r.yazi2 = "Sixty percent of every order is yours, and buyers become closer. The tap works for everybody at once: whoever no longer qualifies also loses the spare parts.";
		for n = 1, 3 do if (w.ih ~= n) then r.dugme[#r.dugme + 1] = { ({ "Sell to everybody but enemies", "Sell to allies only", "Stop all exports" })[n], ({ "More money, more friends, less control over who shoots at whom.", "Allies, partners in NATO and close friends.", "Every foreign customer loses parts and updates at once." })[n], K("IHRACAT", n), n == 3 }; end end
		local n = 0; for s = 1, #D26.SIRKET do if (s ~= ev and n < 4) then n = n + 1; r.dugme[#r.dugme + 1] = { "Order from " .. string.gsub(D26.SIRKET[s].ad, "^The", "the"), SIRKETIPUCU[s], K("SIPARIS", s) }; end end
		return r;
	end
	r.baslik2 = "Your orders"; local bek; for _, s in ipairs(W.sp) do if (s[1] == i) then bek = s; end end
	r.durum2 = bek and D26.SIRKET[bek[2]].ad .. ": " .. Ay(bek[3]) or "";
	r.yazi2 = "One order at a time. Every order costs 2 points of autonomy and binds you to the seller. A line of your own costs a month of national income, takes a year and gives 6 points back.";
	for s = 1, #D26.SIRKET do r.dugme[#r.dugme + 1] = { "Order from " .. string.gsub(D26.SIRKET[s].ad, "^The", "the"), SIRKETIPUCU[s], K("SIPARIS", s) }; end
	r.dugme[#r.dugme + 1] = { w.ht > 0 and "Own drone line" or "Build your own drone line", "Takes a year. Needs 40 state capacity.", K("SIPARIS", 6) };
	return r;
end
local function Lab(ben, i)
	local w = D26.W.p[i];
	local r = { satir = {}, dugme = {}, alt = "Who commands the machine: state, laboratory or market?[NEWLINE]Washington and one laboratory went to court over it." };
	r.baslik = "AI laboratories"; r.durum = w.lb > 0 and LABAD[w.lb] or "None of its own";
	r.yazi = D26.LAB[D26.kod[i]] and D26.LAB[D26.kod[i]] .. "." or w.lb > 0 and "State laboratories with their own models." or "The country uses models that others trained. Its own begin with the technology Artificial Intelligence at Scale and access to advanced chips.";
	local ca = D26.CipErisimi(i);
	r.satir[1] = { "Doctrine", nil, w.lb > 0 and LABAD[w.lb] or "none", "Every order: units fight 5% better, military units are built 5% faster, and one day in war the machine is wrong. With limits: +5% science, more legitimacy. Hands off: +3% gold, more jobs lost, louder quarrels." };
	r.satir[2] = { "Advanced chips", ca == 0 and 1 or ca == 1 and 50 or 100, ca == 0 and Uyari("cut off") or ca == 1 and "imported" or "made at home", "Without chips there are no new models." };
	r.satir[3] = { "Jobs lost to machines", D26.E.p[i].is, D26.E.p[i].is .. "%", "Grows with automated factories, with AGI, and slowly when the market is left alone." };
	r.satir[4] = { "Palantir", nil, w.pl == 1 and Iyi("connected") or "no access", "The American command platform. It is a separate matter from the doctrine: see Power, Great powers." };
	local l = { {}, {}, {} };
	for j = 0, BUYUK - 1 do local x = D26.W.p[j]; if (x and D26.Ayakta(j) and x.lb > 0) then local a = l[x.lb]; a[#a + 1] = j; end end
	for n = 1, 3 do r.satir[4 + n] = { LABAD[n], math.max(1, 12 * #l[n]), #l[n] == 0 and "nobody" or #l[n] .. (#l[n] == 1 and " country" or " countries"), #l[n] > 0 and Liste(l[n]) .. "." or "No country follows this doctrine." }; end
	if (i ~= ben) then r.baslik2 = "Its choice"; r.yazi2 = w.lb == 1 and "Its army trusts the machine more than its own officers do." or w.lb == 2 and "Its laboratories may say no. Its generals complain about it." or w.lb == 3 and "Nobody is in charge, and business is good." or "It has nothing to decide yet."; return r; end
	r.baslik2 = "Your doctrine"; r.durum2 = w.lk > 0 and Ay(w.lk) .. " until the next change" or "";
	r.yazi2 = D26.LabVar(i) and "You can change your mind twice a year. Soldiers like the first choice, lawyers the second, investors the third." or "You have no laboratory that could follow a doctrine.";
	r.dugme[1] = { "Every order is carried out", "+5% combat strength, +5% military production, the army is pleased. Legitimacy suffers, and in war a wrong target is a matter of time.", K("LAB", 1), true };
	r.dugme[2] = { "Let them set limits", "No killing without a human, no mass surveillance. +5% science and more legitimacy, the generals grumble.", K("LAB", 2) };
	r.dugme[3] = { "Leave it to the market", "+3% gold. More jobs lost, more noise.", K("LAB", 3) };
	return r;
end

---------------------------------------------------------------------
-- Toplum
---------------------------------------------------------------------
local function Arti(n) return n > 0 and Iyi("+" .. n) or n < 0 and Uyari(tostring(n)) or "0"; end
local function Yuzde1(n) return string.format("%.1f%%", n / 10); end
local function Huzur(ben, i)
	local w, e, u = D26.W.p[i], D26.E.p[i], D26.S.p[i];
	local n = Players[i]:GetExcessHappiness();
	local r = { satir = {}, dugme = {}, alt = "The number the game calls happiness is social peace here.[NEWLINE]Prices, jobs, growth and war move it by a point a month." };
	r.baslik = "Social peace"; r.durum = n >= 0 and Iyi("+" .. n) or Uyari(tostring(n));
	r.yazi = "Below 0 growth, army and economy weaken, below -20 rebels appear. Conquered cities weigh the most: that is what stops an empire.";
	local hedef = D26.HuzurHedef(i);
	r.satir[1] = { "Share of the economy", 50 + 4 * w.hp, Arti(w.hp) .. (hedef ~= w.hp and (hedef > w.hp and ", rising" or ", falling") or ""), "Compared with January 2027. On the way to " .. hedef .. "." };
	r.satir[2] = { "Bread and circuses", 50 + 12 * D26.Moral(i), Arti(D26.Moral(i)), "Pay rises, football and the endless feed. Never more than 4 points, never for long." };
	r.satir[3] = { "Inflation", math.min(100, math.max(1, Bol(e.en, 100))), string.format("%.1f%%", e.en / 100), "From 6% it costs social peace, from 15% three points, from 60% eight." };
	r.satir[4] = { "Unemployment", math.min(100, 3 + Bol(w.iz, 3)), Yuzde1(w.iz), "Follows growth, the budget and the robots. Every 2.5 points cost one point of social peace. Starting values are close to the latest figures of 2026." };
	r.satir[5] = { "Growth", math.min(100, math.max(1, 50 + Bol(e.by, 20))), string.format("%.1f%%", e.by / 100), "Yearly. Fast growth forgives a lot." };
	r.satir[6] = { "War weariness", math.max(1, w.yo), w.yo >= 50 and Uyari(w.yo .. "%") or w.yo .. "%", "Grows with every month of war, fades twice as fast in peace. Every 10 points cost one point." };
	r.satir[7] = { "Polarisation", w.kt, w.kt >= 70 and Uyari(w.kt .. "%") or w.kt .. "%", "Open platforms push it up, rules and bans pull it down. It eats legitimacy and feeds the opposition and the far right." };
	r.satir[8] = { "Legitimacy", u.m, u.m .. "%", "Social peace is one of its sources." };
	r.baslik2 = "What moves it";
	r.yazi2 = w.hp <= -5 and "People can no longer make ends meet. Pay rises help for half a year; lower prices and new jobs help for good." or w.yo >= 50 and "The country is tired of war." or hedef < w.hp and "The economy is getting worse faster than people have noticed." or hedef > w.hp and "Things are improving. It will take months until people believe it." or "No sharp turn in sight.";
	return r;
end
local PLATFORMAD = { [0] = "Open", [1] = "Regulated", [2] = "Blocked" };
local function EvSahibi(x) local l = {}; for n = 3, #x do if (D26.no[x[n]]) then l[#l + 1] = UlkeAdi(D26.no[x[n]]); end end return #l > 0 and table.concat(l, " and ") or "not decided"; end
local function Sirk(ben, i)
	local w, e, u = D26.W.p[i], D26.E.p[i], D26.S.p[i];
	local r = { satir = {}, dugme = {}, alt = "Panem et circenses: it buys time, nothing else.[NEWLINE]Pay rises, football and hosting great events." };
	local x = D26.SiradakiKupa(D26.S.tur + 1);
	r.baslik = "Bread and circuses"; r.durum = Arti(D26.Moral(i));
	r.yazi = "Together never more than 4 points. Every pay rise works less than the last, and in a deep crisis a stadium full of guests makes people angrier.";
	r.satir[1] = { "Bread", w.ea > 0 and Bol(100 * w.ea, 6) or 1, w.ea > 0 and Iyi("+" .. w.ek) .. ", " .. Ay(w.ea) or "none", "The last rise in wages and pensions." };
	r.satir[2] = { "Used to gifts", math.max(1, w.eu), w.eu .. "%", "The next pay rise would give +" .. D26.EkmekPuani(i) .. ". Fades by a point a month." };
	r.satir[3] = { "National team", math.min(100, D26.TakimGucu(i)), tostring(D26.TakimGucu(i)), "Strength, close to the world ranking of autumn 2026. Investment adds up to 20 points." };
	r.satir[4] = { "Investment in football", math.max(1, w.tg), w.tg .. "%", "Fades by a point every two months." };
	r.satir[5] = { "Football fever", w.ta > 0 and 12 * w.ta or 1, w.ta > 0 and Arti(w.tm) .. ", " .. Ay(w.ta) or "none", "Champions +4 for eight months, finalists +3, semi-finals +2. A great team that fails early: -1." };
	r.satir[6] = { "Next tournament", nil, D26.KUPA[x[2]] .. ", " .. Tarih(x[1]), "Host: " .. EvSahibi(x) .. ". " .. (D26.KupayaGider(i, x[2]) and UlkeAdi(i) .. " takes part." or UlkeAdi(i) .. " does not take part.") .. " A host at war loses the tournament." };
	r.satir[7] = { "Economic crisis", math.max(1, u.kriz), u.kriz >= 60 and Uyari(u.kriz .. "%") or u.kriz .. "%", "From 60% the circus backfires." };
	if (w.te > 0 or w.ty > 0) then r.satir[8] = { "Great event", w.te > 0 and 16 * (7 - w.te) or 1, w.te > 0 and "in " .. Ay(w.te) or "again in " .. Ay(w.ty), "A race, a cup final, a title fight: guests, pictures and a kinder tone in Washington." }; end
	if (i ~= ben) then r.baslik2 = ""; return r; end
	r.baslik2 = "Your people"; r.durum2 = (u.secim > 0 and u.secim <= 12) and "Election in " .. Ay(u.secim) or "";
	r.yazi2 = e.imf > 0 and "The IMF does not allow a pay rise." or "The bill for the bread comes with inflation. In the last six months before an election it also brings legitimacy.";
	r.dugme[1] = { "Raise wages and pensions", "Social peace +" .. D26.EkmekPuani(i) .. " for six months. More money chases the same goods: inflation follows.", K("EKMEK") };
	r.dugme[2] = { "Invest in the national team", "+4 strength.", K("FUTBOL", 1) };
	r.dugme[3] = { "Host a great event", "In six months: morale, legitimacy, a kinder Washington. Not in wartime, and not in a crisis.", K("FUTBOL", 2) };
	return r;
end
local function Platform(ben, i)
	local w = D26.W.p[i];
	local r = { satir = {}, dugme = {}, alt = "Instagram, X, YouTube and TikTok.[NEWLINE]They do not make people happier. They keep them busy and set them against each other." };
	r.baslik = "Social platforms"; r.durum = PLATFORMAD[w.sm];
	r.yazi = "Open platforms numb the anger a little, but the country splits, and Washington's networks fade only half as fast there.";
	r.satir[1] = { "Policy", nil, PLATFORMAD[w.sm], "Open, regulated (age limits, takedown rules, as in the European Union and Türkiye) or blocked (as in Russia and Iran)." };
	r.satir[2] = { "Polarisation", w.kt, w.kt >= 70 and Uyari(w.kt .. "%") or w.kt .. "%", "On its way to " .. ({ [0] = 78, [1] = 58, [2] = 40 })[w.sm] .. "%, a point every two months." };
	r.satir[3] = { "Effect on social peace", 50 + 20 * D26.SosyalMoral(i), Arti(D26.SosyalMoral(i)), "Compared with January 2027. The feed distracts, a ban annoys." };
	local a = D26.no.USA; local ag = a and i ~= a and D26.S.p[i].ag[a] or 0;
	if (a and i ~= a and (ben == i or ben == a)) then r.satir[4] = { "Washington's networks", math.max(1, ag), w.sm == 0 and "door open" or "door closed", "With open platforms they fade only every second month." }; end
	local l = {}; for j = 0, BUYUK - 1 do if (D26.W.p[j] and D26.Ayakta(j) and D26.W.p[j].sm == 2) then l[#l + 1] = j; end end
	r.satir[#r.satir + 1] = { "Countries that block them", math.max(1, 10 * #l), #l == 0 and "nobody" or tostring(#l), #l > 0 and Liste(l) .. "." or "Nobody blocks the platforms." };
	if (i ~= ben) then return r; end
	r.baslik2 = "Your rule";
	r.yazi2 = "A ban calms the country in the long run, but the young take it personally: opposition up, legitimacy down, Washington angry. In a free country it costs twice as much.";
	r.dugme[1] = { "Leave them open", "A little distraction, more polarisation, an open door for the owner. Washington is pleased.", K("SOSYAL", 1) };
	r.dugme[2] = { "Regulate them", "Slows polarisation and closes the door. Washington calls it censorship.", K("SOSYAL", 2) };
	r.dugme[3] = { "Block them", "Opposition +7, legitimacy down. Polarisation falls month by month.", K("SOSYAL", 3), true };
	return r;
end

-- Sayfa numarasi -> alt sekmeler ve cizen
D26.GENEL = {
	[6] = { { "Nuclear", Nukleer }, { "Straits", Bogaz }, { "Arms industry", Sanayi }, { "AI labs", Lab } },
	[7] = { { "NATO", Nato }, { "Europe", Avrupa }, { "OPEC+", Opec }, { "Ukraine", Ukrayna } },
	[8] = { { "Factions", Odak }, { "Armed groups", Orgut }, { "Far right", Hareket }, { "Great powers", BuyukGuc } },
	[9] = { { "Social peace", Huzur }, { "Bread, circuses", Sirk }, { "Platforms", Platform } },
};
-- Soldaki listenin sag sutunu
function D26.ListeNotu(sayfa, alt, ben, i)
	local W, w = D26.W, D26.W.p[i];
	if (sayfa == 6 and alt == 2) then return D26.GecitSahibi("BOS") == i and "holds the key" or (D26.BogazHakki(i, 1)) and "may pass" or "closed";
	elseif (sayfa == 6 and alt == 3) then return D26.SIRKET_EV[D26.kod[i]] and "seller" or w.ht == 100 and "own line" or w.tb > 0 and "buyer" or "";
	elseif (sayfa == 6 and alt == 4) then return w.lb > 0 and string.lower(LABAD[w.lb]) or "";
	elseif (sayfa == 9) then if (alt == 2) then return Arti(D26.Moral(i)); elseif (alt == 3) then return string.lower(PLATFORMAD[w.sm]); end local n = Players[i]:GetExcessHappiness(); return n >= 0 and "+" .. n or tostring(n);
	elseif (sayfa == 6) then return w.nk >= 100 and "nuclear" or (w.np == 1 and Bilinir(ben, i)) and "programme" or "";
	elseif (sayfa == 7) then if (alt == 4) then return D26.BAGISCI[D26.kod[i]] and "donor" or ""; end local b = BLOK[alt]; return W.ayr[b][i] and "leaving" or D26.Uye(b, i) and "member" or (b == "AB" and w.ai == 1) and "candidate" or "";
	elseif (alt == 3) then return D26.Asiri(i) and w.as .. "%" or ""; elseif (alt == 4) then return w.oz .. "%"; end
	return "";
end

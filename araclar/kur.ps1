# Dünya 2026 paketini oyunun DLC klasörüne kurar. Oyunun kendi dosyalarına dokunmaz.
param([string]$OyunKlasoru, [string]$BelgeKlasoru, [switch]$Deneme)
. "$PSScriptRoot\ortak.ps1"
Assert-OyunKapali
$oyun = Find-OyunKlasoru $OyunKlasoru
$kaynak = Join-Path $ProjeKoku "paket\$PaketAdi"
$hedef = Join-Path $oyun "Assets\DLC\$PaketAdi"
if (Test-Path -LiteralPath $hedef) { Assert-BizimPaket $hedef; Remove-Item -LiteralPath $hedef -Recurse -Force -Confirm:$false }
Copy-Item -LiteralPath $kaynak -Destination $hedef -Recurse

# Haritalar oyunun harita klasörüne eklenir (iki bilgisayarda da aynı yol): tek kişilik ve iki kişilik.
foreach ($h in 'Dunya_2026.Civ5Map', 'Dunya_2026_Iki.Civ5Map') { Copy-Item -LiteralPath (Join-Path $hedef "Maps\$h") -Destination (Join-Path $oyun "Assets\Maps\$h") -Force }

# Penceremizi oyuna bağlayan satır: oyunun kendi InGame.lua dosyasının KOPYASINA eklenir.
$bnw = Join-Path $oyun 'Assets\DLC\Expansion2'
$ek = "`r`n-- Dunya 2026`r`nContextPtr:LoadNewContext(`"D26_Politika`");`r`nContextPtr:LoadNewContext(`"D26_Baglanti`");`r`n"
if ($Deneme) { $ek += "ContextPtr:LoadNewContext(`"D26_Surucu`");`r`n" }
[byte[]]$bayt = [IO.File]::ReadAllBytes((Join-Path $bnw 'UI\InGame\InGame.lua')) + [Text.Encoding]::ASCII.GetBytes($ek)
[IO.File]::WriteAllBytes((Join-Path $hedef 'UI\InGame\InGame.lua'), $bayt)
# Herkes herkesi zaten tanıyor ve 2026'da her ülkenin öbüründe elçiliği var: ilk ay 21 liderin selam ekranı açılmasın, karşılıklı elçilik
# teklifi ekran açmadan kabul edilsin (oyunun kendi iki ekranının KOPYASI; kabul yine oyunun kendi anlaşma mesajıyla gider).
$ekO = @"

-- Dunya 2026
local function D26_Sessiz(p, d, y)
	if (d == DiploUIStateTypes.DIPLO_UI_STATE_DEFAULT_ROOT and (y == nil or y == '') and Game.GetGameTurn() <= 1) then return 1; end
	if (d == DiploUIStateTypes.DIPLO_UI_STATE_TRADE_AI_ACCEPTS_OFFER and MapModData.D26_Elcilik == p * 10000 + Game.GetGameTurn()) then return 1; end
	if (d ~= DiploUIStateTypes.DIPLO_UI_STATE_TRADE_AI_MAKES_OFFER) then return nil; end
	local a, n = UI.GetScratchDeal(), 0;
	a:ResetIterator();
	local t = a:GetNextItem();
	while (t ~= nil) do
		if (t ~= TradeableItems.TRADE_ITEM_ALLOW_EMBASSY) then return nil; end
		n = n + 1; t = a:GetNextItem();
	end
	return n == 2 and 2 or nil;
end
Events.AILeaderMessage.Remove(LeaderMessageHandler);
Events.AILeaderMessage.Add(function(p, d, y, a, i)
	local s = D26_Sessiz(p, d, y);
	if (s == nil) then LeaderMessageHandler(p, d, y, a, i); return; end
	print('D26|elcilik|' .. p .. '|' .. d .. '|' .. s);
	EYLEM
end);

"@ -replace "`r?`n", "`r`n"
$ekL = $ekO.Replace('EYLEM', "if (s == 1) then UI.RequestLeaveLeader(); else MapModData.D26_Elcilik = p * 10000 + Game.GetGameTurn(); local a = UI.GetScratchDeal(); a:SetFromPlayer(Game.GetActivePlayer()); a:SetToPlayer(p); UI.DoProposeDeal(); end")
if ($Deneme) { $ekL += "local d26_s = 0; ContextPtr:SetUpdate(function(dt) if (ContextPtr:IsHidden()) then d26_s = 0; return; end d26_s = d26_s + dt; if (d26_s > 1.5) then d26_s = 0; print('D26|lider kapatildi'); OnReturn(); end end);`r`n" }
$ekT = $ekO.Replace('EYLEM', '')
if ($Deneme) { $ekT += "local d26_s = 0; ContextPtr:SetUpdate(function(dt) if (ContextPtr:IsHidden()) then d26_s = 0; return; end d26_s = d26_s + dt; if (d26_s > 1) then d26_s = 0; print('D26|teklif kapatildi'); OnBack(); end end);`r`n" }
foreach ($e in @((Join-Path $bnw 'UI\InGame\LeaderHead\LeaderHeadRoot.lua'), $ekL), @((Join-Path $oyun 'Assets\UI\InGame\LeaderHead\DiploTrade.lua'), $ekT)) {
    [IO.File]::WriteAllBytes((Join-Path $hedef ('UI\InGame\' + [IO.Path]::GetFileName($e[0]))), ([IO.File]::ReadAllBytes($e[0]) + [Text.Encoding]::ASCII.GetBytes($e[1])))
}
if ($Deneme) {
    [IO.File]::WriteAllBytes((Join-Path $hedef 'UI\InGame\DiscussionDialog.lua'), ([IO.File]::ReadAllBytes((Join-Path $bnw 'UI\InGame\LeaderHead\DiscussionDialog.lua')) + [Text.Encoding]::ASCII.GetBytes("`r`nlocal d26_s = 0; ContextPtr:SetUpdate(function(dt) if (ContextPtr:IsHidden()) then d26_s = 0; return; end d26_s = d26_s + dt; if (d26_s > 1) then d26_s = 0; print('D26|gorusme kapatildi|' .. tostring(g_DiploUIState)); OnBack(true); end end);`r`n")))
}
# Kıtalararası füze menzili neredeyse bütün harita: oyunun hedef ekranı her kareyi tek tek boyayınca çizim kuyruğu taşıyor.
# Ekranın KOPYASINA: menzil 30 kareyi geçerse yalnız vurulabilecek şehirler ve çevresi işaretlenir. Patlama ve ok çizimi oyunun kendisi.
$ekH = @"

-- Dunya 2026
local d26_Kisa = NukeStrikeHighlight;
function NukeStrikeHighlight()
	local u = UI.GetHeadSelectedUnit();
	if (not u or not u:CanNuke() or u:Range() <= 30) then d26_Kisa(); return; end
	for i = 0, GameDefines.MAX_CIV_PLAYERS - 1 do
		local p = Players[i];
		if (p and p:IsAlive() and i ~= u:GetOwner()) then
			for c in p:Cities() do
				local x, y = c:GetX(), c:GetY();
				if (Map.PlotDistance(u:GetX(), u:GetY(), x, y) <= u:Range() and c:Plot():IsRevealed(Game.GetActiveTeam(), false) and u:CanNukeAt(x, y)) then
					Events.SerialEventHexHighlight(ToHexFromGrid(Vector2(x, y)), true, redColor, "ValidFireTargetBorder");
				end
			end
		end
	end
end

"@ -replace "`r?`n", "`r`n"
[IO.File]::WriteAllBytes((Join-Path $hedef 'UI\InGame\Bombardment.lua'), ([IO.File]::ReadAllBytes((Join-Path $oyun 'Assets\UI\InGame\Bombardment.lua')) + [Text.Encoding]::ASCII.GetBytes($ekH)))
# Birleşmiş Milletler 2027'de keşfedilmiyor, yeni oturumunu açıyor: kuruluş penceresinin KOPYASINA kendi metni.
$ekB = @"

-- Dunya 2026
Events.SerialEventGameMessagePopup.Add(function(p)
	if (p.Type ~= ButtonPopupTypes.BUTTONPOPUP_LEAGUE_SPLASH or not p.Option1) then return; end
	local ev = Players[p.Data2];
	Controls.TitleLabel:SetText('United Nations');
	Controls.DescriptionLabel:SetText('The General Assembly opens a new session. Embargoes, sanctions and joint projects are put to the vote, and every capital counts its friends before it speaks.' .. (ev and ('[NEWLINE][NEWLINE]Host of the session: ' .. ev:GetCivilizationShortDescription() .. '.') or ''));
	Controls.DescriptionScrollPanel:CalculateInternalSize();
end);

"@ -replace "`r?`n", "`r`n"
[IO.File]::WriteAllBytes((Join-Path $hedef 'UI\InGame\LeagueSplash.lua'), ([IO.File]::ReadAllBytes((Join-Path $bnw 'UI\InGame\Popups\LeagueSplash.lua')) + [Text.Encoding]::ASCII.GetBytes($ekB)))
# Oyunun büyük harf çevirisi Ç, Ö, Ü gibi harfleri yutuyor (ÇORUM yerine ORUM): tabela ve şehir ekranı KOPYALARINA doğru çeviri.
$ekU = @"
-- Dunya 2026
do
	local asil = Locale;
	Locale = setmetatable({ ToUpper = function(s)
		s = tostring(s);
		if (not string.find(s, '[\195-\197]')) then return asil.ToUpper(s); end
		s = string.gsub(s, '%l', string.upper);
		return (string.gsub(s, '\195([\160-\190])', function(h) if (h == '\183') then return '\195\183'; end return '\195' .. string.char(string.byte(h) - 32); end));
	end }, { __index = asil });
end

"@ -replace "`r?`n", "`r`n"
# Ülke simgeleri yerine bayrak: tabelalar, şehir devleti pencereleri ve düşman şehir paneli KOPYALARINDA. Ukrayna'nın üç dişlisi kalır.
$latin = [Text.Encoding]::GetEncoding(28591)
$ekF = @"
-- Dunya 2026
local function D26_Bayrak(p, kontrol, boy, sehir)
	if (p:IsMinorCiv()) then
		local s = sehir and D26_SehirBayrak and sehir:GetOriginalOwner() == p:GetID() and D26_SehirBayrak[sehir:GetName()];		-- Riga Letonya, Helsinki Finlandiya bayragi tasir
		IconHookup(s or p:GetMinorCivType() - GameInfo.MinorCivilizations['MINOR_CIV_D26_KANADA'].ID, boy or 32, 'D26_DEVLET_ATLAS', kontrol);
	else
		local u = GameInfo.Civilizations[p:GetCivilizationType()];
		if (u.IconAtlas ~= 'D26_BAYRAK_ATLAS' or u.Type == 'CIVILIZATION_D26_UKRAYNA') then return; end
		IconHookup(u.PortraitIndex, boy or 32, u.IconAtlas, kontrol);
	end
	kontrol:SetColor({ x = 1, y = 1, z = 1, w = 1 });
end

"@ -replace "`r?`n", "`r`n"
function Write-Kopya([string]$Yol, [string]$Bas, [object[]]$Degisim, [string]$Son) {
    $m = $latin.GetString([IO.File]::ReadAllBytes($Yol)); if ($m.StartsWith([string][char]0xEF + [char]0xBB + [char]0xBF)) { $m = $m.Substring(3) }
    foreach ($d in $Degisim) {
        if (([regex]::Matches($m, [regex]::Escape($d[0]))).Count -ne 1) { throw "Oyun dosyası beklenenden farklı: $Yol : $($d[0])" }
        $m = $m.Replace($d[0], $d[1])
    }
    [IO.File]::WriteAllBytes((Join-Path $hedef ('UI\InGame\' + [IO.Path]::GetFileName($Yol))), $latin.GetBytes($Bas + $m + $Son))
}
$bi = Join-Path $bnw 'UI\InGame'
Write-Kopya "$bi\CityBannerManager.lua" ($ekU + "include('D26_SehirBayrak');`r`n" + $ekF) @(
    @('z = secondaryColor.z, w = 0.7}', 'z = secondaryColor.z, w = 0.85}'),
    @('IconHookup( civInfo.PortraitIndex, 32, civInfo.AlphaIconAtlas, controls.StatusIcon );', 'IconHookup( civInfo.PortraitIndex, 32, civInfo.AlphaIconAtlas, controls.StatusIcon ); D26_Bayrak(player, controls.StatusIcon, nil, city);'),
    @('local pOriginalOwner = Players[ city:GetOriginalOwner() ];', 'local pOriginalOwner = player:IsMinorCiv() and player or Players[ city:GetOriginalOwner() ];'),   # el degistiren sehirde (Kamisli) yeni sahibin bayragi
    @('controls.MinorIndicator:SetColor( originalColor );', 'D26_Bayrak(pOriginalOwner, controls.MinorIndicator, nil, city);'))
Write-Kopya "$bi\CityView\CityView.lua" $ekU @()
foreach ($e in 'CityStateDiploPopup.lua', 'CityStateGreetingPopup.lua') { Write-Kopya "$bi\Popups\$e" $ekF @(, @('Controls.CivIcon:SetColor(iconColor);', 'D26_Bayrak(pPlayer, Controls.CivIcon);')) }
Write-Kopya "$bi\DiploList.lua" $ekF @(, @('controlTable.LeaderPortrait:SetColor( color );', 'D26_Bayrak(pOtherPlayer, controlTable.LeaderPortrait);'))
# Ay bitirme düğmesi: kopan oyuncu dönene kadar basılamaz (D26_Baglanti.lua).
$ekK = @"

-- Dunya 2026
local function D26_Kapali()
	if (MapModData.D26_Kilit and not (PreGame.IsMultiplayerGame() and Network.HasSentNetTurnComplete())) then return true; end
	return false;
end
Controls.EndTurnButton:RegisterCallback(Mouse.eLClick, function() if (not D26_Kapali()) then OnEndTurnClicked(); end end);
local d26_Yaz = OnEndTurnDirty;
function OnEndTurnDirty()
	d26_Yaz();
	if (D26_Kapali()) then Controls.EndTurnText:SetText('WAITING FOR PLAYER'); Controls.EndTurnButton:SetToolTipString('The month cannot end until ' .. MapModData.D26_Kilit .. ' is back.'); end
end
Events.SerialEventEndTurnDirty.Remove(d26_Yaz);
Events.SerialEventEndTurnDirty.Add(OnEndTurnDirty);
LuaEvents.D26_KilitDegisti.Add(function() OnEndTurnDirty(); end);

"@ -replace "`r?`n", "`r`n"
Write-Kopya "$bi\WorldView\ActionInfoPanel.lua" '' @() $ekK
Write-Kopya "$bi\Popups\VoteResultsPopup.lua" $ekF @(, @('controlTable.Portrait:SetColor(textColor);', 'D26_Bayrak(pPlayer, controlTable.Portrait, 64);'))
Write-Kopya "$bi\Popups\DiploRelationships.lua" $ekF @(, @('controlTable.LeaderPortrait:SetColor(iconColor);', 'D26_Bayrak(pOtherPlayer, controlTable.LeaderPortrait);'))
# Ortak simge kodu: kültür ve ideoloji pencerelerinin istediği iki renkli simge yerine de bayrak.
Write-Kopya (Join-Path $oyun 'Assets\UI\IconSupport.lua') '' @(, @('if  thisCiv and (alwaysUseComposite or nonDefaultColor) then', "if  thisCiv and (alwaysUseComposite or nonDefaultColor) and not (teamColorControl and thisCiv.IconAtlas == 'D26_BAYRAK_ATLAS' and thisCiv.Type ~= 'CIVILIZATION_D26_UKRAYNA') then"))
# "Son insan oyuncu sensin" kutusu ekranı karartıp bizim bekleme penceresinin üstüne biniyordu.
Write-Kopya "$bi\WorldView\WorldView.lua" '' @(, @('Events.MultiplayerGameLastPlayer.Add( OnMultiplayerGameLastPlayer );', ''))
Write-Kopya "$bi\WorldView\EnemyUnitPanel.lua" $ekF @(, @('IconHookup( 0, g_iPortraitSize, "ENEMY_CITY_ATLAS", Controls.UnitPortrait );', 'D26_Bayrak(pPlayer, Controls.UnitIcon); IconHookup( 0, g_iPortraitSize, "ENEMY_CITY_ATLAS", Controls.UnitPortrait );'))
# Ana menü paneli ve senaryo açma izni: yine oyun dosyalarının KOPYASI üzerinde.
$on = Join-Path $oyun 'Assets\UI\FrontEnd'
$ekM = "`r`n-- Dunya 2026`r`nContextPtr:LoadNewContext(`"D26_Menu`");`r`n"
if ($Deneme) { $ekM += "ContextPtr:LoadNewContext(`"D26_Oto`");`r`n" }
[IO.File]::WriteAllBytes((Join-Path $hedef 'UI\FrontEnd\MainMenu.lua'), ([IO.File]::ReadAllBytes((Join-Path $on 'MainMenu.lua')) + [Text.Encoding]::ASCII.GetBytes($ekM)))
if ($Deneme) { [IO.File]::WriteAllBytes((Join-Path $hedef 'UI\FrontEnd\LegalScreen.lua'), ([IO.File]::ReadAllBytes((Join-Path $on 'LegalScreen.lua')) + [Text.Encoding]::ASCII.GetBytes("`r`nContextPtr:SetUpdate(function() ContextPtr:ClearUpdate(); UIManager:DequeuePopup(ContextPtr); end);`r`n"))) }
# Bekleme odası kopyası: nedeni oda_eki.lua başında.
$ekO = "`r`n" + [IO.File]::ReadAllText((Join-Path $ProjeKoku 'araclar\oda_eki.lua')) + "`r`n"
$onO = ''
if ($Deneme) {
    $onO = "local d26_e = Events; local Events = setmetatable({ AudioPlay2DSound = function() end }, { __index = function(_, k) return d26_e[k]; end });`r`n"
    $ekO += "local d26_asil = CheckGameAutoStart; local d26_son = ''; function CheckGameAutoStart() local n = 0; for i = 0, GameDefines.MAX_MAJOR_CIVS do if ((PreGame.GetSlotStatus(i) == 1 or PreGame.GetSlotStatus(i) == 3) and PreGame.GetSlotClaim(i) == SlotClaim.SLOTCLAIM_ASSIGNED) then n = n + 1; end end local y = tostring(m_bLaunchReady) .. ' takim ' .. tostring(m_bTeamsValid) .. ' kisi ' .. n .. '/' .. d26_enCok() .. ' basladi ' .. tostring(PreGame.GameStarted()) .. ' herkes ' .. tostring(Network.IsEveryoneConnected()); if (y ~= d26_son) then d26_son = y; print('D26|geri sayim kosulu|' .. y); end d26_asil(); end`r`nContextPtr:LoadNewContext(`"D26_OtoOda`");`r`n"
}
[IO.File]::WriteAllBytes((Join-Path $hedef 'UI\FrontEnd\StagingRoom.lua'), ([Text.Encoding]::ASCII.GetBytes($onO) + [IO.File]::ReadAllBytes((Join-Path $on 'Multiplayer\StagingRoom.lua')) + [Text.Encoding]::ASCII.GetBytes($ekO)))
if ($Deneme) { Copy-Item -Path (Join-Path $ProjeKoku 'deneme\D26_Oto*.*') -Destination (Join-Path $hedef 'UI\FrontEnd') }
if ($Deneme) { Copy-Item -Path (Join-Path $ProjeKoku 'deneme\D26_Surucu.*') -Destination (Join-Path $hedef 'UI\InGame') }
if ($Deneme) { [IO.File]::AppendAllText((Join-Path $hedef 'UI\InGame\D26_Politika.lua'), [IO.File]::ReadAllText((Join-Path $ProjeKoku 'deneme\D26_PolitikaEki.lua'))) }

# Veri: oyunun en son okuduğu veri ve metin dosyalarının KOPYASINA bizim satırlar eklenir.
$utf8 = New-Object Text.UTF8Encoding $false
function Merge-Veri([string]$Asil, [string]$Kalip) {
    $yazi = [IO.File]::ReadAllText($Asil)
    $son = $yazi.LastIndexOf('</GameData>')
    if ($son -lt 0) { throw "Beklenmeyen veri dosyası: $Asil" }
    $yapi = New-Object Text.StringBuilder $yazi.Substring(0, $son)
    foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $hedef 'Veri') -Filter $Kalip | Sort-Object Name)) {
        $x = [IO.File]::ReadAllText($f.FullName)
        $bas = $x.IndexOf('<GameData>') + 10; $bit = $x.LastIndexOf('</GameData>')
        if ($bas -lt 10 -or $bit -lt $bas) { throw "Bozuk veri dosyası: $($f.Name)" }
        [void]$yapi.Append($x.Substring($bas, $bit - $bas))
        Remove-Item -LiteralPath $f.FullName -Force -Confirm:$false
    }
    [void]$yapi.Append("</GameData>`r`n")
    [IO.File]::WriteAllText((Join-Path $hedef ('Veri\' + [IO.Path]::GetFileName($Asil))), $yapi.ToString(), $utf8)
}
Merge-Veri (Join-Path $bnw 'StrategicView\Civ5ArtDefines_SV_Expansion2_Inherited_Resources.xml') '*.veri.xml'
$metin = Get-ChildItem -LiteralPath $bnw -Recurse -Filter 'CIV5GameTextInfos_Leaders_ScrambleAfricaScenario.xml' | Select-Object -First 1
Merge-Veri $metin.FullName '*.metin.xml'

# Oyun önbelleği eski veriyle açılmasın. İlk kurulumda temiz hali yedeğe alınır; sonraki kurulumlarda
# o yedek korunur, bizim paketle üretilmiş olan atılır. Oyun yenisini açılışta kendisi üretir.
$onbellek = Get-Onbellek $BelgeKlasoru
foreach ($ad in $OnbellekDosyalari) {
    $d = Join-Path $onbellek $ad
    if (Test-Path -LiteralPath $d) {
        if (Test-Path -LiteralPath "$d.d26yedek") { Remove-Item -LiteralPath $d -Force -Confirm:$false }
        else { Move-Item -LiteralPath $d -Destination "$d.d26yedek" }
    }
}
$metinOnbellegi = Join-Path $onbellek 'Localization-Dunya 2026.db'
if (Test-Path -LiteralPath $metinOnbellegi) { Remove-Item -LiteralPath $metinOnbellegi -Force -Confirm:$false }
Write-Host "Kuruldu: $hedef"
& "$PSScriptRoot\esitlik.ps1" -OyunKlasoru $oyun

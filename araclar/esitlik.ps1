# İki bilgisayarda aynı kurulum var mı: ikinizde de aynı EŞİTLİK KODU çıkmalı.
param([string]$OyunKlasoru)
. "$PSScriptRoot\ortak.ps1"
$oyun = Find-OyunKlasoru $OyunKlasoru
$dlc = Join-Path $oyun 'Assets\DLC'
$satirlar = [Collections.Generic.List[string]]::new()
function Add-Parca([string]$Ad, [string]$Yazi) {
    $kod = (Get-YaziOzeti $Yazi).Substring(0, 6)
    $satirlar.Add("$Ad=$kod")
    Write-Host ('  {0,-22} {1}' -f $Ad, $kod)
}
$oyunDosyalari = 'CivilizationV.exe', 'CivilizationV_DX11.exe', 'Assets\DLC\Expansion2\CvGameCore_Expansion2.dll', 'Assets\DLC\Expansion2\UI\InGame\InGame.lua'
Add-Parca 'Oyun sürümü' (($oyunDosyalari | ForEach-Object { $y = Join-Path $oyun $_; if (Test-Path -LiteralPath $y) { Get-Ozet $y } else { 'yok' } }) -join '|')
$adlar = [string[]]@(Get-ChildItem -LiteralPath $dlc -Directory | ForEach-Object { $_.Name.ToUpperInvariant() })
[Array]::Sort($adlar, [StringComparer]::Ordinal)
Add-Parca 'DLC listesi' ($adlar -join '|')
$paket = Join-Path $dlc $PaketAdi
if (Test-Path -LiteralPath $paket) {
    $dosyalar = [string[]]@(Get-ChildItem -LiteralPath $paket -Recurse -File | ForEach-Object {
        $_.FullName.Substring($paket.Length).ToUpperInvariant() + '=' + (Get-Ozet $_.FullName) })
    [Array]::Sort($dosyalar, [StringComparer]::Ordinal)
    Add-Parca 'Dünya 2026 paketi' ($dosyalar -join '|')
} else { Write-Host '  Dünya 2026 paketi kurulu değil.'; $satirlar.Add('paket=yok') }
Write-Host "EŞİTLİK KODU: $((Get-YaziOzeti ($satirlar -join '|')).Substring(0, 8))"
